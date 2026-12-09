using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using System.Collections.Concurrent;
using System.Globalization;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using Trackster.Model;

namespace Trackster.Services
{
    public class TheaterService : ITheaterService
    {
        // Half the width of the searched area, roughly 20 km
        private const double SearchRadiusKm = 20;
        private const double KmPerDegree = 111.32;
        private const int MaxResults = 40;
        private const int MaxQueryLength = 100;

        private static readonly Regex LanguageFormat = new Regex(@"^[a-z]{2}$");

        // Cinemas rarely change, so the same search is answered from memory for a while
        private static readonly TimeSpan CacheFor = TimeSpan.FromHours(6);
        private const int MaxCached = 500;
        private static readonly ConcurrentDictionary<string, (DateTime expires, string body)> Cache = new();

        private static readonly TimeSpan MinTimeBetweenRequests = TimeSpan.FromSeconds(1);
        private static readonly SemaphoreSlim RequestGate = new(1, 1);
        private static DateTime _lastRequest = DateTime.MinValue;

        private readonly HttpClient _httpClient;
        private readonly ILogger<TheaterService> _logger;
        private readonly string _nominatimUrl;
        private readonly string _userAgent;

        public TheaterService(HttpClient httpClient, IConfiguration configuration, ILogger<TheaterService> logger)
        {
            _httpClient = httpClient;
            _logger = logger;
            _nominatimUrl = configuration["OpenStreetMap:NominatimUrl"] ?? throw new InvalidOperationException("OpenStreetMap:NominatimUrl isn't set");
            _userAgent = configuration["OpenStreetMap:UserAgent"] ?? throw new InvalidOperationException("OpenStreetMap:UserAgent isn't set");
        }

        public async Task<List<Theater>> Search(double latitude, double longitude, string? query, string? language)
        {
            if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180)
            {
                throw new UserException("Location is not valid");
            }

            var text = query?.Trim() ?? "";
            if (text.Length > MaxQueryLength)
            {
                throw new UserException("Search is too long");
            }

            language = language != null && LanguageFormat.IsMatch(language) ? language : "en";

            try
            {
                var nearby = await FindCinemas(latitude, longitude, language);
                if (text.Length == 0)
                {
                    return nearby;
                }

                // First, cinemas near the map whose name matches
                var wanted = Simplify(text);
                var byName = nearby.Where(x => Simplify(x.name).Contains(wanted)).ToList();
                if (byName.Count > 0)
                {
                    return byName;
                }

                // Otherwise it's probably a place, so show the cinemas there
                var place = await FindPlace(text, language);
                return place == null
                    ? new List<Theater>()
                    : await FindCinemas(place.Value.latitude, place.Value.longitude, language);
            }
            catch (Exception e) when (e is HttpRequestException or TaskCanceledException or JsonException or KeyNotFoundException or InvalidOperationException or FormatException)
            {
                _logger.LogError(e, "Theater search failed");
                throw new UserException("Theater search is unavailable");
            }
        }

        private async Task<List<Theater>> FindCinemas(double latitude, double longitude, string language)
        {
            var latSpan = SearchRadiusKm / KmPerDegree;
            var lonSpan = latSpan / Math.Max(Math.Cos(latitude * Math.PI / 180), 0.01);

            // "cinema" is one of Nominatim's special phrases
            var body = await Get(new Dictionary<string, string>
            {
                ["q"] = "cinema",
                ["viewbox"] = string.Join(",", new[]
                {
                    longitude - lonSpan, latitude + latSpan, longitude + lonSpan, latitude - latSpan
                }.Select(x => Math.Round(x, 3).ToString(CultureInfo.InvariantCulture))),
                ["bounded"] = "1",
                ["limit"] = MaxResults.ToString(CultureInfo.InvariantCulture),
                ["addressdetails"] = "1",
                ["accept-language"] = language
            });

            return ParseCinemas(body)
                .OrderBy(x => DistanceSquared(x, latitude, longitude))
                .ToList();
        }

