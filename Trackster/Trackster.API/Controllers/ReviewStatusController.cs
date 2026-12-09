using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class ReviewStatusController : ReferenceDataController<ReviewStatuses, ReviewStatusDto, ReviewStatusInsertRequest, ReviewStatusUpdateRequest>
    {
        public ReviewStatusController(IReviewStatusService service) : base(service)
        {
        }
    }
}
