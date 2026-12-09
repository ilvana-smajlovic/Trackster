using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    [Authorize(Roles = Roles.Admin)]
    public class DashboardController : ControllerBase
    {
        private readonly IDashboardService _service;

        public DashboardController(IDashboardService service)
        {
            _service = service;
        }

        [HttpGet]
        public Task<DashboardStats> GetStats()
        {
            return _service.Get();
        }

        [HttpGet]
        public Task<PagedResult<TitleReportRow>> TitleReport([FromQuery] TitleReportSearchObject filter)
        {
            return _service.GetTitleReport(filter);
        }
    }
}
