using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public interface IActivityService
    {
        Task<PagedResult<ActivityItem>> GetMine(int userId, ActivitySearchObject search);
        Task<ActivityItem> GetMineById(int userId, string kind, int recordId);
    }

    // The user's own history: titles put on watchlists, reviews written and favorites, newest first
    public class ActivityService : IActivityService
    {
        public const string Watchlist = "watchlist";
        public const string Review = "review";
        public const string Favorite = "favorite";
        private static readonly string[] Kinds = { Watchlist, Review, Favorite };

        private readonly TracksterContext _context;

        public ActivityService(TracksterContext context)
        {
            _context = context;
        }

        public async Task<PagedResult<ActivityItem>> GetMine(int userId, ActivitySearchObject search)
        {
            var kind = search?.kind?.Trim().ToLowerInvariant();
            if (!string.IsNullOrEmpty(kind) && !Kinds.Contains(kind))
            {
                throw new UserException("Unknown kind of activity");
            }

            // Three tables, so they're combined and paged in memory; each only has this user's rows
            var items = await Load(userId, kind, recordId: null, search?.search?.Trim());
            return items
                .OrderByDescending(i => i.date)
                .ThenByDescending(i => i.record_id)
                .ToPaged(search);
        }

        // One record, only if it's the user's own
        public async Task<ActivityItem> GetMineById(int userId, string kind, int recordId)
        {
            kind = kind?.Trim().ToLowerInvariant() ?? "";
            if (!Kinds.Contains(kind))
            {
                throw new UserException("Unknown kind of activity");
            }
            return (await Load(userId, kind, recordId, term: null)).FirstOrDefault()
                ?? throw new NotFoundException("Not found. It may have been removed.");
        }

        private async Task<List<ActivityItem>> Load(int userId, string? kind, int? recordId, string? term)
        {
            var items = new List<ActivityItem>();
            var anyTitle = string.IsNullOrEmpty(term);

            // Navigations to Media leave out deleted titles
            if (string.IsNullOrEmpty(kind) || kind == Watchlist)
            {
                // Movie and show watchlists are separate tables, so their ids can clash
                var movies = await _context.WatchlistMovie
                    .Where(w => w.user_id == userId && (recordId == null || w.watclist_movie_id == recordId)
                        && (anyTitle || w.movie.media.title.Contains(term!)))
                    .Select(w => new { id = w.watclist_movie_id, w.movie.media, w.added_at, w.watch_state, is_movie = true })
                    .ToListAsync();
                var shows = await _context.WatchlistTVShow
                    .Where(w => w.user_id == userId && (recordId == null || w.watchlist_tvshow_id == -recordId)
                        && (anyTitle || w.tvshow.media.title.Contains(term!)))
                    .Select(w => new { id = -w.watchlist_tvshow_id, w.tvshow.media, w.added_at, w.watch_state, is_movie = false })
                    .ToListAsync();
                // The user rates a title by reviewing it, so that's the rating shown
                var ratings = await _context.Reviews
                    .Where(r => r.user_id == userId)
                    .GroupBy(r => r.media_id)
                    .Select(g => new { media_id = g.Key, rating = g.Max(r => r.rating) })
                    .ToDictionaryAsync(r => r.media_id, r => r.rating);
                foreach (var w in movies.Concat(shows).Where(w => w.media != null))
                {
                    var item = Item(Watchlist, w.id, w.media, w.is_movie, w.added_at);
                    item.watch_state = w.watch_state;
                    item.rating = ratings.TryGetValue(w.media.media_id, out var rating) ? rating : null;
                    items.Add(item);
                }
            }

            if (string.IsNullOrEmpty(kind) || kind == Review)
            {
                var reviews = await _context.Reviews
                    .Where(r => r.user_id == userId && (recordId == null || r.review_id == recordId)
                        && (anyTitle || r.media.title.Contains(term!)))
                    .Select(r => new
                    {
                        r.review_id,
                        r.media,
                        is_movie = _context.Movies.Any(m => m.media_id == r.media_id),
                        r.created_at,
                        r.rating,
                        r.review_text,
                        r.review_status_id,
                        r.rejection_reason,
                        likes = _context.ReviewReactions.Count(x => x.review_id == r.review_id && x.is_like),
                        dislikes = _context.ReviewReactions.Count(x => x.review_id == r.review_id && !x.is_like),
                    })
                    .ToListAsync();
                foreach (var r in reviews.Where(r => r.media != null))
                {
                    var item = Item(Review, r.review_id, r.media, r.is_movie, r.created_at);
                    item.rating = r.rating;
                    item.review_text = r.review_text;
                    item.review_status = ReviewStatuses.Names[r.review_status_id].ToLowerInvariant();
                    item.rejection_reason = r.rejection_reason;
                    item.like_count = r.likes;
                    item.dislike_count = r.dislikes;
                    items.Add(item);
                }
            }

            if (string.IsNullOrEmpty(kind) || kind == Favorite)
            {
                var favorites = await _context.UserFavorites
                    .Where(f => f.user_id == userId && (recordId == null || f.favorite_id == recordId)
                        && (anyTitle || f.media.title.Contains(term!)))
                    .Select(f => new { f.favorite_id, f.media, is_movie = _context.Movies.Any(m => m.media_id == f.media_id), f.added_at })
                    .ToListAsync();
                items.AddRange(favorites.Where(f => f.media != null).Select(f => Item(Favorite, f.favorite_id, f.media, f.is_movie, f.added_at)));
            }

            return items;
        }

        private static ActivityItem Item(string kind, int id, Media media, bool isMovie, DateTime date) => new()
        {
            kind = kind,
            record_id = id,
            media_id = media.media_id,
            title = media.title,
            picture = media.picture,
            media_type = isMovie ? "movie" : "tvshow",
            release_year = media.release_date.Year,
            date = date,
        };
    }
}
