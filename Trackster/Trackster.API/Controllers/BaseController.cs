using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    // Reading endpoints for one kind of record; lists are always paged (page, page_size up to 100)
    [ApiController]
    [Route("[controller]/[action]")]
    [Authorize]
    public class BaseController<TModel, TDto, TSearch> : ControllerBase where TSearch : BaseSearchObject
    {
        protected IService<TModel, TSearch> _service;

        public BaseController(IService<TModel, TSearch> service)
        {
            _service = service;
        }

        [HttpGet]
        public virtual async Task<PagedResult<TDto>> GetList([FromQuery] TSearch searchObject)
        {
            return (await _service.GetPaged(searchObject)).Adapt<PagedResult<TDto>>();
        }

        [HttpGet("{id}")]
        public virtual async Task<TDto> GetById(int id)
        {
            return (await _service.GetById(id)).Adapt<TDto>();
        }
    }
}
