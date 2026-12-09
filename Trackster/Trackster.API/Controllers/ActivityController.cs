using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    [Authorize]
    public class ActivityController : ControllerBase
    {
        private readonly IActivityService _service;

        public ActivityController(IActivityService service)
        {
            _service = service;
        }

        // Watchlist entries, reviews and favorites, newest first
        [HttpGet]
        public Task<PagedResult<ActivityItem>> GetMine([FromQuery] ActivitySearchObject filter)
        {
            return _service.GetMine(User.RequireUserId(), filter);
        }

        [HttpGet("{kind}/{id}")]
        public Task<ActivityItem> GetMineById(string kind, int id)
        {
            return _service.GetMineById(User.RequireUserId(), kind, id);
        }
    }
}
