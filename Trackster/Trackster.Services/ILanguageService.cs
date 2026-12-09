using Trackster.Model.Requests;
using Trackster.Model;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface ILanguageService : ICRUDService<Languages, NameSearchObject, LanguageInsertRequest, LanguageUpdateRequest>, IReferenceDataService
    {
       
    }
}
