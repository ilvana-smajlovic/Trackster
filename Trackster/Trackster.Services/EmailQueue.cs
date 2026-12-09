using System.Threading.Channels;
using EasyNetQ;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Trackster.Model.Messages;

namespace Trackster.Services
{
    public interface IEmailQueue
    {
        // Returns straight away; EmailPublisher hands the email to RabbitMQ in the background
        void Enqueue(EmailMessage message);

        // Waits until Trackster.Mailer has sent the email
        Task<bool> SendNow(EmailMessage message);
    }

    // Emails waiting for EmailPublisher, so a request never waits on RabbitMQ
    public class RabbitEmailQueue : IEmailQueue
    {
        private const int MaxPending = 5000;
        private static readonly TimeSpan SendNowTimeout = TimeSpan.FromSeconds(20);

        private readonly RabbitBus _rabbit;
        private readonly ILogger<RabbitEmailQueue> _logger;

        public RabbitEmailQueue(RabbitBus rabbit, ILogger<RabbitEmailQueue> logger)
        {
            _rabbit = rabbit;
            _logger = logger;
        }

        public Channel<EmailMessage> Pending { get; } = Channel.CreateBounded<EmailMessage>(new BoundedChannelOptions(MaxPending)
        {
            SingleReader = true,
            FullMode = BoundedChannelFullMode.DropWrite
        });

        public void Enqueue(EmailMessage message)
        {
            if (!Pending.Writer.TryWrite(message))
            {
                _logger.LogError("Too many emails waiting for RabbitMQ, dropped one for {To}", message.to);
            }
        }

        public async Task<bool> SendNow(EmailMessage message)
        {
            try
            {
                using var timeout = new CancellationTokenSource(SendNowTimeout);
                var result = await _rabbit.Bus.Rpc
                    .RequestAsync<UrgentEmailRequest, EmailSendResult>(new UrgentEmailRequest { email = message }, _ => { }, timeout.Token)
                    .WaitAsync(SendNowTimeout + TimeSpan.FromSeconds(2));
                if (!result.sent)
                {
                    _logger.LogError("The mailer couldn't send an email to {To}: {Error}", message.to, result.error);
                }
                return result.sent;
            }
            catch (TimeoutException)
            {
                _logger.LogError("Nothing answered an email to {To} in time; are RabbitMQ and Trackster.Mailer running?", message.to);
                return false;
            }
            catch (Exception e)
            {
                _logger.LogError(e, "Couldn't send an email to {To}; are RabbitMQ and Trackster.Mailer running?", message.to);
                return false;
            }
        }
    }

    public class EmailPublisher : BackgroundService
    {
        private static readonly TimeSpan PublishTimeout = TimeSpan.FromSeconds(5);

        private readonly RabbitEmailQueue _queue;
        private readonly RabbitBus _rabbit;
        private readonly ILogger<EmailPublisher> _logger;

        public EmailPublisher(RabbitEmailQueue queue, RabbitBus rabbit, ILogger<EmailPublisher> logger)
        {
            _queue = queue;
            _rabbit = rabbit;
            _logger = logger;
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            try
            {
                await foreach (var message in _queue.Pending.Reader.ReadAllAsync(stoppingToken))
                {
                    try
                    {
                        using var timeout = CancellationTokenSource.CreateLinkedTokenSource(stoppingToken);
                        timeout.CancelAfter(PublishTimeout);
                        await _rabbit.Bus.PubSub.PublishAsync(message, timeout.Token);
                    }
                    catch (Exception e) when (!stoppingToken.IsCancellationRequested)
                    {
                        _logger.LogError(e, "Couldn't queue an email for {To}; is RabbitMQ running?", message.to);
                    }
                }
            }
            catch (OperationCanceledException)
            {
                _logger.LogInformation("Email publisher stopped, as the API is shutting down");
            }
            catch (Exception e)
            {
                // Emails would silently stop going out
                _logger.LogCritical(e, "The email publisher stopped; no more emails will be sent until the API restarts");
            }
        }
    }
}
