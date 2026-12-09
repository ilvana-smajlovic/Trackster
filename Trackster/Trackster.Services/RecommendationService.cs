using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services
{
    public interface IRecommendationService
    {
        // Personal "For you" titles for the user, each with the reason it was picked
        Task<List<Recommendation>> GetForUser(string? username, int count);
    }

    public class RecommendationService : IRecommendationService
    {
        private const double Enjoyed = 0.6;
        // Only the closest users are asked, so distant tastes don't dilute the picks
        private const int MaxNeighbours = 30;
        private const double PreferredGenreBoost = 0.25;
        // A favourite genre counts as much as one fully liked title when finding the user's top genre
        private const double PreferredGenreWeight = 1.0;
        // How fast old activity fades: after this many days it counts ~68% as much
        private const double RecencyDays = 180;

        private readonly TracksterContext _context;

        public RecommendationService(TracksterContext context)
        {
            _context = context;
        }

        private class Feedback
        {
            public int? Rating;            // 1-10, from their review
            public bool Favorite;
            public string? WatchState;     // Planning, Watching or Finished (watchlist)
            public bool? Completed;        // MediaStatistics.completed
            public int WatchMinutes;       // MediaStatistics.total_watch_time
            public DateTime LastActivity;  // latest review, favorite, watchlist add or watch

            private bool Finished => Completed ?? WatchState == WatchStates.Finished;
            private bool Started => Completed == false || WatchState == WatchStates.Watching;

            // How much the user liked the title, 0-1
            public double Score
            {
                get
                {
                    if (Rating != null) return Rating.Value / 10.0;
                    if (Favorite) return 1.0;
                    if (Finished) return 0.75 + CommitmentBonus(WatchMinutes);
                    if (Started) return 0.65;
                    return 0.55; // Planning: interested, not yet a sign of liking
                }
            }

            // 0 to 0.15: about +0.05 for a 2-hour film, +0.10 for 10 hours, +0.15 from ~30 hours
            private static double CommitmentBonus(int minutes) =>
                minutes <= 0 ? 0 : Math.Min(0.15, 0.03 * Math.Log2(1 + minutes / 60.0));

            // Centred, so "didn't like" counts against and "liked" for
            public double Preference => Score - 0.5;

            // 1.0 for activity today, fading towards 0.5 for activity long ago
            public double Recency(DateTime now) =>
                0.5 + 0.5 * Math.Exp(-Math.Max(0, (now - LastActivity).TotalDays) / RecencyDays);

            // The strongest thing the user did, for the reason shown
            public string Reason =>
                Favorite ? RecommendationReasons.BecauseFavorited
                : Rating != null ? RecommendationReasons.BecauseRated
                : Finished || Started ? RecommendationReasons.BecauseWatched
                : RecommendationReasons.BecauseWatchlisted;
        }

        // At most 30 titles, so not paged
        public async Task<List<Recommendation>> GetForUser(string? username, int count)
        {
            count = Math.Clamp(count, 1, 30);
            var userId = await _context.Users.Where(u => u.username == username)
                .Select(u => (int?)u.user_id).FirstOrDefaultAsync()
                ?? throw new NotFoundException("User not found");
            var now = DateTime.UtcNow;

            var feedback = await LoadFeedback();
            var mine = feedback.GetValueOrDefault(userId) ?? new Dictionary<int, Feedback>();
            var preferred = await _context.UserPreferences
                .Where(p => p.user_id == userId)
                .SelectMany(p => p.preferred_genres)
                .ToDictionaryAsync(g => g.genre_id, g => g.genre_name);

            var visible = await _context.Media
                .Where(m => m.state_machine != MediaStates.Hidden && m.state_machine != MediaStates.Draft)
                .ToDictionaryAsync(m => m.media_id);
            var genresOf = (await _context.GenreMedia
                .Select(g => new { g.media_id, g.genre_id })
                .ToListAsync())
                .ToLookup(g => g.media_id, g => g.genre_id);

            // Anything the user already gave feedback on counts as seen
            bool IsNew(int mediaId, List<Recommendation> picked) =>
                visible.ContainsKey(mediaId) && !mine.ContainsKey(mediaId) &&
                picked.All(p => p.media.media_id != mediaId);

            var result = new List<Recommendation>();
            if (mine.Count > 0)
            {
                // Titles of the user's own hidden titles, which a reason may name
                var hiddenIds = mine.Keys.Where(id => !visible.ContainsKey(id)).ToList();
                var hiddenTitles = await _context.Media.Where(m => hiddenIds.Contains(m.media_id))
                    .ToDictionaryAsync(m => m.media_id, m => m.title);
                result.AddRange(FromSimilarUsers(userId, mine, feedback, visible, hiddenTitles, genresOf, preferred, now, count));
            }

            // Popularity: users who enjoyed the title
            var popularity = feedback.Values
                .SelectMany(f => f.Where(x => x.Value.Score >= Enjoyed).Select(x => x.Key))
                .GroupBy(id => id)
                .ToDictionary(g => g.Key, g => g.Count());
            int Popularity(int mediaId) => popularity.GetValueOrDefault(mediaId);

            // The genre the user watches most or likes, then popular titles in it
            if (result.Count < count)
            {
                var top = await TopGenre(mine, preferred, genresOf, now);
                if (top != null)
                {
                    var (genreId, genreName, fromWatching) = top.Value;
                    foreach (var id in visible.Keys
                        .Where(id => genresOf[id].Contains(genreId) && IsNew(id, result))
                        .OrderByDescending(Popularity).ThenByDescending(id => visible[id].rating)
                        .Take(count - result.Count)
                        .ToList())
                    {
                        result.Add(new Recommendation
                        {
                            media = visible[id],
                            reason = fromWatching ? RecommendationReasons.TopGenre : RecommendationReasons.PreferredGenre,
                            genre = genreName,
                            similar_users = Popularity(id),
                            score = 0
                        });
                    }
                }
            }

            // The rest: most enjoyed by everyone, favourite genres first
            if (result.Count < count)
            {
                foreach (var id in visible.Keys.Where(id => IsNew(id, result))
                    .OrderByDescending(id => genresOf[id].Any(preferred.ContainsKey))
                    .ThenByDescending(Popularity).ThenByDescending(id => visible[id].rating)
                    .Take(count - result.Count)
                    .ToList())
                {
                    var likedGenre = genresOf[id].Where(preferred.ContainsKey).Select(g => preferred[g]).FirstOrDefault();
                    result.Add(new Recommendation
                    {
                        media = visible[id],
                        reason = likedGenre != null ? RecommendationReasons.PreferredGenre : RecommendationReasons.Popular,
                        genre = likedGenre,
                        similar_users = Popularity(id),
                        score = 0
                    });
                }
            }

            return result;
        }

        private List<Recommendation> FromSimilarUsers(int userId, Dictionary<int, Feedback> mine,
            Dictionary<int, Dictionary<int, Feedback>> feedback, Dictionary<int, Media> visible,
            Dictionary<int, string> hiddenTitles, ILookup<int, int> genresOf, Dictionary<int, string> preferred, DateTime now, int count)
        {
            // Recent activity says more about the user's taste now
            var myWeights = mine.ToDictionary(m => m.Key, m => m.Value.Recency(now));

            var neighbours = feedback
                .Where(f => f.Key != userId)
                .Select(f => (userId: f.Key, items: f.Value, similarity: Similarity(mine, myWeights, f.Value)))
                .Where(n => n.similarity > 0)
                .OrderByDescending(n => n.similarity)
                .Take(MaxNeighbours)
                .ToList();

            // For each title the similar users enjoyed and this user hasn't seen
            var candidates = new Dictionary<int, (double weighted, double similaritySum, List<int> users)>();
            foreach (var n in neighbours)
            {
                foreach (var (mediaId, f) in n.items)
                {
                    if (f.Score < Enjoyed || mine.ContainsKey(mediaId) || !visible.ContainsKey(mediaId)) continue;

                    var c = candidates.GetValueOrDefault(mediaId, (0, 0, new List<int>()));
                    c.users.Add(n.userId);
                    candidates[mediaId] = (c.weighted + n.similarity * f.Score, c.similaritySum + n.similarity, c.users);
                }
            }

            var similarityOf = neighbours.ToDictionary(n => n.userId, n => n.similarity);
            var liked = mine.Where(m => m.Value.Score >= Enjoyed).ToList();

            double Rank(int mediaId, double weighted) =>
                weighted * (genresOf[mediaId].Any(preferred.ContainsKey) ? 1 + PreferredGenreBoost : 1);

            // Most enjoyed by the most similar users first
            return candidates
                .OrderByDescending(c => Rank(c.Key, c.Value.weighted))
                .ThenByDescending(c => visible[c.Key].rating)
                .Take(count)
                .Select(c =>
                {
                    var likedGenre = genresOf[c.Key].Where(preferred.ContainsKey).Select(g => preferred[g]).FirstOrDefault();
                    var recommendation = new Recommendation
                    {
                        media = visible[c.Key],
                        reason = RecommendationReasons.SimilarUsers,
                        genre = likedGenre,
                        similar_users = c.Value.users.Count,
                        // The predicted score: what similar users thought of it
                        score = Math.Round(c.Value.weighted / c.Value.similaritySum, 3)
                    };

                    // The user's own liked title that these same users liked most, favouring what the user watched lately
                    var anchor = liked
                        .Select(own => (own, weight: c.Value.users
                            .Where(u => feedback[u].TryGetValue(own.Key, out var theirs) && theirs.Score >= Enjoyed)
                            .Sum(u => similarityOf[u] * feedback[u][own.Key].Score) * own.Value.Score * myWeights[own.Key]))
                        .Where(a => a.weight > 0)
                        .OrderByDescending(a => a.weight)
                        .Select(a => (KeyValuePair<int, Feedback>?)a.own)
                        .FirstOrDefault();

                    if (anchor != null)
                    {
                        var own = anchor.Value;
                        recommendation.reason = own.Value.Reason;
                        recommendation.anchor_media_id = own.Key;
                        recommendation.anchor_title = visible.TryGetValue(own.Key, out var m)
                            ? m.title
                            : hiddenTitles.GetValueOrDefault(own.Key);
                        recommendation.anchor_rating = own.Value.Rating;
                    }
                    return recommendation;
                })
                .ToList();
        }

        // Cosine similarity of two users' centred scores, the first user's weighted by recency
        private static double Similarity(Dictionary<int, Feedback> a, Dictionary<int, double> weightsA,
            Dictionary<int, Feedback> b)
        {
            double dot = 0;
            foreach (var (mediaId, fa) in a)
            {
                if (b.TryGetValue(mediaId, out var fb)) dot += fa.Preference * weightsA[mediaId] * fb.Preference;
            }
            if (dot <= 0) return 0;

            var lengthA = Math.Sqrt(a.Sum(f => Math.Pow(f.Value.Preference * weightsA[f.Key], 2)));
            var lengthB = Math.Sqrt(b.Values.Sum(f => f.Preference * f.Preference));
            return lengthA == 0 || lengthB == 0 ? 0 : dot / (lengthA * lengthB);
        }

        private async Task<(int id, string name, bool fromWatching)?> TopGenre(Dictionary<int, Feedback> mine,
            Dictionary<int, string> preferred, ILookup<int, int> genresOf, DateTime now)
        {
            var watched = new Dictionary<int, double>();
            foreach (var (mediaId, f) in mine)
            {
                foreach (var genreId in genresOf[mediaId].Distinct())
                {
                    watched[genreId] = watched.GetValueOrDefault(genreId) + f.Score * f.Recency(now);
                }
            }

            var top = watched.Keys.Union(preferred.Keys)
                .Select(id => (id, weight: watched.GetValueOrDefault(id) + (preferred.ContainsKey(id) ? PreferredGenreWeight : 0)))
                .OrderByDescending(g => g.weight)
                .ThenBy(g => g.id)
                .Select(g => (int?)g.id)
                .FirstOrDefault();
            if (top == null) return null;

            var name = preferred.GetValueOrDefault(top.Value)
                ?? await _context.Genres.Where(g => g.genre_id == top.Value).Select(g => g.genre_name).FirstAsync();
            return (top.Value, name, watched.ContainsKey(top.Value));
        }

        private async Task<Dictionary<int, Dictionary<int, Feedback>>> LoadFeedback()
        {
            var all = new Dictionary<int, Dictionary<int, Feedback>>();
            Feedback For(int userId, int mediaId, DateTime at)
            {
                if (!all.TryGetValue(userId, out var items)) all[userId] = items = new();
                if (!items.TryGetValue(mediaId, out var f)) items[mediaId] = f = new Feedback();
                if (at > f.LastActivity) f.LastActivity = at;
                return f;
            }

            foreach (var r in await _context.Reviews.Select(r => new { r.user_id, r.media_id, r.rating, r.created_at }).ToListAsync())
            {
                if (r.rating >= 1 && r.rating <= 10) For(r.user_id, r.media_id, r.created_at).Rating = r.rating;
            }
            foreach (var f in await _context.UserFavorites.Select(f => new { f.user_id, f.media_id, f.added_at }).ToListAsync())
            {
                For(f.user_id, f.media_id, f.added_at).Favorite = true;
            }
            var watchlists = await _context.WatchlistMovie
                .Select(w => new { w.user_id, w.movie.media_id, w.watch_state, w.added_at })
                .Concat(_context.WatchlistTVShow
                    .Select(w => new { w.user_id, w.tvshow.media_id, w.watch_state, w.added_at }))
                .ToListAsync();
            foreach (var w in watchlists)
            {
                var f = For(w.user_id, w.media_id, w.added_at);
                // Further along wins if a title is somehow listed twice
                if (f.WatchState == null || StateRank(w.watch_state) > StateRank(f.WatchState))
                {
                    f.WatchState = w.watch_state;
                }
            }
            foreach (var s in await _context.MediaStatistics
                .Select(s => new { s.user_id, s.media_id, s.completed, s.total_watch_time, s.last_watched_at })
                .ToListAsync())
            {
                var f = For(s.user_id, s.media_id, s.last_watched_at);
                f.Completed = s.completed;
                f.WatchMinutes = s.total_watch_time;
            }
            return all;
        }

        private static int StateRank(string? state) => state switch
        {
            WatchStates.Finished => 3,
            WatchStates.Watching => 2,
            _ => 1
        };
    }
}
