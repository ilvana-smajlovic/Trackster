using System.Security.Claims;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace Trackster.API.Logging
{
    public static class RequestDetails
    {
        private const int MaxBodyChars = 4000;

        // Never written to a log, wherever they appear in a JSON body
        private static readonly HashSet<string> SecretFields = new(StringComparer.OrdinalIgnoreCase)
        {
            "password", "password_repeat", "current_password", "code", "id_token",
            "session_token", "access_token", "token", "refresh_token"
        };

        // Lets the body be read again after model binding has read it
        public static void EnableBodyRewind(HttpRequest request)
        {
            if (request.ContentType?.Contains("json", StringComparison.OrdinalIgnoreCase) == true)
            {
                request.EnableBuffering();
            }
        }

        // Fields for a logging scope, so every line about this request carries them
        public static Dictionary<string, object?> Scope(HttpContext context)
        {
            var user = context.User;
            return new Dictionary<string, object?>
            {
                ["TraceId"] = context.TraceIdentifier,
                ["Method"] = context.Request.Method,
                ["Path"] = context.Request.Path.Value,
                ["Query"] = MaskQuery(context.Request.QueryString.Value),
                ["RouteValues"] = string.Join(", ", context.Request.RouteValues
                    .Where(v => v.Key is not ("controller" or "action"))
                    .Select(v => $"{v.Key}={v.Value}")),
                ["Endpoint"] = context.GetEndpoint()?.DisplayName,
                ["UserId"] = user.FindFirst(CurrentUser.UserIdClaim)?.Value,
                ["Username"] = user.FindFirst(ClaimTypes.NameIdentifier)?.Value,
                ["Client"] = context.Request.Headers.UserAgent.ToString(),
            };
        }

        // The JSON body with secrets masked, or a note on why it isn't shown
        public static async Task<string> BodyAsync(HttpRequest request)
        {
            if (request.ContentLength == 0 || (request.ContentLength == null && request.ContentType == null))
            {
                return "(none)";
            }
            if (request.ContentType?.Contains("json", StringComparison.OrdinalIgnoreCase) != true)
            {
                return $"({request.ContentType ?? "no content type"}, {request.ContentLength ?? 0} bytes, not logged)";
            }
            if (!request.Body.CanSeek)
            {
                return "(not buffered)";
            }

            request.Body.Position = 0;
            using var reader = new StreamReader(request.Body, Encoding.UTF8, leaveOpen: true);
            var text = await reader.ReadToEndAsync();
            request.Body.Position = 0;
            if (text.Length == 0)
            {
                return "(empty)";
            }

            try
            {
                var json = JsonNode.Parse(text);
                Mask(json);
                text = json?.ToJsonString() ?? text;
            }
            catch (JsonException)
            {
                // Not valid JSON: the binding error is the point, but still no secrets
                text = "(invalid JSON, not logged)";
            }
            return text.Length > MaxBodyChars ? text[..MaxBodyChars] + "...(cut)" : text;
        }

        private static void Mask(JsonNode? node)
        {
            switch (node)
            {
                case JsonObject obj:
                    foreach (var key in obj.Select(p => p.Key).ToList())
                    {
                        if (SecretFields.Contains(key)) obj[key] = "***";
                        else Mask(obj[key]);
                    }
                    break;
                case JsonArray array:
                    foreach (var item in array) Mask(item);
                    break;
            }
        }

        private static string? MaskQuery(string? query)
        {
            if (string.IsNullOrEmpty(query)) return query;
            var parts = query.TrimStart('?').Split('&').Select(p =>
            {
                var name = Uri.UnescapeDataString(p.Split('=')[0]);
                return SecretFields.Contains(name) ? $"{p.Split('=')[0]}=***" : p;
            });
            return "?" + string.Join('&', parts);
        }
    }
}
