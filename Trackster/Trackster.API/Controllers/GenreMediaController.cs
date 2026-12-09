using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class GenreMediaController : BaseCRUDController<GenreMedia, GenreMediaDto, GenreMediaSearchObject, GenreMediaInsertRequest, GenreMediaUpdateRequest>
    {
        public GenreMediaController(IGenreMediaService service) : base(service)
        {
        }
    }
}
