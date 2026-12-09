using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    public class BaseCRUDController<TModel, TDto, TSearch, TInsert, TUpdate> : BaseController<TModel, TDto, TSearch> where TSearch : BaseSearchObject where TModel : class
    {
        protected new ICRUDService<TModel, TSearch, TInsert, TUpdate> _service;

        public BaseCRUDController(ICRUDService<TModel, TSearch, TInsert, TUpdate> service) : base(service)
        {
            _service = service;
        }

        [HttpPost]
        [Authorize(Roles = Roles.Admin)]
        public virtual async Task<TDto> Insert(TInsert request)
        {
            return (await _service.Insert(request)).Adapt<TDto>();
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public virtual async Task<TDto> Update(int id, TUpdate request)
        {
            return (await _service.Update(id, request)).Adapt<TDto>();
        }

        [HttpDelete]
        [Authorize(Roles = Roles.Admin)]
        public virtual async Task<TDto> Delete(int id)
        {
            return (await _service.Delete(id)).Adapt<TDto>();
        }
    }
}
