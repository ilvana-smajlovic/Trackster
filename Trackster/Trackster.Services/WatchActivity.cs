using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services
{
    public static class WatchActivity
    {
        // Call after the watchlist entry changed; the caller saves
        public static async Task Record(TracksterContext context, int userId, int mediaId, string? watchState)
        {
            var stats = await context.MediaStatistics.FirstOrDefaultAsync(s => s.user_id == userId && s.media_id == mediaId);

            // Planned or taken off the list: not watched (any more)
            if (watchState is not (WatchStates.Watching or WatchStates.Finished))
            {
                if (stats != null) context.MediaStatistics.Remove(stats);
                return;
            }

            if (stats == null)
            {
                stats = new MediaStatistics { user_id = userId, media_id = mediaId };
                context.MediaStatistics.Add(stats);
            }
            stats.last_watched_at = DateTime.UtcNow;
            stats.completed = watchState == WatchStates.Finished;
            stats.total_watch_time = stats.completed ? await FullLength(context, mediaId) : 0;
        }

        public static async Task<int> FullLength(TracksterContext context, int mediaId)
        {
            var movie = await context.Movies.Where(m => m.media_id == mediaId).Select(m => m.runtime).FirstOrDefaultAsync();
            if (movie != null) return movie.Value;

            var show = await context.TVShows.Where(s => s.media_id == mediaId)
                .Select(s => new { s.episode_count, s.episode_runtime })
                .FirstOrDefaultAsync();
            return show == null ? 0 : (show.episode_count ?? 0) * (show.episode_runtime ?? 0);
        }
    }
}
