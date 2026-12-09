using System.Text.Json;
using System.Text.Json.Serialization;
using Trackster.Model.Dtos;

namespace Trackster.API
{
    public class PrivateUserFieldsConverter : JsonConverter<UserDto>
    {
        private static readonly string[] PrivateFields = { "email", "birth_date", "gender", "gender_id", "language" };

        private readonly IHttpContextAccessor _http;
        private JsonSerializerOptions? _plainOptions;

        public PrivateUserFieldsConverter(IHttpContextAccessor http)
        {
            _http = http;
        }

        public override UserDto? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
        {
            return JsonSerializer.Deserialize<UserDto>(ref reader, PlainOptions(options));
        }

        public override void Write(Utf8JsonWriter writer, UserDto value, JsonSerializerOptions options)
        {
            var node = JsonSerializer.SerializeToNode(value, PlainOptions(options))!.AsObject();

            var context = _http.HttpContext;
            var caller = context?.User;
            var canSeeAll = caller != null && (caller.IsAdmin() || caller.UserId() == value.user_id)
                || context?.IsOwnAccount(value.user_id) == true;
            if (!canSeeAll)
            {
                foreach (var field in PrivateFields)
                {
                    node.Remove(field);
                }
            }

            node.WriteTo(writer, options);
        }

        // The same options without this converter, to write the fields as usual
        private JsonSerializerOptions PlainOptions(JsonSerializerOptions options)
        {
            if (_plainOptions == null)
            {
                var plain = new JsonSerializerOptions(options);
                plain.Converters.Remove(this);
                _plainOptions = plain;
            }
            return _plainOptions;
        }
    }
}
