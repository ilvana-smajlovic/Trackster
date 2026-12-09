using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    public class LanguageController : ReferenceDataController<Languages, LanguageDto, LanguageInsertRequest, LanguageUpdateRequest>
    {
        public LanguageController(ILanguageService service) : base(service)
        {
        }
    }
}