        private async Task<(double latitude, double longitude)?> FindPlace(string text, string language)
        {
            var body = await Get(new Dictionary<string, string>
            {
                ["q"] = text,
                ["limit"] = "1",
                ["accept-language"] = language
            });

            using var document = JsonDocument.Parse(body);
            var first = document.RootElement.EnumerateArray().FirstOrDefault();
            if (first.ValueKind != JsonValueKind.Object)
            {
                return null;
            }

            return (ReadCoordinate(first, "lat"), ReadCoordinate(first, "lon"));
        }

        private async Task<string> Get(Dictionary<string, string> parameters)
        {
            parameters["format"] = "jsonv2";
            var url = _nominatimUrl + "?" + string.Join("&", parameters
                .OrderBy(x => x.Key)
                .Select(x => $"{x.Key}={Uri.EscapeDataString(x.Value)}"));

            if (Cache.TryGetValue(url, out var cached) && cached.expires > DateTime.UtcNow)
            {
                return cached.body;
            }

            await RequestGate.WaitAsync();
            try
            {
                var wait = _lastRequest + MinTimeBetweenRequests - DateTime.UtcNow;
                if (wait > TimeSpan.Zero)
                {
                    await Task.Delay(wait);
                }

                using var request = new HttpRequestMessage(HttpMethod.Get, url);
                request.Headers.UserAgent.ParseAdd(_userAgent);

                using var response = await _httpClient.SendAsync(request);
                _lastRequest = DateTime.UtcNow;
                var body = await response.Content.ReadAsStringAsync();

                if (!response.IsSuccessStatusCode)
                {
                    _logger.LogError("Nominatim search failed with {Status}: {Body}", (int)response.StatusCode, body);
                    throw new UserException("Theater search is unavailable");
                }

                if (Cache.Count >= MaxCached)
                {
                    Cache.Clear();
                }
                Cache[url] = (DateTime.UtcNow + CacheFor, body);
                return body;
            }
            finally
            {
                RequestGate.Release();
            }
        }

        private static IEnumerable<Theater> ParseCinemas(string body)
        {
            using var document = JsonDocument.Parse(body);
            var theaters = new List<Theater>();

            foreach (var place in document.RootElement.EnumerateArray())
            {
                // The special phrase should only find cinemas, but make sure
                if (Text(place, "category") != "amenity" || Text(place, "type") != "cinema")
                {
                    continue;
                }

                // Unnamed cinemas can't be told apart on the map
                var name = Text(place, "name");
                if (string.IsNullOrWhiteSpace(name))
                {
                    continue;
                }

                theaters.Add(new Theater
                {
                    place_id = $"{Text(place, "osm_type")}/{place.GetProperty("osm_id").GetInt64()}",
                    name = name,
                    address = place.TryGetProperty("address", out var address) ? Address(address) : "",
                    latitude = ReadCoordinate(place, "lat"),
                    longitude = ReadCoordinate(place, "lon")
                });
            }

            return theaters;
        }

        private static double ReadCoordinate(JsonElement place, string name)
        {
            return double.Parse(place.GetProperty(name).GetString()!, CultureInfo.InvariantCulture);
        }

        private static string? Text(JsonElement element, string key)
        {
            return element.TryGetProperty(key, out var value) && value.ValueKind == JsonValueKind.String
                ? value.GetString()
                : null;
        }

        private static string Address(JsonElement address)
        {
            var street = string.Join(" ", new[] { Text(address, "road"), Text(address, "house_number") }
                .Where(x => !string.IsNullOrWhiteSpace(x)));
            var city = Text(address, "city") ?? Text(address, "town") ?? Text(address, "village");
            return string.Join(", ", new[] { street, city }.Where(x => !string.IsNullOrWhiteSpace(x)));
        }

        private static double DistanceSquared(Theater theater, double latitude, double longitude)
        {
            var dLat = theater.latitude - latitude;
            var dLon = (theater.longitude - longitude) * Math.Cos(latitude * Math.PI / 180);
            return dLat * dLat + dLon * dLon;
        }

        private static string Simplify(string text)
        {
            var decomposed = text.ToLowerInvariant().Replace('đ', 'd').Normalize(NormalizationForm.FormD);
            var builder = new StringBuilder(decomposed.Length);
            foreach (var c in decomposed)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark)
                {
                    builder.Append(c);
                }
            }
            return builder.ToString();
        }
    }
}
