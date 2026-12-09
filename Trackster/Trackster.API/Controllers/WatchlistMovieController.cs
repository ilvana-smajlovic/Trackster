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
    public class WatchlistMovieController : UserDataController<WatchlistMovie, WatchlistMovieDto, WatchlistMovieSearchObject, WatchlistMovieInsertRequest, WatchlistMovieUpdateRequest>
    {
        protected new IWatchlistMovieService _service;

        public WatchlistMovieController(IWatchlistMovieService service) : base(service)
        {
            _service = service;
        }

        [HttpPut("{id}")]
        public async Task<WatchlistMovieDto> ChangeState(int id, WatchStateChangeRequest request)
        {
            return (await _service.ChangeState(id, CurrentUsername, request.watch_state)).Adapt<WatchlistMovieDto>();
        }

        [HttpDelete("{id}")]
        public async Task<WatchlistMovieDto> Remove(int id)
        {
            return (await _service.Remove(id, CurrentUsername)).Adapt<WatchlistMovieDto>();
        }

        private string? CurrentUsername => User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }
}
