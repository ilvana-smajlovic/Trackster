using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class MovieService : BaseCRUDService<Movies, MovieSearchObject, MovieInsertRequest, MovieUpdateRequest>, IMovieService
    {
        public MovieService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public override IQueryable<Movies> AddFilter(MovieSearchObject search, IQueryable<Movies> query)
        {
            query = query.Include(x => x.media);
            if (!string.IsNullOrWhiteSpace(search?.name))
            {
                query = query.Where(x => x.media.title.Contains(search.name));
            }
            if (search?.media_id != null)
            {
                query = query.Where(x => x.media_id == search.media_id);
            }
            return query.OrderBy(x => x.movie_id);
        }

        public override async Task<Movies> Insert(MovieInsertRequest request)
        {
            await MediaKinds.EnsureUnclassified(Context, request.media_id);
            return await base.Insert(request);
        }

        public override async Task<Movies> GetById(int id)
        {
            return await Context.Movies.FirstOrDefaultAsync(m => m.movie_id == id)
                ?? throw new NotFoundException("Movie not found");
        }

        public override async Task<Movies> Delete(int id)
        {
            var movie = await Context.Movies.FindAsync(id) ?? throw new NotFoundException("Movie not found");
            Context.Movies.Remove(movie);
            await Context.SaveChangesAsync();
            return movie;
        }
    }
}
