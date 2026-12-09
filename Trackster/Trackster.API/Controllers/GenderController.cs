using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class GenderController : ReferenceDataController<Genders, GenderDto, GenderInsertRequest, GenderUpdateRequest>
    {
        public GenderController(IGenderService service) : base(service)
        {
        }
    }
}
