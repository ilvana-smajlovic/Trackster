using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class TVShowController : BaseCRUDController<TVShows, TVShowDto, TVShowSearchObject, TVShowInsertRequest, TVShowUpdateRequest>
    {
        public TVShowController(ITVShowService service) : base(service)
        {
        }
    }
}
