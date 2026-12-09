using Trackster.Model.Requests;
using Trackster.Model;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface ICrewRoleService : ICRUDService<CrewRoles, NameSearchObject, CrewRoleInsertRequest, CrewRoleUpdateRequest>, IReferenceDataService
    {
       
    }
}
