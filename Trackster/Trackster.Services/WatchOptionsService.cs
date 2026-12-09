using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services
{
    public interface IWatchOptionsService
    {
        // Where the title can be watched, from every source combined
        Task<List<WatchOption>> GetWatchOptions(int mediaId, string? region = null);
    }

    public class WatchOptionsService : IWatchOptionsService
    {
        private static readonly TimeSpan CacheFor = TimeSpan.FromHours(6);

        // TMDB's offer kinds, best first, and how we name them
        private static readonly (string tmdb, string type)[] OfferKinds =
        {
            ("flatrate", "stream"), ("free", "free"), ("ads", "ads"), ("rent", "rent"), ("buy", "buy")
        };

        // Different spellings of the same service, so they merge into one entry
        private static readonly Dictionary<string, string> Aliases = new()
        {
            ["amazonprimevideo"] = "primevideo",
            ["amazonprime"] = "primevideo",
            ["primevideowithads"] = "primevideo",
            ["hbomax"] = "max",
            ["hbo"] = "max",
            ["netflixbasicwithads"] = "netflix",
            ["netflixstandardwithads"] = "netflix",
            ["disney"] = "disneyplus",
            ["appletvplus"] = "appletv",
            ["skyshowtime"] = "skyshowtime",
        };

        private readonly TracksterContext _context;
        public const string HttpClientName = "Tmdb";

        private readonly HttpClient _http;
        private readonly IMemoryCache _cache;
        private readonly ILogger<WatchOptionsService> _logger;
        private readonly string? _tmdbKey;
        private readonly string _defaultRegion;
        private readonly string _tmdbApi;
        private readonly string _tmdbLogos;

        public WatchOptionsService(TracksterContext context, IHttpClientFactory httpClientFactory, IMemoryCache cache,
            IConfiguration configuration, ILogger<WatchOptionsService> logger)
        {
            _context = context;
            _http = httpClientFactory.CreateClient(HttpClientName);
            _cache = cache;
            _logger = logger;
            _tmdbKey = configuration["Tmdb:ApiKey"];
            _defaultRegion = (configuration["Tmdb:Region"] ?? throw new InvalidOperationException("Tmdb:Region isn't set")).ToUpperInvariant();
            _tmdbApi = configuration["Tmdb:BaseUrl"] ?? throw new InvalidOperationException("Tmdb:BaseUrl isn't set");
            _tmdbLogos = configuration["Tmdb:ImageBaseUrl"] ?? throw new InvalidOperationException("Tmdb:ImageBaseUrl isn't set");
        }

        public async Task<List<WatchOption>> GetWatchOptions(int mediaId, string? region = null)
        {
            region = string.IsNullOrWhiteSpace(region) || region.Length != 2
                ? _defaultRegion
                : region.ToUpperInvariant();

            var media = await _context.Media.Include(m => m.streaming_service)
                .FirstOrDefaultAsync(m => m.media_id == mediaId)
                ?? throw new NotFoundException("Title not found");

            var options = new Dictionary<string, WatchOption>();

            // Source 1: our own data
            var own = media.streaming_service;
            if (own != null && !string.IsNullOrWhiteSpace(own.service_name))
            {
                Merge(options, new WatchOption
                {
                    service_name = own.service_name,
                    url = own.url,
                    type = "stream",
                    sources = { "trackster" }
                });
            }

            // Source 2: TMDB's providers for this country
            foreach (var option in await GetTmdbOptions(media, region))
            {
                Merge(options, option);
            }

            // Links on known services go to their own site rather than TMDB's page
            var services = await _context.StreamingServices.ToListAsync();
            foreach (var option in options.Values)
            {
                var known = services.FirstOrDefault(s => Key(s.service_name) == Key(option.service_name));
                if (known != null && !string.IsNullOrWhiteSpace(known.url))
                {
                    option.url = known.url;
                }
            }

            // Streaming first, then free, with ads, rent and buy; ours before others
            return options.Values
                .OrderBy(o => Array.FindIndex(OfferKinds, k => k.type == o.type))
                .ThenByDescending(o => o.sources.Contains("trackster"))
                .ThenByDescending(o => o.sources.Count)
                .ToList();
        }

        private static void Merge(Dictionary<string, WatchOption> options, WatchOption option)
        {
            var key = Key(option.service_name);
            if (!options.TryGetValue(key, out var existing))
            {
                options[key] = option;
                return;
            }

            existing.logo ??= option.logo;
            existing.url ??= option.url;
            foreach (var source in option.sources.Where(s => !existing.sources.Contains(s)))
            {
                existing.sources.Add(source);
            }
            // Keep the best way of watching it, e.g. streaming over renting
            if (Array.FindIndex(OfferKinds, k => k.type == option.type) <
                Array.FindIndex(OfferKinds, k => k.type == existing.type))
            {
                existing.type = option.type;
            }
        }

        private static string Key(string name)
        {
            var key = Regex.Replace(name.ToLowerInvariant().Replace("+", "plus"), "[^a-z0-9]", "");
            return Aliases.TryGetValue(key, out var alias) ? alias : key;
        }

        private async Task<List<WatchOption>> GetTmdbOptions(Media media, string region)
        {
            if (string.IsNullOrWhiteSpace(_tmdbKey))
            {
                return new List<WatchOption>();
            }

            var cacheKey = $"watch-options:{media.media_id}:{region}";
            if (_cache.TryGetValue(cacheKey, out List<WatchOption>? cached) && cached != null)
            {
                return Copy(cached);
            }

            List<WatchOption> result;
            try
            {
                result = await FetchTmdbOptions(media, region);
            }
            catch (Exception e) when (e is HttpRequestException or TaskCanceledException or JsonException)
            {
                // Our own data still shows; try TMDB again on the next request
                _logger.LogWarning(e, "Couldn't get watch providers for media {Media} from TMDB", media.media_id);
                return new List<WatchOption>();
            }

            _cache.Set(cacheKey, result, CacheFor);
            return Copy(result);
        }

        // Merging changes the options, so callers get their own copies
        private static List<WatchOption> Copy(List<WatchOption> options) => options
            .Select(o => new WatchOption
            {
                service_name = o.service_name,
                url = o.url,
                logo = o.logo,
                type = o.type,
                sources = new List<string>(o.sources)
            }).ToList();

        private async Task<List<WatchOption>> FetchTmdbOptions(Media media, string region)
        {
            var isMovie = await _context.Movies.AnyAsync(m => m.media_id == media.media_id);
            var kind = isMovie ? "movie" : "tv";
            var yearParam = isMovie ? "year" : "first_air_date_year";

            var tmdbId = await FindTmdbId(kind, media.title, $"&{yearParam}={media.release_date.Year}")
                ?? await FindTmdbId(kind, media.title, "");
            if (tmdbId == null)
            {
                _logger.LogInformation("TMDB has no {Kind} matching media {Media}", kind, media.media_id);
                return new List<WatchOption>();
            }

            using var doc = await GetJson($"{kind}/{tmdbId}/watch/providers");
            if (!doc.RootElement.TryGetProperty("results", out var results) ||
                !results.TryGetProperty(region, out var country))
            {
                return new List<WatchOption>();
            }

            var link = country.TryGetProperty("link", out var linkValue) ? linkValue.GetString() : null;
            var options = new List<WatchOption>();

            foreach (var (tmdbKind, type) in OfferKinds)
            {
                if (!country.TryGetProperty(tmdbKind, out var providers)) continue;

                foreach (var provider in providers.EnumerateArray()
                    .OrderBy(p => p.TryGetProperty("display_priority", out var priority) ? priority.GetInt32() : 999))
                {
                    var name = provider.GetProperty("provider_name").GetString();
                    if (string.IsNullOrWhiteSpace(name)) continue;

                    var logoPath = provider.TryGetProperty("logo_path", out var logo) ? logo.GetString() : null;
                    options.Add(new WatchOption
                    {
                        service_name = name,
                        url = link,
                        logo = string.IsNullOrEmpty(logoPath) ? null : _tmdbLogos + logoPath,
                        type = type,
                        sources = { "tmdb" }
                    });
                }
            }

            return options;
        }

        private async Task<int?> FindTmdbId(string kind, string title, string extraParams)
        {
            using var doc = await GetJson($"search/{kind}?query={Uri.EscapeDataString(title)}{extraParams}");
            if (!doc.RootElement.TryGetProperty("results", out var results)) return null;

            var titleField = kind == "movie" ? "title" : "name";
            var wanted = Key(title);
            JsonElement? first = null;

            foreach (var result in results.EnumerateArray())
            {
                first ??= result;
                // Prefer an exact title match over TMDB's top hit
                if (result.TryGetProperty(titleField, out var name) && Key(name.GetString() ?? "") == wanted)
                {
                    return result.GetProperty("id").GetInt32();
                }
            }

            return first?.GetProperty("id").GetInt32();
        }

        private async Task<JsonDocument> GetJson(string path)
        {
            // TMDB gives two kinds of key: a v3 API key goes in the query, a read access token
            var isToken = _tmdbKey!.StartsWith("eyJ");
            var url = _tmdbApi + path;
            if (!isToken)
            {
                url += (url.Contains('?') ? "&" : "?") + "api_key=" + Uri.EscapeDataString(_tmdbKey);
            }

            using var request = new HttpRequestMessage(HttpMethod.Get, url);
            if (isToken)
            {
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _tmdbKey);
            }

            using var response = await _http.SendAsync(request);
            response.EnsureSuccessStatusCode();
            await using var stream = await response.Content.ReadAsStreamAsync();
            return await JsonDocument.ParseAsync(stream);
        }
    }
}
