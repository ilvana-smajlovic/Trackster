using Mapster;
using Microsoft.AspNetCore.Authorization;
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
    public class PersonController : BaseCRUDController<People, PersonDto, PersonSearchObject, PersonInsertRequest, PersonUpdateRequest>
    {
        protected new IPersonService _service;

        public PersonController(IPersonService service) : base(service)
        {
            _service = service;
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<PersonDto> Restore(int id)
        {
            return (await _service.Restore(id)).Adapt<PersonDto>();
        }

        [HttpDelete("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<PersonDto> Purge(int id)
        {
            return (await _service.Purge(id)).Adapt<PersonDto>();
        }
    }
}
