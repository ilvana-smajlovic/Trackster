using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class GenreMediaService : BaseCRUDService<GenreMedia, GenreMediaSearchObject, GenreMediaInsertRequest, GenreMediaUpdateRequest>, IGenreMediaService
    {
        public GenreMediaService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public override IQueryable<GenreMedia> AddFilter(GenreMediaSearchObject search, IQueryable<GenreMedia> query)
        {
            query = query.Include(x => x.genre);
            if (search?.media_id != null) query = query.Where(x => x.media_id == search.media_id);
            if (search?.genre_id != null) query = query.Where(x => x.genre_id == search.genre_id);
            if (!string.IsNullOrWhiteSpace(search?.title)) query = query.Where(x => x.media.title.Contains(search.title));
            if (!string.IsNullOrWhiteSpace(search?.genre_name)) query = query.Where(x => x.genre.genre_name.Contains(search.genre_name));
            return query.OrderBy(x => x.genremedia_id);
        }

        public override async Task<GenreMedia> Insert(GenreMediaInsertRequest request)
        {
            if (!await Context.Media.AnyAsync(m => m.media_id == request.media_id))
            {
                throw new UserException("Title not found");
            }
            if (!await Context.Genres.AnyAsync(g => g.genre_id == request.genre_id))
            {
                throw new UserException("Genre not found");
            }
            if (await Context.GenreMedia.AnyAsync(g => g.media_id == request.media_id && g.genre_id == request.genre_id))
            {
                throw new UserException("The title already has this genre");
            }
            return await base.Insert(request);
        }

        public override async Task<GenreMedia> GetById(int id)
        {
            return await Context.GenreMedia.FirstOrDefaultAsync(m => m.genremedia_id == id)
                ?? throw new NotFoundException("Genre link not found");
        }

        public override async Task<GenreMedia> Delete(int id)
        {
            var genreMedia = await Context.GenreMedia.FindAsync(id) ?? throw new NotFoundException("Genre link not found");
            Context.GenreMedia.Remove(genreMedia);
            await Context.SaveChangesAsync();
            return genreMedia;
        }
    }
}
