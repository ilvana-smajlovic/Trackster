using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class UserFollowController : BaseCRUDController<UserFollow, UserFollowDto, UserFollowSearchObject, UserFollowInsertRequest, UserFollowUpdateRequest>
    {
        protected new IUserFollowService _service;

        public UserFollowController(IUserFollowService service) : base(service)
        {
            _service = service;
        }

        [HttpGet]
        [Authorize(Roles = Roles.Admin)]
        public override Task<PagedResult<UserFollowDto>> GetList([FromQuery] UserFollowSearchObject searchObject)
        {
            return base.GetList(searchObject);
        }

        [HttpGet("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public override Task<UserFollowDto> GetById(int id)
        {
            return base.GetById(id);
        }

        [HttpGet]
        public Task<UserFollowLists> GetMyFollows([FromQuery] BaseSearchObject search)
        {
            return _service.GetForUser(CurrentUsername, search);
        }

        [HttpPost("{id}")]
        public Task<FollowResult> Follow(int id)
        {
            return _service.Follow(CurrentUsername, id);
        }

        [HttpDelete("{id}")]
        public Task Unfollow(int id)
        {
            return _service.Unfollow(CurrentUsername, id);
        }

        private string? CurrentUsername => User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }
}
