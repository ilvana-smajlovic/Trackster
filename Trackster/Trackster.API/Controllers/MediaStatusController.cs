using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class MediaStatusController : ReferenceDataController<MediaStatuses, MediaStatusDto, MediaStatusInsertRequest, MediaStatusUpdateRequest>
    {
        public MediaStatusController(IMediaStatusService service) : base(service)
        {
        }
    }
}
