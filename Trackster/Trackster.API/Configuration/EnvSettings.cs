namespace Trackster.API.Configuration
{
    public static class EnvSettings
    {
        public static string? Load()
        {
            var path = Find(Directory.GetCurrentDirectory()) ?? Find(AppContext.BaseDirectory);
            if (path != null)
            {
                DotNetEnv.Env.NoClobber().Load(path);
            }
            return path;
        }

        public static void Require(IConfiguration configuration, string? envFile, params string[] keys)
        {
            var missing = keys.Where(key => string.IsNullOrWhiteSpace(configuration[key])).ToList();
            if (missing.Count == 0) return;

            var names = string.Join(", ", missing.Select(key => key.Replace(":", "__")));
            var where = envFile != null ? envFile : "a .env file (none was found; copy Trackster/.env.example to Trackster/.env)";
            throw new InvalidOperationException($"Missing settings: {names}. Set them in {where}.");
        }

        public static string RabbitMqConnectionString(IConfiguration configuration) =>
            $"host={configuration["RabbitMQ:Host"]}:{configuration["RabbitMQ:Port"]};" +
            $"username={configuration["RabbitMQ:Username"]};password={configuration["RabbitMQ:Password"]}";

        private static string? Find(string start)
        {
            for (var dir = new DirectoryInfo(start); dir != null; dir = dir.Parent)
            {
                var candidate = Path.Combine(dir.FullName, ".env");
                if (File.Exists(candidate)) return candidate;
            }
            return null;
        }
    }
}
