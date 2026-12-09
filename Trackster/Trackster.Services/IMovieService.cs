using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IMovieService : ICRUDService<Movies, MovieSearchObject, MovieInsertRequest, MovieUpdateRequest>
    {
    }
}
