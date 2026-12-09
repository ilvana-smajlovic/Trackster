using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class GenreService : ReferenceDataService<Genres, GenreInsertRequest, GenreUpdateRequest>, IGenreService
    {
        public GenreService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Genre";
        protected override Expression<Func<Genres, int>> IdOf => g => g.genre_id;
        protected override Expression<Func<Genres, string>> NameOf => g => g.genre_name;

        protected override IQueryable<int> UsageIds() => Context.GenreMedia.Select(g => g.genre_id);

        public override async Task<Genres> Delete(int id)
        {
            foreach (var preference in await Context.UserPreferences.Include(p => p.preferred_genres)
                .Where(p => p.preferred_genres.Any(g => g.genre_id == id)).ToListAsync())
            {
                preference.preferred_genres.RemoveAll(g => g.genre_id == id);
            }
            return await base.Delete(id);
        }
    }
}
