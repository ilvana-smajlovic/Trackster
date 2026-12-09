namespace Trackster.Model
{
    public static class Roles
    {
        public const string Admin = "Admin";
        public const string Regular = "Regular";
    }

    public static class MediaStates
    {
        // A title that doesn't exist yet, for AllowedActions
        public const string Initial = "initial";
        // Being prepared by an admin; users don't see it yet
        public const string Draft = "draft";
        public const string Active = "active";
        public const string Hidden = "hidden";
    }

    public static class WatchStates
    {
        public const string Planning = "Planning";
        public const string Watching = "Watching";
        public const string Finished = "Finished";
    }
}
