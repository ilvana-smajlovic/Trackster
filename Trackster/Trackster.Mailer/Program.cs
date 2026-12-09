using Trackster.API.Configuration;
using Trackster.API.Logging;
using Trackster.Mailer;

// Every setting comes from Trackster/.env, the same file the API uses
var envFile = EnvSettings.Load();
var builder = Host.CreateApplicationBuilder(args);
EnvSettings.Require(builder.Configuration, envFile,
    "RabbitMQ:Host", "RabbitMQ:Port", "RabbitMQ:Username", "RabbitMQ:Password",
    "Smtp:Host", "Smtp:Port", "Smtp:UseSsl", "Smtp:FromAddress", "Smtp:FromName");
builder.Configuration["RabbitMQ:ConnectionString"] = EnvSettings.RabbitMqConnectionString(builder.Configuration);

// Warnings, errors and crashes also go to logs/mailer-YYYY-MM-DD.log
var logDirectory = Path.Combine(builder.Environment.ContentRootPath, "logs");
builder.Logging.AddProvider(new FileLoggerProvider(logDirectory, filePrefix: "mailer"));

builder.Services.AddHostedService<MailWorker>();

var host = builder.Build();
var logger = host.Services.GetRequiredService<ILogger<Program>>();
try
{
    host.Run();
}
catch (Exception e)
{
    logger.LogCritical(e, "Trackster.Mailer crashed");
    throw;
}
