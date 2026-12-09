using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    [ApiController]
    [Route("[controller]/[action]")]
    [Authorize]
    public class NotificationController : ControllerBase
    {
        private readonly INotificationService _service;

        public NotificationController(INotificationService service)
        {
            _service = service;
        }

        [HttpGet]
        public async Task<PagedResult<NotificationDto>> GetMine([FromQuery] BaseSearchObject search)
        {
            return (await _service.GetMine(CurrentUsername, search)).Adapt<PagedResult<NotificationDto>>();
        }

        [HttpGet]
        public Task<int> GetUnreadCount()
        {
            return _service.GetUnreadCount(CurrentUsername);
        }

        [HttpPost("{id}")]
        public async Task<IActionResult> MarkRead(int id)
        {
            await _service.MarkRead(CurrentUsername, id);
            return NoContent();
        }

        // So a notification can be kept as a reminder
        [HttpPost("{id}")]
        public async Task<IActionResult> MarkUnread(int id)
        {
            await _service.MarkUnread(CurrentUsername, id);
            return NoContent();
        }

        [HttpPost]
        public async Task<IActionResult> MarkAllRead()
        {
            await _service.MarkAllRead(CurrentUsername);
            return NoContent();
        }

        [HttpGet]
        public Task<List<NotificationSettingItem>> GetSettings()
        {
            return _service.GetSettings(CurrentUsername);
        }

        [HttpPut]
        public Task<List<NotificationSettingItem>> UpdateSettings(List<NotificationSettingItem> settings)
        {
            return _service.UpdateSettings(CurrentUsername, settings);
        }

        [HttpPost]
        public async Task<IActionResult> RegisterDevice(DeviceTokenRequest request)
        {
            await _service.RegisterDevice(CurrentUsername, request.token);
            return NoContent();
        }

        [HttpPost]
        public async Task<IActionResult> UnregisterDevice(DeviceTokenRequest request)
        {
            await _service.UnregisterDevice(CurrentUsername, request.token);
            return NoContent();
        }

        [HttpPut]
        public async Task<IActionResult> SetLanguage([FromQuery] string language)
        {
            await _service.SetLanguage(CurrentUsername, language);
            return NoContent();
        }

        private string? CurrentUsername => User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }
}
