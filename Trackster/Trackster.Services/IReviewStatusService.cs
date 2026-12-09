using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IReviewStatusService : ICRUDService<ReviewStatuses, NameSearchObject, ReviewStatusInsertRequest, ReviewStatusUpdateRequest>, IReferenceDataService
    {
    }
}
