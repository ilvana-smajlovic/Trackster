using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using System.Globalization;
using System.Net;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class NewsService : BaseService<News, NewsSearchObject>, INewsService
    {
        private const int MaxTitleLength = 500;
        private const int MaxSummaryLength = 1000;
        private const int MaxUrlLength = 850;
        private const int MaxImageUrlLength = 1000;
        private const int MaxSourceLength = 200;

        private static readonly XNamespace MediaNs = "http://search.yahoo.com/mrss/";
        private static readonly XNamespace ContentNs = "http://purl.org/rss/1.0/modules/content/";

        private static readonly Regex HiddenHtml = new Regex(@"<(script|style)\b.*?</\1\s*>", RegexOptions.IgnoreCase | RegexOptions.Singleline);
        private static readonly Regex HtmlTag = new Regex(@"<[^>]*>");
        private static readonly Regex Whitespace = new Regex(@"\s+");
        private static readonly Regex ImageTag = new Regex(@"<img\b[^>]*?\bsrc\s*=\s*[""']([^""']+)[""']", RegexOptions.IgnoreCase);
        private static readonly Regex ReadMoreMarker = new Regex(@"\s*\[(…|\.\.\.)\]\s*$");
        private static readonly Regex NumericOffset = new Regex(@"([+-])(\d{2})(\d{2})$");

        // RFC 822 dates may name the zone instead of giving an offset
        private static readonly Dictionary<string, string> ZoneOffsets = new()
        {
            ["UT"] = "+00:00", ["UTC"] = "+00:00", ["GMT"] = "+00:00", ["Z"] = "+00:00",
            ["EST"] = "-05:00", ["EDT"] = "-04:00",
            ["CST"] = "-06:00", ["CDT"] = "-05:00",
            ["MST"] = "-07:00", ["MDT"] = "-06:00",
            ["PST"] = "-08:00", ["PDT"] = "-07:00",
        };

        public const string HttpClientName = "News";

        private readonly HttpClient _httpClient;
        private readonly ILogger<NewsService> _logger;
        private readonly List<string> _feeds;
        private readonly int _keepDays;
        private readonly INotificationSender _notificationSender;
        private readonly TimeSpan _notifyEvery;
        private readonly ITranslator _translator;

        public const string TranslatedLanguage = "bs";
        // Each refresh translates this many articles at most, newest first
        private const int MaxTranslatedPerRefresh = 100;

        public NewsService(TracksterContext context, IMapper mapper, IHttpClientFactory httpClientFactory, IConfiguration configuration, ILogger<NewsService> logger, INotificationSender notificationSender, ITranslator translator) : base(context, mapper)
        {
            _httpClient = httpClientFactory.CreateClient(HttpClientName);
            _logger = logger;
            _notificationSender = notificationSender;
            _translator = translator;
            _notifyEvery = TimeSpan.FromHours(PositiveNumber(configuration, "News:NotifyEveryHours"));
            _feeds = configuration.GetSection("News:Feeds").GetChildren()
                .Select(x => x.Value)
                .Where(x => !string.IsNullOrWhiteSpace(x))
                .Select(x => x!)
                .ToList();
            _keepDays = (int)PositiveNumber(configuration, "News:KeepDays");
        }

        // A setting from .env that must be a number above zero
        private static double PositiveNumber(IConfiguration configuration, string key)
        {
            return double.TryParse(configuration[key], NumberStyles.Float, CultureInfo.InvariantCulture, out var value) && value > 0
                ? value
                : throw new InvalidOperationException($"{key} must be a number above 0");
        }

        public override IQueryable<News> AddFilter(NewsSearchObject search, IQueryable<News> query)
        {
            if (!string.IsNullOrWhiteSpace(search?.source))
            {
                query = query.Where(x => x.source == search.source);
            }

            return query.OrderByDescending(x => x.published_at).ThenByDescending(x => x.news_id);
        }

        public async Task<int> RefreshFeeds(CancellationToken cancellationToken = default)
        {
            var articles = new List<News>();

            // One site being down or changing its feed shouldn't stop the others
            foreach (var feed in _feeds)
            {
                try
                {
                    var xml = await _httpClient.GetStringAsync(feed, cancellationToken);
                    var parsed = ParseFeed(xml, new Uri(feed).Host);
                    _logger.LogInformation("Read {Count} articles from {Feed}", parsed.Count, feed);
                    articles.AddRange(parsed);
                }
                catch (Exception e) when (e is HttpRequestException or XmlException or FormatException
                    || (e is TaskCanceledException && !cancellationToken.IsCancellationRequested))
                {
                    _logger.LogWarning(e, "Couldn't read news feed {Feed}", feed);
                }
            }

            // Two feeds can carry the same story
            articles = articles.GroupBy(x => x.url).Select(g => g.First()).ToList();

            var urls = articles.Select(x => x.url).ToList();
            var stored = (await Context.News
                .Where(x => urls.Contains(x.url))
                .Select(x => x.url)
                .ToListAsync(cancellationToken))
                .ToHashSet();

            var now = DateTime.UtcNow;
            var cutoff = now.AddDays(-_keepDays);
            var newArticles = articles.Where(x => !stored.Contains(x.url) && x.published_at >= cutoff).ToList();

            foreach (var article in newArticles)
            {
                article.created_at = now;
            }

            Context.News.AddRange(newArticles);
            await Context.SaveChangesAsync(cancellationToken);

            // Old news only takes up space; the app never pages back that far
            var removed = await Context.News.Where(x => x.published_at < cutoff).ExecuteDeleteAsync(cancellationToken);

            _logger.LogInformation("News refresh saved {New} new articles and removed {Removed} old ones", newArticles.Count, removed);

            await TranslateArticles(cancellationToken);

            if (newArticles.Count > 0)
            {
                await NotifyAboutNews(now, cancellationToken);
            }

            return newArticles.Count;
        }

        private static readonly int NewsTypeId = NotificationTypes.IdOf(NotificationTypes.News);

        private async Task NotifyAboutNews(DateTime now, CancellationToken cancellationToken)
        {
            var lastSent = await Context.Notifications
                .Where(x => x.notification_type_id == NewsTypeId)
                .MaxAsync(x => (DateTime?)x.scheduled_time, cancellationToken);

            if (lastSent != null && now - lastSent.Value < _notifyEvery)
            {
                return;
            }

            var since = lastSent ?? now - _notifyEvery;
            var fresh = Context.News.Where(x => x.created_at > since);
            var count = await fresh.CountAsync(cancellationToken);
            var latest = await fresh
                .OrderByDescending(x => x.published_at)
                .Select(x => new { x.title, x.title_bs })
                .FirstOrDefaultAsync(cancellationToken);

            if (count == 0 || latest == null)
            {
                return;
            }

            // Accounts switched off by an admin don't get anything
            var userIds = await Context.Users
                .Where(x => x.status != false)
                .Select(x => x.user_id)
                .ToListAsync(cancellationToken);

            await _notificationSender.Notify(userIds, NotificationTypes.News,
                language => NotificationTexts.News(language, count,
                    language == TranslatedLanguage && latest.title_bs != null ? latest.title_bs : latest.title));
            await Context.SaveChangesAsync(cancellationToken);
        }

        // Translates the newest articles that don't have a translation yet
        private async Task TranslateArticles(CancellationToken cancellationToken)
        {
            if (!_translator.IsConfigured)
            {
                return;
            }

            var articles = await Context.News
                .Where(x => x.title_bs == null)
                .OrderByDescending(x => x.published_at)
                .Take(MaxTranslatedPerRefresh)
                .ToListAsync(cancellationToken);
            if (articles.Count == 0)
            {
                return;
            }

            try
            {
                // Every title, plus the summaries that aren't empty, in one list
                var texts = articles.Select(x => x.title)
                    .Concat(articles.Where(x => x.summary.Length > 0).Select(x => x.summary))
                    .ToList();
                var translated = await _translator.Translate(texts, TranslatedLanguage, cancellationToken);

                var next = articles.Count;
                for (var i = 0; i < articles.Count; i++)
                {
                    articles[i].title_bs = Truncate(CleanText(translated[i]), 1000);
                    articles[i].summary_bs = articles[i].summary.Length > 0
                        ? Truncate(CleanText(translated[next++]), 2 * MaxSummaryLength)
                        : "";
                }

                await Context.SaveChangesAsync(cancellationToken);
                _logger.LogInformation("Translated {Count} news articles", articles.Count);
            }
            catch (Exception e) when (e is HttpRequestException or JsonException or FormatException or KeyNotFoundException or IndexOutOfRangeException or InvalidOperationException
                || (e is TaskCanceledException && !cancellationToken.IsCancellationRequested))
            {
                _logger.LogWarning(e, "Couldn't translate news; it stays in English for now");
            }
        }

        // Reads an RSS 2.0 document. Items without a title or a web link are skipped.
        public static List<News> ParseFeed(string xml, string fallbackSource)
        {
            var settings = new XmlReaderSettings
            {
                // Feeds come from other sites, so never load anything a DTD points to
                DtdProcessing = DtdProcessing.Ignore,
                XmlResolver = null
            };

            XDocument document;
            using (var text = new StringReader(xml))
            using (var reader = XmlReader.Create(text, settings))
            {
                document = XDocument.Load(reader);
            }

            var channel = document.Root?.Element("channel");
            if (channel == null)
            {
                throw new FormatException("Not an RSS 2.0 feed");
            }

            var source = Truncate(CleanText(channel.Element("title")?.Value), MaxSourceLength);
            if (source.Length == 0)
            {
                source = fallbackSource;
            }

            var articles = new List<News>();

            foreach (var item in channel.Elements("item"))
            {
                var title = CleanText(item.Element("title")?.Value);
                var url = GetLink(item);
                if (title.Length == 0 || url == null || url.Length > MaxUrlLength)
                {
                    continue;
                }

                var description = item.Element("description")?.Value;
                var content = item.Element(ContentNs + "encoded")?.Value;

                var summary = CleanText(description);
                if (summary.Length == 0)
                {
                    summary = CleanText(content);
                }

                var image = GetImage(item, description, content);

                articles.Add(new News
                {
                    title = Truncate(title, MaxTitleLength),
                    summary = Truncate(ReadMoreMarker.Replace(summary, ""), MaxSummaryLength),
                    url = url,
                    image_url = image != null && image.Length <= MaxImageUrlLength ? image : null,
                    source = source,
                    // Without a date, treat the article as new when it was first seen
                    published_at = ParseDate(item.Element("pubDate")?.Value) ?? DateTime.UtcNow
                });
            }

            return articles;
        }

        private static string? GetLink(XElement item)
        {
            var link = item.Element("link")?.Value.Trim();
            if (IsWebUrl(link))
            {
                return link;
            }

            // The guid is the article's address unless the feed says otherwise
            var guid = item.Element("guid");
            var guidIsLink = guid?.Attribute("isPermaLink")?.Value != "false";
            var guidValue = guid?.Value.Trim();
            return guidIsLink && IsWebUrl(guidValue) ? guidValue : null;
        }

        private static string? GetImage(XElement item, string? description, string? content)
        {
            var candidates = item.Elements(MediaNs + "content")
                .Where(x => (string?)x.Attribute("medium") == "image" || ((string?)x.Attribute("type"))?.StartsWith("image/") == true)
                .Concat(item.Elements(MediaNs + "group").Elements(MediaNs + "content"))
                .Concat(item.Elements(MediaNs + "thumbnail"))
                .Concat(item.Elements("enclosure").Where(x => ((string?)x.Attribute("type"))?.StartsWith("image/") == true))
                .Select(x => ((string?)x.Attribute("url"))?.Trim());

            var image = candidates.FirstOrDefault(IsWebUrl);
            if (image != null)
            {
                return image;
            }

            // Some feeds only have the picture inside the article's HTML
            foreach (var html in new[] { content, description })
            {
                var match = html == null ? null : ImageTag.Match(html);
                if (match?.Success == true)
                {
                    var src = WebUtility.HtmlDecode(match.Groups[1].Value).Trim();
                    if (IsWebUrl(src))
                    {
                        return src;
                    }
                }
            }

            return null;
        }

        private static bool IsWebUrl(string? value)
        {
            return Uri.TryCreate(value, UriKind.Absolute, out var uri)
                && (uri.Scheme == Uri.UriSchemeHttps || uri.Scheme == Uri.UriSchemeHttp);
        }

        private static string CleanText(string? value)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                return "";
            }

            var text = HiddenHtml.Replace(value, " ");
            text = HtmlTag.Replace(text, " ");
            text = WebUtility.HtmlDecode(text);
            return Whitespace.Replace(text, " ").Trim();
        }

        private static string Truncate(string value, int maxLength)
        {
            if (value.Length <= maxLength)
            {
                return value;
            }

            var cut = value.Substring(0, maxLength - 1);
            var lastSpace = cut.LastIndexOf(' ');
            if (lastSpace > maxLength / 2)
            {
                cut = cut.Substring(0, lastSpace);
            }
            return cut.TrimEnd() + "…";
        }

        public static DateTime? ParseDate(string? value)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                return null;
            }

            var text = value.Trim();

            // The weekday is optional and only gets in the way of parsing
            var comma = text.IndexOf(',');
            if (comma >= 0)
            {
                text = text.Substring(comma + 1).Trim();
            }

            var lastSpace = text.LastIndexOf(' ');
            if (lastSpace > 0 && ZoneOffsets.TryGetValue(text.Substring(lastSpace + 1).ToUpperInvariant(), out var offset))
            {
                text = text.Substring(0, lastSpace) + " " + offset;
            }
            else
            {
                // "+0000" -> "+00:00", which .NET understands
                text = NumericOffset.Replace(text, "$1$2:$3");
            }

            if (DateTimeOffset.TryParse(text, CultureInfo.InvariantCulture, DateTimeStyles.AssumeUniversal, out var date))
            {
                return date.UtcDateTime;
            }

            return null;
        }
    }
}
