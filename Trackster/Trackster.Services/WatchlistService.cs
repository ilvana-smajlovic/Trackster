using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public abstract class WatchlistService<TEntity, TSearch, TInsert, TUpdate> : BaseCRUDService<TEntity, TSearch, TInsert, TUpdate>
        where TEntity : class, IWatchlistEntry
        where TSearch : BaseSearchObject, IWatchlistSearch
        where TInsert : IWatchStateRequest
        where TUpdate : IWatchStateRequest
    {
        protected readonly ICurrentUser CurrentUser;

        protected WatchlistService(TracksterContext context, IMapper mapper, ICurrentUser currentUser) : base(context, mapper)
        {
            CurrentUser = currentUser;
        }

        protected abstract string Kind { get; }
        protected abstract string[] AllowedWatchStates { get; }
        protected abstract IQueryable<TEntity> WithItem(IQueryable<TEntity> query);
        protected abstract Expression<Func<TEntity, bool>> HasId(int id);
        protected abstract Expression<Func<TEntity, bool>> TitleStartsWith(string title);
        protected abstract Expression<Func<TEntity, bool>> IsItem(int userId, int itemId);
        protected abstract int ItemIdOf(TEntity entry);
        protected abstract int ItemIdOf(TInsert request);
        protected abstract void SetOwner(TInsert request, int userId);
        // The item's title id, or null when the movie or show doesn't exist
        protected abstract Task<int?> MediaIdOfItem(int itemId);

        public override IQueryable<TEntity> AddFilter(TSearch search, IQueryable<TEntity> query)
        {
            if (!CurrentUser.IsAdmin)
            {
                search.username = CurrentUser.Username;
            }

            query = WithItem(query.Include(x => x.user));
            if (!string.IsNullOrWhiteSpace(search.username))
            {
                query = query.Where(x => x.user.username == search.username);
            }
            if (!string.IsNullOrWhiteSpace(search.email))
            {
                query = query.Where(x => x.user.email.StartsWith(search.email));
            }
            if (!string.IsNullOrWhiteSpace(search.title))
            {
                query = query.Where(TitleStartsWith(search.title));
            }
            if (!string.IsNullOrWhiteSpace(search.watch_state))
            {
                query = query.Where(x => x.watch_state == search.watch_state);
            }
            return query.OrderByDescending(x => x.added_at);
        }

        public override Task<PagedResult<TEntity>> GetPaged(TSearch search)
        {
            return base.GetPaged(search ?? Activator.CreateInstance<TSearch>());
        }

        private void ValidateWatchState(string watchState)
        {
            if (!AllowedWatchStates.Contains(watchState))
            {
                throw new UserException($"Invalid watch state for a {Kind}: {watchState}");
            }
        }

        // Always added for the logged-in user, whatever user_id the app sends
        public override async Task<TEntity> Insert(TInsert request)
        {
            var userId = CurrentUser.RequireUserId();
            SetOwner(request, userId);
            if (string.IsNullOrWhiteSpace(request.watch_state))
            {
                request.watch_state = WatchStates.Planning;
            }
            ValidateWatchState(request.watch_state);

            var mediaId = await MediaIdOfItem(ItemIdOf(request))
                ?? throw new UserException($"{char.ToUpper(Kind[0])}{Kind[1..]} not found");
            if (await Context.Set<TEntity>().AnyAsync(IsItem(userId, ItemIdOf(request))))
            {
                throw new UserException($"{char.ToUpper(Kind[0])}{Kind[1..]} is already in the watchlist");
            }

            var entry = Mapper.Map<TEntity>(request);
            entry.added_at = DateTime.UtcNow;
            await WatchActivity.Record(Context, userId, mediaId, request.watch_state);

            Context.Set<TEntity>().Add(entry);
            await Context.SaveChangesAsync();
            return entry;
        }

        public override async Task<TEntity> Update(int id, TUpdate request)
        {
            var entry = await Context.Set<TEntity>().FirstOrDefaultAsync(HasId(id))
                ?? throw new NotFoundException("Watchlist item not found");
            return await MoveTo(entry, request.watch_state);
        }

        public async Task<TEntity> ChangeState(int id, string? username, string watchState)
        {
            return await MoveTo(await GetOwnedEntry(id, username), watchState);
        }

        private async Task<TEntity> MoveTo(TEntity entry, string watchState)
        {
            ValidateWatchState(watchState);
            entry.watch_state = watchState;
            await WatchActivity.Record(Context, entry.user_id, (await MediaIdOfItem(ItemIdOf(entry)))!.Value, watchState);
            await Context.SaveChangesAsync();
            return entry;
        }

        public async Task<TEntity> Remove(int id, string? username)
        {
            return await RemoveEntry(await GetOwnedEntry(id, username));
        }

        public override async Task<TEntity> Delete(int id)
        {
            return await RemoveEntry((await GetById(id))!);
        }

        private async Task<TEntity> RemoveEntry(TEntity entry)
        {
            Context.Set<TEntity>().Remove(entry);
            await WatchActivity.Record(Context, entry.user_id, (await MediaIdOfItem(ItemIdOf(entry)))!.Value, null);
            await Context.SaveChangesAsync();
            return entry;
        }

        public override async Task<TEntity> GetById(int id)
        {
            var entry = await Context.Set<TEntity>().FirstOrDefaultAsync(HasId(id))
                ?? throw new NotFoundException("Watchlist item not found");
            CurrentUser.RequireSelfOrAdmin(entry.user_id);
            return entry;
        }

        private async Task<TEntity> GetOwnedEntry(int id, string? username)
        {
            var entry = await Context.Set<TEntity>().Include(w => w.user).FirstOrDefaultAsync(HasId(id))
                ?? throw new NotFoundException("Watchlist item not found");
            if (entry.user.username != username)
            {
                throw new UserException("This watchlist item belongs to another user");
            }
            return entry;
        }
    }
}
