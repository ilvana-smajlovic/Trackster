using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class WatchlistTVShowService : WatchlistService<WatchlistTVShow, WatchlistTVShowSearchObject, WatchlistTVShowInsertRequest, WatchlistTVShowUpdateRequest>, IWatchlistTVShowService
    {
        public WatchlistTVShowService(TracksterContext context, IMapper mapper, ICurrentUser currentUser) : base(context, mapper, currentUser)
        {
        }

        protected override string Kind => "TV show";
        protected override string[] AllowedWatchStates => new[] { WatchStates.Planning, WatchStates.Watching, WatchStates.Finished };

        protected override IQueryable<WatchlistTVShow> WithItem(IQueryable<WatchlistTVShow> query) =>
            query.Include(x => x.tvshow).ThenInclude(s => s.media);
        protected override Expression<Func<WatchlistTVShow, bool>> HasId(int id) => w => w.watchlist_tvshow_id == id;
        protected override Expression<Func<WatchlistTVShow, bool>> TitleStartsWith(string title) => w => w.tvshow.media.title.StartsWith(title);
        protected override Expression<Func<WatchlistTVShow, bool>> IsItem(int userId, int itemId) => w => w.user_id == userId && w.tvshow_id == itemId;
        protected override int ItemIdOf(WatchlistTVShow entry) => entry.tvshow_id;
        protected override int ItemIdOf(WatchlistTVShowInsertRequest request) => request.tvshow_id;
        protected override void SetOwner(WatchlistTVShowInsertRequest request, int userId) => request.user_id = userId;

        protected override async Task<int?> MediaIdOfItem(int itemId) =>
            await Context.TVShows.Where(x => x.tvshow_id == itemId).Select(x => (int?)x.media_id).FirstOrDefaultAsync();
    }
}
