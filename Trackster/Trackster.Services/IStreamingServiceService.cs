using Trackster.Model.Requests;
using Trackster.Model;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IStreamingServiceService : ICRUDService<StreamingServices, NameSearchObject, StreamingServiceInsertRequest, StreamingServiceUpdateRequest>, IReferenceDataService
    {

    }
}
