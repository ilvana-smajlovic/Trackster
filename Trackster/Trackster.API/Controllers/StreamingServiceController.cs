using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class StreamingServiceController : ReferenceDataController<StreamingServices, StreamingServiceDto, StreamingServiceInsertRequest, StreamingServiceUpdateRequest>
    {
        public StreamingServiceController(IStreamingServiceService service) : base(service)
        {
        }
    }
}
