using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public interface IDashboardService
    {
        Task<DashboardStats> Get();
        Task<PagedResult<TitleReportRow>> GetTitleReport(TitleReportSearchObject search);
    }

    public class DashboardService : IDashboardService
    {
        private const int TopCount = 5;
        private const int MonthsShown = 6;

        public static readonly string[] AgeGroups = { "Under 18", "18-29", "30-44", "45+" };

        private readonly TracksterContext _context;

        public DashboardService(TracksterContext context)
        {
            _context = context;
        }

        // Stats are about the people using the app, so admins are left out
        private IQueryable<Users> RegularUsers => _context.Users.Where(u => u.user_role.user_role_name != Roles.Admin);

        public async Task<DashboardStats> Get()
        {
            var now = DateTime.UtcNow;
            var regular = RegularUsers;
            var regularIds = regular.Select(u => u.user_id);
            var approved = _context.Reviews.Where(r => r.review_status_id == ReviewStatuses.Approved);

            // Everything users have watched, once per user and title; Media leaves out deleted titles
            var watchedMovies = _context.WatchlistMovie
                .Where(w => w.watch_state == WatchStates.Finished && regularIds.Contains(w.user_id)
                    && _context.Media.Any(m => m.media_id == w.movie.media_id))
                .Select(w => new { w.user_id, w.movie.media_id })
                .Distinct();
            var watchedShows = _context.WatchlistTVShow
                .Where(w => (w.watch_state == WatchStates.Finished || w.watch_state == WatchStates.Watching)
                    && regularIds.Contains(w.user_id) && _context.Media.Any(m => m.media_id == w.tvshow.media_id))
                .Select(w => new { w.user_id, w.tvshow.media_id })
                .Distinct();

            var stats = new DashboardStats
            {
                user_count = await regular.CountAsync(),
                new_users_last_30_days = await regular.CountAsync(u => u.created_at >= now.AddDays(-30)),
                movie_count = await _context.Movies.CountAsync(x => _context.Media.Any(m => m.media_id == x.media_id)),
                tvshow_count = await _context.TVShows.CountAsync(x => _context.Media.Any(m => m.media_id == x.media_id)),
                review_count = await approved.CountAsync(),
                pending_review_count = await _context.Reviews.CountAsync(r => r.review_status_id == ReviewStatuses.Pending
                    && _context.Media.Any(m => m.media_id == r.media_id)),
                average_rating = await approved.AverageAsync(r => (double?)r.rating) is double average
                    ? Math.Round(average, 1)
                    : null,
                users_with_reviews = await approved.Where(r => regularIds.Contains(r.user_id))
                    .Select(r => r.user_id).Distinct().CountAsync(),
            };

            // The genres of everything watched, counted per genre
            var watchedIds = watchedMovies.Select(w => w.media_id).Concat(watchedShows.Select(w => w.media_id));
            stats.top_genres = await watchedIds
                .Join(_context.GenreMedia, id => id, g => g.media_id, (id, g) => g.genre.genre_name)
                .GroupBy(name => name)
                .Select(g => new GenreStat { genre_name = g.Key, title_count = g.Count() })
                .OrderByDescending(g => g.title_count)
                .ThenBy(g => g.genre_name)
                .Take(TopCount)
                .ToListAsync();

            stats.popular_media = await PopularMedia(regularIds);

            // Age groups by birth date: born after t18 is under 18, and so on
            var today = now.Date;
            var t18 = today.AddYears(-18);
            var t30 = today.AddYears(-30);
            var t45 = today.AddYears(-45);
            var usersByAge = await regular.Where(u => u.birth_date != null)
                .GroupBy(u => u.birth_date > t18 ? 0 : u.birth_date > t30 ? 1 : u.birth_date > t45 ? 2 : 3)
                .Select(g => new { group = g.Key, count = g.Count() })
                .ToDictionaryAsync(g => g.group, g => g.count);
            var moviesByAge = await watchedMovies
                .Join(regular.Where(u => u.birth_date != null), w => w.user_id, u => u.user_id, (w, u) => u.birth_date)
                .GroupBy(b => b > t18 ? 0 : b > t30 ? 1 : b > t45 ? 2 : 3)
                .Select(g => new { group = g.Key, count = g.Count() })
                .ToDictionaryAsync(g => g.group, g => g.count);
            var showsByAge = await watchedShows
                .Join(regular.Where(u => u.birth_date != null), w => w.user_id, u => u.user_id, (w, u) => u.birth_date)
                .GroupBy(b => b > t18 ? 0 : b > t30 ? 1 : b > t45 ? 2 : 3)
                .Select(g => new { group = g.Key, count = g.Count() })
                .ToDictionaryAsync(g => g.group, g => g.count);
            stats.age_groups = AgeGroups
                .Select((name, i) => new AgeGroupStat
                {
                    age_group = name,
                    user_count = usersByAge.GetValueOrDefault(i),
                    movies_watched = moviesByAge.GetValueOrDefault(i),
                    tvshows_watched = showsByAge.GetValueOrDefault(i),
                })
                .ToList();
            stats.users_without_birth_date = stats.user_count - usersByAge.Values.Sum();

            var byGender = await regular
                .GroupBy(u => u.gender_id)
                .Select(g => new { gender_id = g.Key, count = g.Count() })
                .ToDictionaryAsync(g => g.gender_id ?? 0, g => g.count);
            stats.genders = (await _context.Genders.OrderBy(g => g.gender_id).ToListAsync())
                .Select(g => new CountStat { name = g.gender_name, count = byGender.GetValueOrDefault(g.gender_id) })
                .ToList();
            stats.users_without_gender = byGender.GetValueOrDefault(0);

            var firstMonth = new DateTime(now.Year, now.Month, 1, 0, 0, 0, DateTimeKind.Utc).AddMonths(-(MonthsShown - 1));
            var byMonth = await regular
                .Where(u => u.created_at >= firstMonth)
                .GroupBy(u => new { u.created_at.Year, u.created_at.Month })
                .Select(g => new { g.Key.Year, g.Key.Month, count = g.Count() })
                .ToListAsync();
            stats.new_users_by_month = Enumerable.Range(0, MonthsShown)
                .Select(i =>
                {
                    var start = firstMonth.AddMonths(i);
                    return new CountStat
                    {
                        name = start.ToString("yyyy-MM"),
                        count = byMonth.FirstOrDefault(m => m.Year == start.Year && m.Month == start.Month)?.count ?? 0
                    };
                })
                .ToList();

            return stats;
        }

        public static string AgeGroup(DateTime birthDate, DateTime today)
        {
            var age = today.Year - birthDate.Year;
            if (birthDate.Date > today.Date.AddYears(-age))
            {
                age--;
            }
            if (age < 18) return AgeGroups[0];
            if (age < 30) return AgeGroups[1];
            if (age < 45) return AgeGroups[2];
            return AgeGroups[3];
        }

        private Task<List<PopularMedia>> PopularMedia(IQueryable<int> regularIds)
        {
            var onLists = _context.WatchlistMovie.Select(w => new { w.user_id, w.movie.media_id })
                .Concat(_context.WatchlistTVShow.Select(w => new { w.user_id, w.tvshow.media_id }))
                .Where(w => regularIds.Contains(w.user_id))
                .Distinct();

            return _context.Media
                .Select(m => new PopularMedia
                {
                    media_id = m.media_id,
                    title = m.title,
                    picture = m.picture,
                    user_count = onLists.Count(w => w.media_id == m.media_id)
                })
                .Where(m => m.user_count > 0)
                .OrderByDescending(m => m.user_count)
                .ThenBy(m => m.title)
                .Take(TopCount)
                .ToListAsync();
        }

        public async Task<PagedResult<TitleReportRow>> GetTitleReport(TitleReportSearchObject search)
        {
            var query = _context.Media.AsQueryable();

            var term = search?.search?.Trim();
            if (!string.IsNullOrEmpty(term))
            {
                query = query.Where(m => m.title.Contains(term));
            }
            var type = search?.type?.Trim().ToLowerInvariant();
            if (type == "movie")
            {
                query = query.Where(m => _context.Movies.Any(x => x.media_id == m.media_id));
            }
            else if (type == "tvshow")
            {
                query = query.Where(m => _context.TVShows.Any(x => x.media_id == m.media_id));
            }
            if (search?.genre_id != null)
            {
                query = query.Where(m => _context.GenreMedia.Any(g => g.media_id == m.media_id && g.genre_id == search.genre_id));
            }
            var status = search?.status?.Trim().ToLowerInvariant();
            if (!string.IsNullOrEmpty(status))
            {
                // Titles from before the state machine have no state and count as active
                query = status == MediaStates.Active
                    ? query.Where(m => m.state_machine == null || m.state_machine == MediaStates.Active)
                    : query.Where(m => m.state_machine == status);
            }

            // Admins' own reviews and lists don't count
            var regularIds = RegularUsers.Select(u => u.user_id);
            var page = await query
                .Select(m => new
                {
                    m.media_id,
                    m.title,
                    m.release_date,
                    m.state_machine,
                    is_movie = _context.Movies.Any(x => x.media_id == m.media_id),
                    average_rating = _context.Reviews
                        .Where(r => r.media_id == m.media_id && r.review_status_id == ReviewStatuses.Approved && regularIds.Contains(r.user_id))
                        .Average(r => (double?)r.rating),
                    review_count = _context.Reviews
                        .Count(r => r.media_id == m.media_id && r.review_status_id == ReviewStatuses.Approved && regularIds.Contains(r.user_id)),
                    pending_review_count = _context.Reviews
                        .Count(r => r.media_id == m.media_id && r.review_status_id == ReviewStatuses.Pending && regularIds.Contains(r.user_id)),
                    // A title is a movie or a show, so one of these is always 0
                    watchlist_count =
                        _context.WatchlistMovie.Where(w => w.movie.media_id == m.media_id && regularIds.Contains(w.user_id)).Select(w => w.user_id).Distinct().Count()
                        + _context.WatchlistTVShow.Where(w => w.tvshow.media_id == m.media_id && regularIds.Contains(w.user_id)).Select(w => w.user_id).Distinct().Count(),
                    finished_count =
                        _context.WatchlistMovie.Where(w => w.movie.media_id == m.media_id && w.watch_state == WatchStates.Finished && regularIds.Contains(w.user_id)).Select(w => w.user_id).Distinct().Count()
                        + _context.WatchlistTVShow.Where(w => w.tvshow.media_id == m.media_id && w.watch_state == WatchStates.Finished && regularIds.Contains(w.user_id)).Select(w => w.user_id).Distinct().Count(),
                    favorite_count = _context.UserFavorites
                        .Where(f => f.media_id == m.media_id && regularIds.Contains(f.user_id)).Select(f => f.user_id).Distinct().Count(),
                })
                .OrderByDescending(r => r.watchlist_count)
                .ThenByDescending(r => r.average_rating ?? 0)
                .ThenBy(r => r.title)
                .ThenBy(r => r.media_id)
                .ToPagedAsync(search);

            // The genres of this page's titles, in one query
            var ids = page.ResultList.Select(r => r.media_id).ToList();
            var genres = (await _context.GenreMedia
                .Where(g => ids.Contains(g.media_id))
                .Select(g => new { g.media_id, g.genre.genre_name })
                .ToListAsync())
                .ToLookup(g => g.media_id, g => g.genre_name);

            return new PagedResult<TitleReportRow>
            {
                Count = page.Count,
                ResultList = page.ResultList.Select(m => new TitleReportRow
                {
                    media_id = m.media_id,
                    title = m.title,
                    type = m.is_movie ? "Movie" : "TV show",
                    release_year = m.release_date.Year,
                    genres = genres[m.media_id].Distinct().OrderBy(g => g).ToList(),
                    status = m.state_machine switch
                    {
                        MediaStates.Draft => "Draft",
                        MediaStates.Hidden => "Hidden",
                        _ => "Active",
                    },
                    average_rating = m.average_rating is double rating ? Math.Round(rating, 1) : null,
                    review_count = m.review_count,
                    pending_review_count = m.pending_review_count,
                    watchlist_count = m.watchlist_count,
                    finished_count = m.finished_count,
                    favorite_count = m.favorite_count,
                }).ToList()
            };
        }
    }
}
