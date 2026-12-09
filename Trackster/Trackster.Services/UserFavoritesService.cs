using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class UserFavoritesService : BaseCRUDService<UserFavorites, UserFavoriteSearchObject, UserFavoritesInsertRequest, UserFavoritesUpdateRequest>, IUserFavoritesService
    {
        private const int MaxAlsoFavorited = 20;

        private readonly ICurrentUser _currentUser;

        public UserFavoritesService(TracksterContext context, IMapper mapper, ICurrentUser currentUser) : base(context, mapper)
        {
            _currentUser = currentUser;
        }

        public override Task<PagedResult<UserFavorites>> GetPaged(UserFavoriteSearchObject search)
        {
            return base.GetPaged(search ?? new UserFavoriteSearchObject());
        }

        public override IQueryable<UserFavorites> AddFilter(UserFavoriteSearchObject search, IQueryable<UserFavorites> query)
        {
            if (!_currentUser.IsAdmin)
            {
                search.username = _currentUser.Username;
            }

            query = query.Include(x => x.user).Include(x => x.media);
            if (!string.IsNullOrWhiteSpace(search.username))
            {
                query = query.Where(x => x.user.username == search.username);
            }
            if (!string.IsNullOrWhiteSpace(search.email))
            {
                query = query.Where(x => x.user.email == search.email);
            }
            if (!string.IsNullOrWhiteSpace(search.title))
            {
                query = query.Where(x => x.media.title.Contains(search.title));
            }
            return query.OrderByDescending(x => x.added_at);
        }

        // Always added for the logged-in user, whatever user_id the app sends
        public override async Task<UserFavorites> Insert(UserFavoritesInsertRequest request)
        {
            request.user_id = _currentUser.RequireUserId();
            if (!await Context.Media.AnyAsync(m => m.media_id == request.media_id))
            {
                throw new UserException("Title not found");
            }
            if (await Context.UserFavorites.AnyAsync(f => f.user_id == request.user_id && f.media_id == request.media_id))
            {
                throw new UserException("Already in favorites");
            }

            var favorite = Mapper.Map<UserFavorites>(request);
            favorite.added_at = DateTime.UtcNow;
            Context.UserFavorites.Add(favorite);
            await Context.SaveChangesAsync();
            return favorite;
        }

        public async Task<Dictionary<int, List<string>>> GetAlsoFavorited(int userId)
        {
            var mine = Context.UserFavorites.Where(f => f.user_id == userId).Select(f => f.media_id);
            var others = await Context.UserFavorites
                .Where(f => f.user_id != userId && mine.Contains(f.media_id))
                .Select(f => new { f.media_id, f.user.username })
                .Distinct()
                .ToListAsync();
            return others
                .GroupBy(f => f.media_id)
                .ToDictionary(g => g.Key, g => g.Select(f => f.username).OrderBy(n => n).Take(MaxAlsoFavorited).ToList());
        }

        public override async Task<UserFavorites> GetById(int id)
        {
            var favorite = await Context.UserFavorites.FindAsync(id) ?? throw new NotFoundException("Favorite not found");
            _currentUser.RequireSelfOrAdmin(favorite.user_id);
            return favorite;
        }

        public override async Task<UserFavorites> Delete(int id)
        {
            var favorite = (await GetById(id))!;
            Context.UserFavorites.Remove(favorite);
            await Context.SaveChangesAsync();
            return favorite;
        }

        public async Task RemoveMine(int mediaId)
        {
            var userId = _currentUser.RequireUserId();
            var favorite = await Context.UserFavorites.FirstOrDefaultAsync(f => f.user_id == userId && f.media_id == mediaId);
            if (favorite != null)
            {
                Context.UserFavorites.Remove(favorite);
                await Context.SaveChangesAsync();
            }
        }
    }
}
