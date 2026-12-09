using System.Security.Claims;
using Trackster.Model;

namespace Trackster.API
{
    public static class CurrentUser
    {
        public const string UserIdClaim = "user_id";
        public const string SessionIdClaim = "sid";

        private const string OwnAccountKey = "trackster.own_account";

        // Login and sign-up answer with the account before the request is authenticated
        public static void MarkOwnAccount(this HttpContext context, int? userId)
        {
            if (userId != null)
            {
                context.Items[OwnAccountKey] = userId.Value;
            }
        }

        public static bool IsOwnAccount(this HttpContext context, int userId) =>
            context.Items.TryGetValue(OwnAccountKey, out var id) && id is int own && own == userId;

        public static string? Username(this ClaimsPrincipal user) =>
            user.FindFirst(ClaimTypes.NameIdentifier)?.Value;

        public static int? UserId(this ClaimsPrincipal user) =>
            int.TryParse(user.FindFirst(UserIdClaim)?.Value, out var id) ? id : null;

        public static bool IsAdmin(this ClaimsPrincipal user) =>
            user.IsInRole(Roles.Admin);

        public static int RequireUserId(this ClaimsPrincipal user) =>
            user.UserId() ?? throw new ForbiddenException();

        public static int RequireSessionId(this ClaimsPrincipal user) =>
            int.TryParse(user.FindFirst(SessionIdClaim)?.Value, out var id) ? id : throw new ForbiddenException();

    }
}
