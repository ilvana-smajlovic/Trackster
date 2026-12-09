using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Trackster.Model;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    [Authorize]
    public class UserStatsController : ControllerBase
    {
        private readonly IUserStatsService _service;
        public UserStatsController(IUserStatsService service)
        {
            _service = service;
        }

        [HttpGet]
        public Task<UserStats> GetMyStats()
        {
            return _service.GetForUser(CurrentUsername);
        }

        // Admin: someone else's stats, for the Users section of the admin app
        [HttpGet("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public Task<UserStats> GetForUser(int id)
        {
            return _service.GetForUser(id);
        }

        private string? CurrentUsername => User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }
}
