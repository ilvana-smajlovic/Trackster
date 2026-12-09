using Trackster.Services;

namespace Trackster.API
{
    public class NewsRefreshWorker : BackgroundService
    {
        private readonly IServiceScopeFactory _scopeFactory;
        private readonly ILogger<NewsRefreshWorker> _logger;
        private readonly TimeSpan _interval;

        public NewsRefreshWorker(IServiceScopeFactory scopeFactory, IConfiguration configuration, ILogger<NewsRefreshWorker> logger)
        {
            _scopeFactory = scopeFactory;
            _logger = logger;
            var minutes = configuration.GetValue<int?>("News:RefreshMinutes")
                ?? throw new InvalidOperationException("News:RefreshMinutes isn't set");
            _interval = TimeSpan.FromMinutes(Math.Max(1, minutes));
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            // Let the API finish starting before the first refresh
            await Task.Yield();

            using var timer = new PeriodicTimer(_interval);
            do
            {
                try
                {
                    // The service uses the DbContext, which lives per scope
                    using var scope = _scopeFactory.CreateScope();
                    var newsService = scope.ServiceProvider.GetRequiredService<INewsService>();
                    await newsService.RefreshFeeds(stoppingToken);
                }
                catch (Exception e) when (!stoppingToken.IsCancellationRequested)
                {
                    // e.g. the database isn't reachable; try again on the next tick
                    _logger.LogError(e, "News refresh failed");
                }
            }
            while (await timer.WaitForNextTickAsync(stoppingToken));
        }
    }
}
