using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class UserPreferenceService : BaseCRUDService<UserPreferences, UserPreferenceSearchObject, UserPreferenceInsertRequest, UserPreferenceUpdateRequest>, IUserPreferenceService
    {
        public const int MaxGenres = 10;

        public UserPreferenceService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public override IQueryable<UserPreferences> AddFilter(UserPreferenceSearchObject search, IQueryable<UserPreferences> query)
        {
            query = query.Include(p => p.preferred_genres);
            if (search?.preference_id != null) query = query.Where(x => x.preference_id == search.preference_id);
            if (search?.user_id != null) query = query.Where(x => x.user_id == search.user_id);
            return query.OrderBy(x => x.preference_id);
        }

        // At most MaxGenres, so not paged
        public Task<List<Genres>> GetMyGenres(int userId)
        {
            return Context.UserPreferences
                .Where(p => p.user_id == userId)
                .SelectMany(p => p.preferred_genres)
                .OrderBy(g => g.genre_name)
                .ToListAsync();
        }

        public async Task<List<Genres>> SetMyGenres(int userId, List<int> genreIds)
        {
            var preference = await Context.UserPreferences.Include(p => p.preferred_genres)
                .FirstOrDefaultAsync(p => p.user_id == userId);
            if (preference == null)
            {
                preference = new UserPreferences { user_id = userId };
                Context.UserPreferences.Add(preference);
            }
            await SetGenres(preference, genreIds);
            await Context.SaveChangesAsync();
            return await GetMyGenres(userId);
        }

        public override async Task<UserPreferences> Insert(UserPreferenceInsertRequest request)
        {
            if (!await Context.Users.AnyAsync(u => u.user_id == request.user_id))
            {
                throw new UserException("User not found");
            }
            if (await Context.UserPreferences.AnyAsync(p => p.user_id == request.user_id))
            {
                throw new UserException("This user already has preferences; change them instead");
            }
            var preference = new UserPreferences { user_id = request.user_id };
            await SetGenres(preference, request.genre_ids);
            Context.UserPreferences.Add(preference);
            await Context.SaveChangesAsync();
            return preference;
        }

        public override async Task<UserPreferences> Update(int id, UserPreferenceUpdateRequest request)
        {
            var preference = await Context.UserPreferences.Include(p => p.preferred_genres)
                .FirstOrDefaultAsync(p => p.preference_id == id)
                ?? throw new NotFoundException("Preferences not found");
            await SetGenres(preference, request.genre_ids);
            await Context.SaveChangesAsync();
            return preference;
        }

        public override async Task<UserPreferences> Delete(int id)
        {
            var preference = await Context.UserPreferences.Include(p => p.preferred_genres)
                .FirstOrDefaultAsync(p => p.preference_id == id)
                ?? throw new NotFoundException("Preferences not found");
            preference.preferred_genres.Clear();
            Context.UserPreferences.Remove(preference);
            await Context.SaveChangesAsync();
            return preference;
        }

        private async Task SetGenres(UserPreferences preference, List<int>? genreIds)
        {
            var ids = (genreIds ?? new()).Distinct().ToList();
            if (ids.Count > MaxGenres)
            {
                throw new UserException($"Pick at most {MaxGenres} genres");
            }
            var genres = await Context.Genres.Where(g => ids.Contains(g.genre_id)).ToListAsync();
            if (genres.Count != ids.Count)
            {
                throw new UserException("Genre not found");
            }
            preference.preferred_genres.Clear();
            preference.preferred_genres.AddRange(genres);
        }
    }
}
