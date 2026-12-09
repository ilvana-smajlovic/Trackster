using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IUserRoleService : ICRUDService<UserRoles, NameSearchObject, UserRoleInsertRequest, UserRoleUpdateRequest>, IReferenceDataService
    {
    }
}
