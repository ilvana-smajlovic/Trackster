using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services
{
    public static class MediaKinds
    {
        // A title is either a movie or a TV show, never both, so it can be registered as one only once
        public static async Task EnsureUnclassified(TracksterContext context, int mediaId)
        {
            if (!await context.Media.AnyAsync(m => m.media_id == mediaId))
            {
                throw new UserException("Title not found");
            }
            if (await context.Movies.AnyAsync(m => m.media_id == mediaId) || await context.TVShows.AnyAsync(s => s.media_id == mediaId))
            {
                throw new UserException("This media is already registered as a movie or TV show");
            }
        }
    }
}
