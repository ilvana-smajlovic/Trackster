using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IGenderService : ICRUDService<Genders, NameSearchObject, GenderInsertRequest, GenderUpdateRequest>, IReferenceDataService
    {
    }
}
