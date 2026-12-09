using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class GenreController : ReferenceDataController<Genres, GenreDto, GenreInsertRequest, GenreUpdateRequest>
    {
        public GenreController(IGenreService service) : base(service)
        {
        }
    }
}
