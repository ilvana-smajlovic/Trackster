using Trackster.Model;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public abstract class ReferenceDataController<TModel, TDto, TInsert, TUpdate>
        : BaseCRUDController<TModel, TDto, NameSearchObject, TInsert, TUpdate>
        where TModel : class
    {
        private readonly IReferenceDataService _reference;

        protected ReferenceDataController(ICRUDService<TModel, NameSearchObject, TInsert, TUpdate> service)
            : base(service)
        {
            _reference = (IReferenceDataService)service;
        }

        [HttpGet]
        [Authorize(Roles = Roles.Admin)]
        public Task<Dictionary<int, int>> Usage()
        {
            return _reference.GetUsage();
        }
    }
}
