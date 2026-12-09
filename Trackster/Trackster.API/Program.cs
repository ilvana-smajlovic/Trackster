using Mapster;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using Microsoft.OpenApi.Models;
using Trackster.API;
using Trackster.API.Auth;
using Trackster.API.Configuration;
using Trackster.API.Filters;
using Trackster.API.Logging;
using Trackster.Model;
using Trackster.Repository;
using Trackster.Services;
using Trackster.Services.MediaStateMachine;

// Every setting comes from Trackster/.env
var envFile = EnvSettings.Load();
var builder = WebApplication.CreateBuilder(args);
EnvSettings.Require(builder.Configuration, envFile,
    "ASPNETCORE_URLS", "Database:Server", "Database:Name", "Jwt:Key",
    "RabbitMQ:Host", "RabbitMQ:Port", "RabbitMQ:Username", "RabbitMQ:Password",
    "News:RefreshMinutes", "News:KeepDays", "News:NotifyEveryHours", "News:Feeds:0",
    "Tmdb:BaseUrl", "Tmdb:ImageBaseUrl", "Tmdb:Region", "Translator:Endpoint",
    "OpenStreetMap:NominatimUrl", "OpenStreetMap:UserAgent");
// Assembled from the parts in .env, not stored anywhere
builder.Configuration["ConnectionStrings:DefaultConnection"] = SqlConnectionString(builder.Configuration);
builder.Configuration["RabbitMQ:ConnectionString"] = EnvSettings.RabbitMqConnectionString(builder.Configuration);

// Warnings and errors also go to logs/api-YYYY-MM-DD.log, with the request they happened in
builder.Logging.AddProvider(new FileLoggerProvider(Path.Combine(builder.Environment.ContentRootPath, "logs")));

builder.Services.AddScoped<ICrewRoleService, CrewRoleService>();
builder.Services.AddScoped<IGenreMediaService, GenreMediaService>();
builder.Services.AddScoped<IGenreService, GenreService>();
builder.Services.AddScoped<ILanguageService, LanguageService>();
builder.Services.AddScoped<IGenderService, GenderService>();
builder.Services.AddScoped<IMediaStatusService, MediaStatusService>();
builder.Services.AddScoped<IReviewStatusService, ReviewStatusService>();
builder.Services.AddScoped<IMediaPersonRoleService, MediaPersonRoleService>();
builder.Services.AddScoped<IMediaService, MediaService>();
builder.Services.AddScoped<IMediaStatisticsService, MediaStatisticsService>();
builder.Services.AddScoped<IMovieService, MovieService>();
builder.Services.AddScoped<INotificationService, NotificationService>();
builder.Services.AddScoped<IPersonService, PersonService>();
builder.Services.AddScoped<IReviewService, ReviewService>();
builder.Services.AddScoped<IStreamingServiceService, StreamingServiceService>();
builder.Services.AddScoped<ITagService, TagService>();
builder.Services.AddScoped<IActivityService, ActivityService>();
builder.Services.AddScoped<ITokenService, TokenService>();
builder.Services.AddScoped<ITVShowService, TVShowService>();
builder.Services.AddScoped<IUserFavoritesService, UserFavoritesService>();
builder.Services.AddScoped<IUserFollowService, UserFollowService>();
builder.Services.AddScoped<IUserPreferenceService, UserPreferenceService>();
builder.Services.AddScoped<IUserRoleService, UserRoleService>();
builder.Services.AddScoped<IUserService, UserService>();
builder.Services.AddScoped<IUserStatsService, UserStatsService>();
builder.Services.AddScoped<IDashboardService, DashboardService>();
builder.Services.AddScoped<IWatchlistMovieService, WatchlistMovieService>();
builder.Services.AddScoped<IWatchlistTVShowService, WatchlistTVShowService>();
builder.Services.AddScoped<IRecommendationService, RecommendationService>();

builder.Services.AddHttpClient<ITheaterService, TheaterService>(client => client.Timeout = TimeSpan.FromSeconds(10));
// Services that use the DbContext are scoped
builder.Services.AddHttpClient(NewsService.HttpClientName, client =>
{
    client.Timeout = TimeSpan.FromSeconds(15);
    // Some sites turn away requests that don't say who's asking
    client.DefaultRequestHeaders.UserAgent.ParseAdd("Trackster/1.0");
});
builder.Services.AddScoped<INewsService, NewsService>();
builder.Services.AddHostedService<NewsRefreshWorker>();
// "Watch on": our own streaming data combined with TMDB's watch providers when Tmdb:ApiKey is set
builder.Services.AddMemoryCache();
builder.Services.AddHttpClient(WatchOptionsService.HttpClientName, client => client.Timeout = TimeSpan.FromSeconds(10));
builder.Services.AddScoped<IWatchOptionsService, WatchOptionsService>();
// Google sign-in, for the OAuth clients in Google:ClientIds
builder.Services.AddSingleton<IGoogleTokenValidator, GoogleTokenValidator>();
// Translates news into Bosnian when Translator:Key is set
builder.Services.AddHttpClient<ITranslator, AzureTranslator>(client => client.Timeout = TimeSpan.FromSeconds(30));

