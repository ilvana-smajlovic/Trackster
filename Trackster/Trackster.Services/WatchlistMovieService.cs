using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class WatchlistMovieService : WatchlistService<WatchlistMovie, WatchlistMovieSearchObject, WatchlistMovieInsertRequest, WatchlistMovieUpdateRequest>, IWatchlistMovieService
    {
        public WatchlistMovieService(TracksterContext context, IMapper mapper, ICurrentUser currentUser) : base(context, mapper, currentUser)
        {
        }

        protected override string Kind => "movie";
        // Movies can't be "Watching", only planned or finished
        protected override string[] AllowedWatchStates => new[] { WatchStates.Planning, WatchStates.Finished };

        protected override IQueryable<WatchlistMovie> WithItem(IQueryable<WatchlistMovie> query) =>
            query.Include(x => x.movie).ThenInclude(m => m.media);
        protected override Expression<Func<WatchlistMovie, bool>> HasId(int id) => w => w.watclist_movie_id == id;
        protected override Expression<Func<WatchlistMovie, bool>> TitleStartsWith(string title) => w => w.movie.media.title.StartsWith(title);
        protected override Expression<Func<WatchlistMovie, bool>> IsItem(int userId, int itemId) => w => w.user_id == userId && w.movie_id == itemId;
        protected override int ItemIdOf(WatchlistMovie entry) => entry.movie_id;
        protected override int ItemIdOf(WatchlistMovieInsertRequest request) => request.movie_id;
        protected override void SetOwner(WatchlistMovieInsertRequest request, int userId) => request.user_id = userId;

        protected override async Task<int?> MediaIdOfItem(int itemId) =>
            await Context.Movies.Where(x => x.movie_id == itemId).Select(x => (int?)x.media_id).FirstOrDefaultAsync();
    }
}
