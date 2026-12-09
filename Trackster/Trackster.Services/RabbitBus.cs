using EasyNetQ;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace Trackster.Services
{
    public sealed class RabbitBus : IDisposable
    {
        private readonly Lazy<IBus> _bus;
        private readonly ILogger<RabbitBus> _logger;

        public RabbitBus(IConfiguration configuration, ILogger<RabbitBus> logger)
        {
            _logger = logger;
            // Made by the API from the RabbitMQ__* settings in .env (see EnvSettings)
            var connectionString = configuration["RabbitMQ:ConnectionString"]
                ?? throw new InvalidOperationException("RabbitMQ:ConnectionString isn't set");
            _bus = new Lazy<IBus>(() =>
            {
                _logger.LogInformation("Connecting to RabbitMQ");
                return RabbitHutch.CreateBus(connectionString);
            });
        }

        public IBus Bus => _bus.Value;

        public void Dispose()
        {
            if (_bus.IsValueCreated)
            {
                _bus.Value.Dispose();
            }
        }
    }
}
