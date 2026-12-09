using Microsoft.AspNetCore.Mvc;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    public class NewsController : BaseController<News, NewsDto, NewsSearchObject>
    {
        public NewsController(INewsService service) : base(service)
        {
        }
    }
}
