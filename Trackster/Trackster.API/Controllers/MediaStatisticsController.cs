using Microsoft.AspNetCore.Authorization;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    // Internal data no app shows regular users, so only admins can use it
    [Authorize(Roles = Roles.Admin)]
    public class MediaStatisticsController : BaseCRUDController<MediaStatistics, MediaStatisticDto, MediaStatisticsSearchObject, MediaStatisticsInsertRequest, MediaStatisticsUpdateRequest>
    {
        public MediaStatisticsController(IMediaStatisticsService service) : base(service)
        {
        }
    }
}
