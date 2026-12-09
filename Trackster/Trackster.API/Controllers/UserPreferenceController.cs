using Microsoft.AspNetCore.Authorization;
using Mapster;
using Microsoft.AspNetCore.Mvc;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class UserPreferenceController : BaseCRUDController<UserPreferences, UserPreferenceDto, UserPreferenceSearchObject, UserPreferenceInsertRequest, UserPreferenceUpdateRequest>
    {
        private readonly IUserPreferenceService _preferences;

        public UserPreferenceController(IUserPreferenceService service) : base(service)
        {
            _preferences = service;
        }

        [HttpGet]
        [Authorize(Roles = Roles.Admin)]
        public override Task<PagedResult<UserPreferenceDto>> GetList([FromQuery] UserPreferenceSearchObject searchObject)
        {
            return base.GetList(searchObject);
        }

        [HttpGet("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public override Task<UserPreferenceDto> GetById(int id)
        {
            return base.GetById(id);
        }

        // At most 10, so not paged
        [HttpGet]
        public async Task<List<GenreDto>> Mine()
        {
            return (await _preferences.GetMyGenres(User.RequireUserId())).Adapt<List<GenreDto>>();
        }

        [HttpPut]
        public async Task<List<GenreDto>> SetMine(UserPreferenceUpdateRequest request)
        {
            return (await _preferences.SetMyGenres(User.RequireUserId(), request.genre_ids)).Adapt<List<GenreDto>>();
        }
    }
}
