using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IMediaStatusService : ICRUDService<MediaStatuses, NameSearchObject, MediaStatusInsertRequest, MediaStatusUpdateRequest>, IReferenceDataService
    {
    }
}
