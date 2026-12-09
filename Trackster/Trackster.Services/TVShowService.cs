using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class TVShowService : BaseCRUDService<TVShows, TVShowSearchObject, TVShowInsertRequest, TVShowUpdateRequest>, ITVShowService
    {
        public TVShowService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public override IQueryable<TVShows> AddFilter(TVShowSearchObject search, IQueryable<TVShows> query)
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
            return query.OrderBy(x => x.tvshow_id);
        }

        public override async Task<TVShows> Insert(TVShowInsertRequest request)
        {
            await MediaKinds.EnsureUnclassified(Context, request.media_id);
            return await base.Insert(request);
        }

        public override async Task<TVShows> GetById(int id)
        {
            return await Context.TVShows.FirstOrDefaultAsync(s => s.tvshow_id == id)
                ?? throw new NotFoundException("TV show not found");
        }

        public override async Task<TVShows> Delete(int id)
        {
            var tvshow = await Context.TVShows.FindAsync(id) ?? throw new NotFoundException("TV show not found");
            Context.TVShows.Remove(tvshow);
            await Context.SaveChangesAsync();
            return tvshow;
        }
    }
}
