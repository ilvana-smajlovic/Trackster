using Microsoft.Extensions.Configuration;
using System.Net.Http.Json;
using System.Text.Json;

namespace Trackster.Services
{
    public class AzureTranslator : ITranslator
    {
        private const int MaxCharactersPerRequest = 10_000;
        private const int MaxTextsPerRequest = 100;

        private readonly HttpClient _httpClient;
        private readonly string? _key;
        private readonly string? _region;
        private readonly string _endpoint;

        public AzureTranslator(HttpClient httpClient, IConfiguration configuration)
        {
            _httpClient = httpClient;
            _key = configuration["Translator:Key"];
            // Needed for regional resources, e.g. "westeurope"; global ones leave it out
            _region = configuration["Translator:Region"];
            _endpoint = (configuration["Translator:Endpoint"] ?? throw new InvalidOperationException("Translator:Endpoint isn't set")).TrimEnd('/');
        }

        public bool IsConfigured => !string.IsNullOrWhiteSpace(_key);

        public async Task<List<string>> Translate(IReadOnlyList<string> texts, string toLanguage, CancellationToken cancellationToken = default)
        {
            if (!IsConfigured)
            {
                throw new InvalidOperationException("Translator:Key is not set");
            }

            var results = new List<string>(texts.Count);
            foreach (var batch in Batches(texts))
            {
                results.AddRange(await TranslateBatch(batch, toLanguage, cancellationToken));
            }
            return results;
        }

        private async Task<List<string>> TranslateBatch(List<string> texts, string toLanguage, CancellationToken cancellationToken)
        {
            var url = $"{_endpoint}/translate?api-version=3.0&to={Uri.EscapeDataString(toLanguage)}";
            using var request = new HttpRequestMessage(HttpMethod.Post, url)
            {
                // [{ "Text": "..." }]; the default options would write "text"
                Content = JsonContent.Create(texts.Select(x => new { Text = x }), options: new JsonSerializerOptions())
            };
            request.Headers.Add("Ocp-Apim-Subscription-Key", _key);
            if (!string.IsNullOrWhiteSpace(_region))
            {
                request.Headers.Add("Ocp-Apim-Subscription-Region", _region);
            }

            using var response = await _httpClient.SendAsync(request, cancellationToken);
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                // The body says why (wrong key, region, quota used up) and never holds the key
                throw new HttpRequestException($"Translator answered {(int)response.StatusCode}: {body}");
            }

            // [{ "translations": [{ "text": "...", "to": "bs" }] }, ...]
            using var document = JsonDocument.Parse(body);
            var translated = document.RootElement.EnumerateArray()
                .Select(x => x.GetProperty("translations")[0].GetProperty("text").GetString() ?? "")
                .ToList();

            if (translated.Count != texts.Count)
            {
                throw new FormatException($"Translator returned {translated.Count} texts for {texts.Count}");
            }
            return translated;
        }

        private static IEnumerable<List<string>> Batches(IReadOnlyList<string> texts)
        {
            var batch = new List<string>();
            var characters = 0;
            foreach (var text in texts)
            {
                if (batch.Count > 0 && (batch.Count == MaxTextsPerRequest || characters + text.Length > MaxCharactersPerRequest))
                {
                    yield return batch;
                    batch = new List<string>();
                    characters = 0;
                }
                batch.Add(text);
                characters += text.Length;
            }
            if (batch.Count > 0)
            {
                yield return batch;
            }
        }
    }
}
