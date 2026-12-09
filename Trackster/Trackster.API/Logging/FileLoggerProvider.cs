using System.Collections.Concurrent;
using System.Text;

namespace Trackster.API.Logging
{
    public sealed class FileLoggerProvider : ILoggerProvider, ISupportExternalScope
    {
        private readonly string _directory;
        private readonly string _filePrefix;
        private readonly LogLevel _minimumLevel;
        private readonly object _lock = new();
        private readonly ConcurrentDictionary<string, FileLogger> _loggers = new();
        private IExternalScopeProvider _scopes = new LoggerExternalScopeProvider();

        public FileLoggerProvider(string directory, LogLevel minimumLevel = LogLevel.Warning, string filePrefix = "api")
        {
            _directory = directory;
            _filePrefix = filePrefix;
            _minimumLevel = minimumLevel;
            Directory.CreateDirectory(directory);
        }

        public ILogger CreateLogger(string categoryName) =>
            _loggers.GetOrAdd(categoryName, name => new FileLogger(this, name));

        public void SetScopeProvider(IExternalScopeProvider scopeProvider) => _scopes = scopeProvider;

        public void Dispose() => _loggers.Clear();

        private void Write(string category, LogLevel level, EventId eventId, string message, Exception? exception)
        {
            var now = DateTime.UtcNow;
            var entry = new StringBuilder()
                .Append(now.ToString("yyyy-MM-dd HH:mm:ss.fff")).Append("Z ")
                .Append(level.ToString().ToUpperInvariant()).Append(' ')
                .Append(category);
            if (eventId.Id != 0) entry.Append('[').Append(eventId.Id).Append(']');
            entry.AppendLine().Append("  ").AppendLine(message);

            // The request this happened in (see RequestDetails.Scope)
            _scopes.ForEachScope((scope, sb) =>
            {
                if (scope is IEnumerable<KeyValuePair<string, object?>> fields)
                {
                    foreach (var (key, value) in fields)
                    {
                        if (value is not null && value.ToString() is { Length: > 0 } text && key != "{OriginalFormat}")
                        {
                            sb.Append("  ").Append(key).Append(": ").AppendLine(text);
                        }
                    }
                }
            }, entry);

            if (exception != null) entry.AppendLine(exception.ToString());
            entry.AppendLine();

            var path = Path.Combine(_directory, $"{_filePrefix}-{now:yyyy-MM-dd}.log");
            lock (_lock)
            {
                File.AppendAllText(path, entry.ToString());
            }
        }

        private sealed class FileLogger : ILogger
        {
            private readonly FileLoggerProvider _provider;
            private readonly string _category;

            public FileLogger(FileLoggerProvider provider, string category)
            {
                _provider = provider;
                _category = category;
            }

            public IDisposable? BeginScope<TState>(TState state) where TState : notnull =>
                _provider._scopes.Push(state);

            public bool IsEnabled(LogLevel logLevel) =>
                logLevel >= _provider._minimumLevel && logLevel != LogLevel.None;

            public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception,
                Func<TState, Exception?, string> formatter)
            {
                if (!IsEnabled(logLevel)) return;
                try
                {
                    _provider.Write(_category, logLevel, eventId, formatter(state, exception), exception);
                }
                catch (IOException e)
                {
                    // A log line lost is better than a request failing because of it
                    Console.Error.WriteLine($"Couldn't write to the log file: {e.Message}");
                }
            }
        }
    }
}
