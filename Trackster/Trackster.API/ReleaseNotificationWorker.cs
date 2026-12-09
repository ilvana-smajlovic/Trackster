using Trackster.Services;

namespace Trackster.API
{
    public class ReleaseNotificationWorker : BackgroundService
    {
        private static readonly TimeSpan Interval = TimeSpan.FromHours(1);

        private readonly IServiceScopeFactory _scopeFactory;
        private readonly ILogger<ReleaseNotificationWorker> _logger;

        public ReleaseNotificationWorker(IServiceScopeFactory scopeFactory, ILogger<ReleaseNotificationWorker> logger)
        {
            _scopeFactory = scopeFactory;
            _logger = logger;
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            // Let the API finish starting before the first check
            await Task.Yield();

            using var timer = new PeriodicTimer(Interval);
            do
            {
                try
                {
                    using var scope = _scopeFactory.CreateScope();
                    var sender = scope.ServiceProvider.GetRequiredService<INotificationSender>();
                    var sent = await sender.SendReleaseNotifications(stoppingToken);
                    if (sent > 0)
                    {
                        _logger.LogInformation("Sent {Count} watchlist release notifications", sent);
                    }
                }
                catch (Exception e) when (!stoppingToken.IsCancellationRequested)
                {
                    // e.g. the database isn't reachable; try again on the next tick
                    _logger.LogError(e, "Watchlist release check failed");
                }
            }
            while (await timer.WaitForNextTickAsync(stoppingToken));
        }
    }
}