builder.Services.AddSingleton<IPushSender, FirebasePushSender>();
// One RabbitMQ connection for the whole API
builder.Services.AddSingleton<RabbitBus>();
// Requests only queue emails; EmailPublisher sends them to RabbitMQ in the background
builder.Services.AddSingleton<RabbitEmailQueue>();
builder.Services.AddSingleton<IEmailQueue>(sp => sp.GetRequiredService<RabbitEmailQueue>());
builder.Services.AddHostedService<EmailPublisher>();
builder.Services.AddScoped<INotificationSender, NotificationSender>();
builder.Services.AddHostedService<ReleaseNotificationWorker>();

builder.Services.AddScoped<BaseMediaState>();
builder.Services.AddScoped<InitialMediaState>();
builder.Services.AddScoped<DraftMediaState>();
builder.Services.AddScoped<ActiveMediaState>();
builder.Services.AddScoped<HiddenMediaState>();

builder.Services.AddControllers(options =>
{
    options.Filters.Add<ExceptionFilter>();
})
.ConfigureApiBehaviorOptions(options =>
{
    // Input that fails the request models' checks
    options.InvalidModelStateResponseFactory = context =>
    {
        var http = context.HttpContext;
        var errors = context.ModelState
            .Where(e => e.Value!.Errors.Count > 0)
            .ToDictionary(
                e => string.IsNullOrEmpty(e.Key) ? "request" : e.Key.TrimStart('$', '.'),
                e => e.Value!.Errors.Select(x => string.IsNullOrEmpty(x.ErrorMessage)
                    ? "The request is not valid" : x.ErrorMessage).ToArray());

        var logger = http.RequestServices.GetRequiredService<ILoggerFactory>().CreateLogger("Trackster.API.Validation");
        using (logger.BeginScope(RequestDetails.Scope(http)))
        {
            logger.LogInformation("Invalid input: {Errors}",
                string.Join("; ", errors.Select(e => $"{e.Key}: {string.Join(", ", e.Value)}")));
        }

        return new Microsoft.AspNetCore.Mvc.BadRequestObjectResult(new ErrorResponse { errors = errors, trace_id = http.TraceIdentifier });
    };
});

// Other users' email, birth date and gender are left out of every answer
builder.Services.AddHttpContextAccessor();
// The logged-in user, for services that apply "only your own" rules
builder.Services.AddScoped<ICurrentUser, Trackster.API.Auth.HttpCurrentUser>();
builder.Services.AddOptions<Microsoft.AspNetCore.Mvc.JsonOptions>()
    .Configure<IHttpContextAccessor>((options, http) =>
        options.JsonSerializerOptions.Converters.Add(new PrivateUserFieldsConverter(http)));
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    // "Authorize" in Swagger takes the access_token from User/Login
    c.AddSecurityDefinition("bearerAuth", new Microsoft.OpenApi.Models.OpenApiSecurityScheme()
    {
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT"
    });
    c.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement()
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference{Type = ReferenceType.SecurityScheme, Id = "bearerAuth"}
            },
            new string[]{}
    } });
});

builder.Services.AddDbContext<TracksterContext>(
    dbContext => dbContext.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection"))
        // Hiding a deleted title also hides what's linked to it
        .ConfigureWarnings(w => w.Ignore(
            Microsoft.EntityFrameworkCore.Diagnostics.CoreEventId.PossibleIncorrectRequiredNavigationWithQueryFilterInteractionWarning))
    );

const string CorsPolicy = "TracksterOrigins";
var allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() ?? Array.Empty<string>();
builder.Services.AddCors(options => options.AddPolicy(CorsPolicy, policy =>
    policy.WithOrigins(allowedOrigins).AllowAnyHeader().AllowAnyMethod()));

builder.Services.AddMapster();
// JWT Bearer authentication; see Auth/JwtAuthentication.cs
builder.AddTracksterJwt();

var app = builder.Build();

var startupLogger = app.Services.GetRequiredService<ILoggerFactory>().CreateLogger("Trackster.API.Startup");

