using Microsoft.AspNetCore.Mvc;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    public class UserFavoritesController : UserDataController<UserFavorites, UserFavoriteDto, UserFavoriteSearchObject, UserFavoritesInsertRequest, UserFavoritesUpdateRequest>
    {
        protected new IUserFavoritesService _service;

        public UserFavoritesController(IUserFavoritesService service) : base(service)
        {
            _service = service;
        }

        [HttpDelete("{mediaId}")]
        public async Task<IActionResult> RemoveByMedia(int mediaId)
        {
            await _service.RemoveMine(mediaId);
            return NoContent();
        }

        [HttpGet]
        public Task<Dictionary<int, List<string>>> AlsoFavorited()
        {
            return _service.GetAlsoFavorited(User.RequireUserId());
        }
    }
}
