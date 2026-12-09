using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace Trackster.Services
{
    public class PushResult
    {
        public List<string> Delivered { get; } = new();
        public List<string> Stale { get; } = new();
    }

    public interface IPushSender
    {
        Task<PushResult> Send(IReadOnlyList<string> tokens, NotificationContent content, IReadOnlyDictionary<string, string> data);
    }

    public class FirebasePushSender : IPushSender
    {
        private const int BatchSize = 500;

        private readonly FirebaseMessaging? _messaging;
        private readonly ILogger<FirebasePushSender> _logger;

        public FirebasePushSender(IConfiguration configuration, ILogger<FirebasePushSender> logger)
        {
            _logger = logger;

            var credentialsPath = configuration["Firebase:CredentialsPath"];
            if (string.IsNullOrWhiteSpace(credentialsPath))
            {
                _logger.LogWarning("Firebase:CredentialsPath is not set, so push notifications are off");
                return;
            }

            try
            {
                var app = FirebaseApp.Create(new AppOptions
                {
                    Credential = GoogleCredential.FromFile(credentialsPath)
                }, "trackster");
                _messaging = FirebaseMessaging.GetMessaging(app);
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException or InvalidOperationException or ArgumentException)
            {
                _logger.LogError(e, "Couldn't load the Firebase key from {Path}, so push notifications are off", credentialsPath);
            }
        }

        public async Task<PushResult> Send(IReadOnlyList<string> tokens, NotificationContent content, IReadOnlyDictionary<string, string> data)
        {
            var result = new PushResult();
            if (_messaging == null || tokens.Count == 0)
            {
                return result;
            }

            foreach (var batch in tokens.Chunk(BatchSize))
            {
                var message = new MulticastMessage
                {
                    Tokens = batch,
                    Notification = new Notification
                    {
                        Title = content.Title,
                        Body = content.Message
                    },
                    Data = data,
                    Android = new AndroidConfig { Priority = Priority.High }
                };

                try
                {
                    var response = await _messaging.SendEachForMulticastAsync(message);

                    // Responses are in the same order as the tokens
                    for (var i = 0; i < response.Responses.Count; i++)
                    {
                        var sent = response.Responses[i];
                        if (sent.IsSuccess)
                        {
                            result.Delivered.Add(batch[i]);
                        }
                        else if (sent.Exception?.MessagingErrorCode is MessagingErrorCode.Unregistered or MessagingErrorCode.InvalidArgument)
                        {
                            result.Stale.Add(batch[i]);
                        }
                        else
                        {
                            _logger.LogWarning(sent.Exception, "Push to one device failed");
                        }
                    }
                }
                catch (FirebaseException e)
                {
                    _logger.LogError(e, "Sending push notifications failed");
                }
            }

            return result;
        }
    }
}
