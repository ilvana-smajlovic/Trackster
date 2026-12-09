using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services
{
    public class UserStatsService : IUserStatsService
    {
        private const int TopGenreCount = 5;

        private readonly TracksterContext _context;

        public UserStatsService(TracksterContext context)
        {
            _context = context;
        }

        // Planned titles haven't been watched, so they don't count
        public async Task<UserStats> GetForUser(int userId)
        {
            var username = await _context.Users.Where(u => u.user_id == userId)
                .Select(u => u.username)
                .FirstOrDefaultAsync()
                ?? throw new NotFoundException("User not found");
            return await GetForUser(username);
        }

        public async Task<UserStats> GetForUser(string? username)
        {
            var finishedMovies = _context.WatchlistMovie
                .Where(w => w.user.username == username && w.watch_state == WatchStates.Finished);
            var watchedShows = _context.WatchlistTVShow
                .Where(w => w.user.username == username && (w.watch_state == WatchStates.Finished || w.watch_state == WatchStates.Watching));

            var watchedMediaIds = finishedMovies.Select(w => w.movie.media_id)
                .Concat(watchedShows.Select(w => w.tvshow.media_id));

            return new UserStats
            {
                // Recorded as titles are finished (see WatchActivity)
                total_minutes = await _context.MediaStatistics
                    .Where(s => s.user.username == username && s.completed && !s.media.is_deleted)
                    .SumAsync(s => s.total_watch_time),
                movie_count = await finishedMovies.CountAsync(),
                tvshow_count = await watchedShows.CountAsync(),
                review_count = await _context.Reviews.CountAsync(r => r.user.username == username),
                // A title counts once per genre, even if the same genre was linked to it twice
                top_genres = await _context.GenreMedia
                    .Where(g => watchedMediaIds.Contains(g.media_id))
                    .GroupBy(g => g.genre.genre_name)
                    .Select(g => new GenreStat
                    {
                        genre_name = g.Key,
                        title_count = g.Select(x => x.media_id).Distinct().Count()
                    })
                    .OrderByDescending(g => g.title_count)
                    .ThenBy(g => g.genre_name)
                    .Take(TopGenreCount)
                    .ToListAsync()
            };
        }
    }
}
