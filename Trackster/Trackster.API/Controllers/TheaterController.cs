using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Trackster.Model;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    [Authorize]
    public class TheaterController : ControllerBase
    {
        protected ITheaterService _service;
        public TheaterController(ITheaterService service)
        {
            _service = service;
        }

        [HttpGet]
        public Task<List<Theater>> Search(
            [FromQuery, BindRequired] double latitude,
            [FromQuery, BindRequired] double longitude,
            [FromQuery] string? query,
            [FromQuery] string? language)
        {
            return _service.Search(latitude, longitude, query, language);
        }
    }
}
