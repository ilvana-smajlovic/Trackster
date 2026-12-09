using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class CrewRoleController : ReferenceDataController<CrewRoles, CrewRoleDto, CrewRoleInsertRequest, CrewRoleUpdateRequest>
    {
        public CrewRoleController(ICrewRoleService service) : base(service)
        {
        }
    }
}
