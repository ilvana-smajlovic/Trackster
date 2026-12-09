using Mapster;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    public class WatchlistTVShowController : UserDataController<WatchlistTVShow, WatchlistTVShowDto, WatchlistTVShowSearchObject, WatchlistTVShowInsertRequest, WatchlistTVShowUpdateRequest>
    {
        protected new IWatchlistTVShowService _service;

        public WatchlistTVShowController(IWatchlistTVShowService service) : base(service)
        {
            _service = service;
        }

        [HttpPut("{id}")]
        public async Task<WatchlistTVShowDto> ChangeState(int id, WatchStateChangeRequest request)
        {
            return (await _service.ChangeState(id, CurrentUsername, request.watch_state)).Adapt<WatchlistTVShowDto>();
        }

        [HttpDelete("{id}")]
        public async Task<WatchlistTVShowDto> Remove(int id)
        {
            return (await _service.Remove(id, CurrentUsername)).Adapt<WatchlistTVShowDto>();
        }

        private string? CurrentUsername => User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }
}
