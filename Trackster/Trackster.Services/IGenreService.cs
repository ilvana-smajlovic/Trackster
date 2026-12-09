using Trackster.Model.Requests;
using Trackster.Model;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IGenreService : ICRUDService<Genres, NameSearchObject, GenreInsertRequest, GenreUpdateRequest>, IReferenceDataService
    {

    }
}
