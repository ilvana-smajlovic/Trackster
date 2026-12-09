using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IGenreMediaService : ICRUDService<GenreMedia, GenreMediaSearchObject, GenreMediaInsertRequest, GenreMediaUpdateRequest>
    {
    }
}