try
{
    var delay = TimeSpan.FromSeconds(2);
    var giveUpAt = DateTime.UtcNow.AddMinutes(3);
    for (int attempt = 1; ; attempt++)
    {
        using var scope = app.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<TracksterContext>();
        try
        {
            db.Database.SetCommandTimeout(TimeSpan.FromMinutes(3));
            await db.Database.MigrateAsync();
            await DataSeeder.SeedIfEmpty(db,
                Path.Combine(app.Environment.ContentRootPath, "SeedData"),
                Path.Combine(app.Environment.ContentRootPath, MediaService.MediaImagesFolder),
                Path.Combine(app.Environment.ContentRootPath, UserService.ProfilePicturesFolder),
                scope.ServiceProvider.GetRequiredService<ILoggerFactory>().CreateLogger("Trackster.API.Database"));
            break;
        }
        catch (Microsoft.Data.SqlClient.SqlException e) when (DateTime.UtcNow < giveUpAt)
        {
            startupLogger.LogWarning(e, "Couldn't reach the database (attempt {Attempt}), trying again in {Delay}", attempt, delay);
            await Task.Delay(delay);
            delay = TimeSpan.FromSeconds(Math.Min(delay.TotalSeconds * 2, 30));
        }
    }
}
catch (Exception e)
{
    startupLogger.LogCritical(e, "The API couldn't start: preparing the database failed");
    throw;
}

// Keeps JSON bodies readable for error logs
app.Use(async (context, next) =>
{
    RequestDetails.EnableBodyRewind(context.Request);
    try
    {
        await next();
    }
    catch (Exception e) when (!context.Response.HasStarted)
    {
        var logger = context.RequestServices.GetRequiredService<ILoggerFactory>().CreateLogger("Trackster.API.Unhandled");
        using var scope = logger.BeginScope(RequestDetails.Scope(context));
        var body = await RequestDetails.BodyAsync(context.Request);
        logger.LogError(e, "Unhandled {ExceptionType} outside a controller in {Method} {Path}{Query}: {Message}. Request body: {Body}",
            e.GetType().Name, context.Request.Method, context.Request.Path, context.Request.QueryString, e.Message, body);

        context.Response.StatusCode = StatusCodes.Status500InternalServerError;
        await context.Response.WriteAsJsonAsync(new ErrorResponse
        {
            errors = new Dictionary<string, string[]>
            {
                ["ERROR"] = new[] { $"Server side error, please check logs (trace id {context.TraceIdentifier})" }
            },
            trace_id = context.TraceIdentifier
        });
    }
});
app.UseCors(CorsPolicy);
app.UseAuthentication();

// Swagger only while developing
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// Uploaded pictures are only for logged-in users
app.Use(async (context, next) =>
{
    var path = context.Request.Path;
    var isUpload = path.StartsWithSegments($"/{UserService.ProfilePicturesFolder}")
        || path.StartsWithSegments($"/{MediaService.MediaImagesFolder}");
    if (isUpload && context.User.Identity?.IsAuthenticated != true)
    {
        context.Response.StatusCode = StatusCodes.Status401Unauthorized;
        return;
    }
    await next();
});

// Uploaded profile pictures, kept outside the build output so they survive a rebuild
var profilePicturesDirectory = Path.Combine(app.Environment.ContentRootPath, UserService.ProfilePicturesFolder);
Directory.CreateDirectory(profilePicturesDirectory);
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(profilePicturesDirectory),
    RequestPath = $"/{UserService.ProfilePicturesFolder}"
});

// Posters and backdrops uploaded from the admin app
var mediaImagesDirectory = Path.Combine(app.Environment.ContentRootPath, MediaService.MediaImagesFolder);
Directory.CreateDirectory(mediaImagesDirectory);
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(mediaImagesDirectory),
    RequestPath = $"/{MediaService.MediaImagesFolder}"
});

app.UseAuthorization();

app.MapControllers();

try
{
    await app.RunAsync();
}
catch (Exception e)
{
    // E.g. the port is taken; the console may be gone by the time anyone looks
    startupLogger.LogCritical(e, "The API stopped unexpectedly");
    throw;
}

static string SqlConnectionString(IConfiguration configuration)
{
    var connection = new Microsoft.Data.SqlClient.SqlConnectionStringBuilder
    {
        DataSource = configuration["Database:Server"],
        InitialCatalog = configuration["Database:Name"],
        TrustServerCertificate = true,
        ConnectTimeout = 60
    };
    var user = configuration["Database:User"];
    if (string.IsNullOrWhiteSpace(user))
    {
        connection.IntegratedSecurity = true;
    }
    else
    {
        connection.UserID = user;
        connection.Password = configuration["Database:Password"];
    }
    return connection.ConnectionString;
}
