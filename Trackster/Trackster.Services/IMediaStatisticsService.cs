using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IMediaStatisticsService : ICRUDService<MediaStatistics, MediaStatisticsSearchObject, MediaStatisticsInsertRequest, MediaStatisticsUpdateRequest>
    {
    }
}
