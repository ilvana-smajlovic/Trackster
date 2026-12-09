using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IMediaPersonRoleService : ICRUDService<MediaPersonCrewRole, MediaPersonRoleSearchObject, MediaPersonRoleInsertRequest, MediaPersonRoleUpdateRequest>
    {
    }
}
