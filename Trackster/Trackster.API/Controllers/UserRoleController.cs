using Microsoft.AspNetCore.Authorization;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    // Internal data no app shows regular users, so only admins can use it
    [Authorize(Roles = Roles.Admin)]
    public class UserRoleController : ReferenceDataController<UserRoles, UserRoleDto, UserRoleInsertRequest, UserRoleUpdateRequest>
    {
        public UserRoleController(IUserRoleService service) : base(service)
        {
        }
    }
}
