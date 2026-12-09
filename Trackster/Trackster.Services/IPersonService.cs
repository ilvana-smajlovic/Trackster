using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IPersonService : ICRUDService<People, PersonSearchObject, PersonInsertRequest, PersonUpdateRequest>
    {
        // Brings back a soft-deleted person
        Task<People> Restore(int id);
        // Removes a soft-deleted person for good, with their roles
        Task<People> Purge(int id);
    }
}
