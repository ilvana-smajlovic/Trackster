using Trackster.Services;

namespace Trackster.API.Auth
{
    public class HttpCurrentUser : ICurrentUser
    {
        private readonly IHttpContextAccessor _http;

        public HttpCurrentUser(IHttpContextAccessor http)
        {
            _http = http;
        }

        private System.Security.Claims.ClaimsPrincipal? Principal => _http.HttpContext?.User;

        public int? UserId => Principal?.UserId();
        public string? Username => Principal?.Username();
        public bool IsAdmin => Principal?.IsAdmin() == true;

        public int RequireUserId() =>
            UserId ?? throw new Model.ForbiddenException();

        public void RequireAdmin()
        {
            if (!IsAdmin)
            {
                throw new Model.ForbiddenException();
            }
        }

        public void RequireSelfOrAdmin(int? ownerId)
        {
            if (!IsAdmin && (ownerId == null || ownerId != UserId))
            {
                throw new Model.ForbiddenException();
            }
        }
    }
}
