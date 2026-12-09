using EasyNetQ;
using MailKit.Net.Smtp;
using MailKit.Security;
using MimeKit;
using Trackster.Model.Messages;

namespace Trackster.Mailer
{
    public class MailWorker : BackgroundService
    {
        private const string SubscriptionId = "trackster_mailer";

        private static readonly TimeSpan[] SendRetryDelays = Backoff(TimeSpan.FromSeconds(1), 4);
        private static readonly TimeSpan[] UrgentRetryDelays = Backoff(TimeSpan.FromSeconds(1), 3);

        private static readonly TimeSpan FirstReconnectDelay = TimeSpan.FromSeconds(1);
        private static readonly TimeSpan MaxReconnectDelay = TimeSpan.FromMinutes(1);

        private readonly ILogger<MailWorker> _logger;

        private readonly string _rabbitConnectionString;
        private readonly string _smtpHost;
        private readonly int _smtpPort;
        private readonly bool _smtpUseSsl;
        private readonly string? _smtpUsername;
        private readonly string? _smtpPassword;
        private readonly MailboxAddress _from;

        public MailWorker(IConfiguration configuration, ILogger<MailWorker> logger)
        {
            _logger = logger;
            _rabbitConnectionString = configuration["RabbitMQ:ConnectionString"]!;
            _smtpHost = configuration["Smtp:Host"]!;
            _smtpPort = int.Parse(configuration["Smtp:Port"]!);
            _smtpUseSsl = bool.TryParse(configuration["Smtp:UseSsl"], out var useSsl) && useSsl;
            _smtpUsername = configuration["Smtp:Username"];
            _smtpPassword = configuration["Smtp:Password"];
            _from = new MailboxAddress(configuration["Smtp:FromName"], configuration["Smtp:FromAddress"]);
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            // The settings were checked on startup (see Program.cs)
            try
            {
                await Run(stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                _logger.LogInformation("Mailer stopped");
            }
            catch (Exception e)
            {
                // Never stop quietly: emails would pile up with nobody noticing
                _logger.LogCritical(e, "The mailer stopped unexpectedly and won't send emails until it's restarted");
                throw;
            }
        }

        private async Task Run(CancellationToken stoppingToken)
        {
            // Made from the RabbitMQ__* settings in .env (see Program.cs)
            using var bus = RabbitHutch.CreateBus(_rabbitConnectionString);

            // RabbitMQ may still be starting, e.g. right after docker compose up
            var reconnectDelay = FirstReconnectDelay;
            while (!stoppingToken.IsCancellationRequested)
            {
                try
                {
                    using var subscription = await bus.PubSub.SubscribeAsync<EmailMessage>(SubscriptionId, SendQueued, _ => { }, stoppingToken);
                    // Emails the API waits on, like a new password
                    using var responder = await bus.Rpc.RespondAsync<UrgentEmailRequest, EmailSendResult>(SendUrgent, _ => { }, stoppingToken);
                    _logger.LogInformation("Waiting for emails on RabbitMQ");
                    reconnectDelay = FirstReconnectDelay;
                    await Task.Delay(Timeout.Infinite, stoppingToken);
                }
                catch (Exception e) when (!stoppingToken.IsCancellationRequested)
                {
                    _logger.LogWarning(e, "Couldn't subscribe to RabbitMQ, trying again in {Delay}", reconnectDelay);
                    await Task.Delay(reconnectDelay, stoppingToken);
                    reconnectDelay = TimeSpan.FromTicks(Math.Min(reconnectDelay.Ticks * 2, MaxReconnectDelay.Ticks));
                }
            }
        }

        private Task SendQueued(EmailMessage email, CancellationToken cancellationToken)
        {
            return SendWithRetry(email, SendRetryDelays, cancellationToken);
        }

        // Never throws: the API is told whether the email went out instead
        private async Task<EmailSendResult> SendUrgent(UrgentEmailRequest request, CancellationToken cancellationToken)
        {
            try
            {
                await SendWithRetry(request.email, UrgentRetryDelays, cancellationToken);
                return new EmailSendResult { sent = true };
            }
            catch (Exception e)
            {
                // Already logged by SendWithRetry; the API logs it again with its context
                return new EmailSendResult { sent = false, error = e.Message };
            }
        }

        private async Task SendWithRetry(EmailMessage email, TimeSpan[] retryDelays, CancellationToken cancellationToken)
        {
            for (int attempt = 0; ; attempt++)
            {
                try
                {
                    await Send(email, cancellationToken);
                    return;
                }
                catch (Exception e) when (!cancellationToken.IsCancellationRequested)
                {
                    if (!IsTemporary(e) || attempt >= retryDelays.Length)
                    {
                        _logger.LogError(e, "Couldn't send \"{Subject}\" to {To} after {Attempts} attempt(s), giving up",
                            email.subject, email.to, attempt + 1);
                        throw;
                    }

                    var delay = retryDelays[attempt];
                    _logger.LogWarning(e, "Couldn't send \"{Subject}\" to {To} (attempt {Attempt}), trying again in {Delay}",
                        email.subject, email.to, attempt + 1, delay);
                    await Task.Delay(delay, cancellationToken);
                }
            }
        }

        // A bad address, or the server refusing the message for good (5xx), won't get better by trying again
        private static bool IsTemporary(Exception e)
        {
            return e switch
            {
                ParseException => false,
                SmtpCommandException command => (int)command.StatusCode < 500 || IsRateLimit(command),
                AuthenticationException => false,
                _ => true
            };
        }

        private static bool IsRateLimit(SmtpCommandException e)
        {
            var message = e.Message ?? "";
            return message.Contains("too many", StringComparison.OrdinalIgnoreCase)
                || message.Contains("rate limit", StringComparison.OrdinalIgnoreCase)
                || message.Contains("try again later", StringComparison.OrdinalIgnoreCase);
        }

        private async Task Send(EmailMessage email, CancellationToken cancellationToken)
        {
            using var message = new MimeMessage();
            message.From.Add(_from);
            message.To.Add(MailboxAddress.Parse(email.to));
            message.Subject = email.subject;
            message.Body = new BodyBuilder
            {
                TextBody = email.text_body,
                HtmlBody = email.html_body
            }.ToMessageBody();

            using var client = new SmtpClient();
            await client.ConnectAsync(_smtpHost, _smtpPort, Security(), cancellationToken);

            if (!string.IsNullOrEmpty(_smtpUsername))
            {
                await client.AuthenticateAsync(_smtpUsername, _smtpPassword, cancellationToken);
            }

            await client.SendAsync(message, cancellationToken);
            await client.DisconnectAsync(true, cancellationToken);
            _logger.LogInformation("Sent \"{Subject}\" to {To}", email.subject, email.to);
        }

        private SecureSocketOptions Security()
        {
            if (!_smtpUseSsl)
            {
                return SecureSocketOptions.None;
            }
            return _smtpPort == 465 ? SecureSocketOptions.SslOnConnect : SecureSocketOptions.StartTls;
        }

        // first, first*2, first*4, ... (count delays)
        private static TimeSpan[] Backoff(TimeSpan first, int count)
        {
            return Enumerable.Range(0, count).Select(i => first * Math.Pow(2, i)).ToArray();
        }
    }
}
