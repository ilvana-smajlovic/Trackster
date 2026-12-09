using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class MovieController : BaseCRUDController<Movies, MovieDto, MovieSearchObject, MovieInsertRequest, MovieUpdateRequest>
    {
        public MovieController(IMovieService service) : base(service)
        {
        }
    }
}
