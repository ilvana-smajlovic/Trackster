namespace Trackster.Services
{
    public interface ICurrentUser
    {
        int? UserId { get; }
        string? Username { get; }
        bool IsAdmin { get; }

        // The logged-in user's id; ForbiddenException when there is none
        int RequireUserId();

        // ForbiddenException unless the caller is an admin
        void RequireAdmin();

        // Admins may act on anyone's data, everyone else only on their own;
        // ForbiddenException otherwise
        void RequireSelfOrAdmin(int? ownerId);
    }
}
