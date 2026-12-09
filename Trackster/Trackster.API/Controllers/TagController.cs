using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class TagController : ReferenceDataController<Tags, TagDto, TagInsertRequest, TagUpdateRequest>
    {
        public TagController(ITagService service) : base(service)
        {
        }
    }
}
