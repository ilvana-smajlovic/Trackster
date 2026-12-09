using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class MediaPersonRoleController : BaseCRUDController<MediaPersonCrewRole, MediaPersonCrewRoleDto, MediaPersonRoleSearchObject, MediaPersonRoleInsertRequest, MediaPersonRoleUpdateRequest>
    {
        public MediaPersonRoleController(IMediaPersonRoleService service) : base(service)
        {
        }
    }
}
