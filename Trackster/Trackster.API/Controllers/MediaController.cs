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
    public class MediaController : BaseCRUDController<Media, MediaDto, MediaSearchObject, MediaInsertRequest, MediaUpdateRequest>
    {
        // A little over the service's limit, so it can answer with its own message
        private const long MaxImageRequestBytes = 11 * 1024 * 1024;

        protected new IMediaService _service;
        private readonly IWebHostEnvironment _environment;
        private readonly IWatchOptionsService _watchOptions;
        private readonly IRecommendationService _recommendations;

        public MediaController(IMediaService service, IWebHostEnvironment environment, IWatchOptionsService watchOptions,
            IRecommendationService recommendations) : base(service)
        {
            _service = service;
            _environment = environment;
            _watchOptions = watchOptions;
            _recommendations = recommendations;
        }

        [HttpGet]
        public async Task<List<RecommendationDto>> ForYou(int count = 10)
        {
            var username = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;
            return (await _recommendations.GetForUser(username, count)).Adapt<List<RecommendationDto>>();
        }

        // "More like this", at most 30: shared genres and tags, most popular with users first
        [HttpGet("{id}")]
        public async Task<List<SimilarMediaDto>> Recommendations(int id, int count = 10)
        {
            return (await _service.GetRecommendations(id, count)).Adapt<List<SimilarMediaDto>>();
        }

        [HttpGet("{id}")]
        public Task<List<string>> Tags(int id)
        {
            return _service.GetTags(id);
        }

        // Tags in use, most used first, for suggestions in the admin app
        [HttpGet]
        public Task<PagedResult<string>> AllTags([FromQuery] NameSearchObject search)
        {
            return _service.GetAllTags(search);
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public Task<List<string>> SetTags(int id, MediaTagsRequest request)
        {
            return _service.SetTags(id, request?.tags);
        }

        [HttpGet("{id}")]
        public Task<List<WatchOption>> WatchOptions(int id, string? region = null)
        {
            return _watchOptions.GetWatchOptions(id, region);
        }

        [HttpPost]
        [Authorize(Roles = Roles.Admin)]
        [RequestSizeLimit(MaxImageRequestBytes)]
        public async Task<ImageUploadResult> UploadImage(IFormFile file)
        {
            using var content = new MemoryStream();
            await file.CopyToAsync(content);
            var imagesDirectory = Path.Combine(_environment.ContentRootPath, MediaService.MediaImagesFolder);
            return new ImageUploadResult { path = await _service.SaveImage(content.ToArray(), file.ContentType, imagesDirectory) };
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<MediaDto> Activate(int id)
        {
            return (await _service.Activate(id)).Adapt<MediaDto>();
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<MediaDto> Edit(int id)
        {
            return (await _service.Edit(id)).Adapt<MediaDto>();
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<MediaDto> Hide(int id)
        {
            return (await _service.Hide(id)).Adapt<MediaDto>();
        }

        [HttpGet("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public Task<List<string>> AllowedActions(int id)
        {
            return _service.AllowedActions(id);
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<MediaDto> Restore(int id)
        {
            return (await _service.Restore(id)).Adapt<MediaDto>();
        }

        [HttpDelete("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<MediaDto> Purge(int id)
        {
            return (await _service.Purge(id)).Adapt<MediaDto>();
        }
    }
}
