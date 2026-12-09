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
    public class UserController : BaseCRUDController<Users, UserDto, UserSearchObject, UserInsertRequest, UserUpdateRequest>
    {
        // A little over the service's limit, so it can answer with its own message
        private const long MaxPictureRequestBytes = 6 * 1024 * 1024;

        protected new IUserService _service;
        private readonly IWebHostEnvironment _environment;

        public UserController(IUserService service, IWebHostEnvironment environment) : base(service)
        {
            _service = service;
            _environment = environment;
        }

        [HttpPost]
        [AllowAnonymous]
        public async Task<SessionLoginDto> Login(LoginRequest request)
        {
            var session = await _service.SessionLogin(request.username, request.password);
            HttpContext.MarkOwnAccount(session.user.user_id);
            return session.Adapt<SessionLoginDto>();
        }

        [HttpGet]
        public async Task<UserDto> Me()
        {
            var user = await _service.GetMe(User.RequireUserId());
            HttpContext.MarkOwnAccount(user.user_id);
            return user.Adapt<UserDto>();
        }

        // Signs out: this JWT's session ends, so the JWT stops working
        [HttpPost]
        public async Task<IActionResult> Logout()
        {
            await _service.EndSession(User.RequireUserId(), User.RequireSessionId());
            return Ok();
        }

        [HttpGet]
        [Authorize(Roles = Roles.Admin)]
        public override Task<PagedResult<UserDto>> GetList([FromQuery] UserSearchObject searchObject)
        {
            return base.GetList(searchObject);
        }

        [HttpPost]
        [AllowAnonymous]
        public async Task<UserDto> Register(RegisterRequest request)
        {
            var user = await _service.Register(request);
            HttpContext.MarkOwnAccount(user.user_id);
            return user.Adapt<UserDto>();
        }

        [HttpPost]
        [AllowAnonymous]
        public async Task<SessionLoginDto> GoogleLogin(GoogleLoginRequest request)
        {
            var session = await _service.GoogleLogin(request);
            HttpContext.MarkOwnAccount(session.user.user_id);
            return session.Adapt<SessionLoginDto>();
        }

        [HttpPost("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<IActionResult> SendResetCode(int id)
        {
            await _service.SendResetCode(id);
            return Ok();
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<UserDto> Ban(int id)
        {
            return (await _service.SetBanned(id, true, CurrentUsername)).Adapt<UserDto>();
        }

        [HttpPut("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public async Task<UserDto> Unban(int id)
        {
            return (await _service.SetBanned(id, false, CurrentUsername)).Adapt<UserDto>();
        }

        [HttpPut]
        public async Task<UserDto> UpdateMyProfile(UserProfileUpdateRequest request)
        {
            return (await _service.UpdateMyProfile(CurrentUsername, request)).Adapt<UserDto>();
        }

        [HttpPost]
        public async Task<UserDto> ChangeMyPassword(ChangePasswordRequest request)
        {
            return (await _service.ChangeMyPassword(CurrentUsername, request)).Adapt<UserDto>();
        }

        [HttpPost]
        [AllowAnonymous]
        public Task ForgotPassword(ForgotPasswordRequest request)
        {
            return _service.ForgotPassword(request);
        }

        [HttpPost]
        [AllowAnonymous]
        public async Task<IActionResult> ResetPassword(ResetPasswordRequest request)
        {
            await _service.ResetPassword(request);
            return Ok();
        }

        // First step of changing the password in Settings: only checks the current one
        [HttpPost]
        public async Task<IActionResult> VerifyMyPassword(VerifyPasswordRequest request)
        {
            await _service.VerifyMyPassword(CurrentUsername, request);
            return Ok();
        }

        [HttpPost]
        [RequestSizeLimit(MaxPictureRequestBytes)]
        public async Task<UserDto> UpdateMyPicture(IFormFile file)
        {
            using var content = new MemoryStream();
            await file.CopyToAsync(content);
            var picturesDirectory = Path.Combine(_environment.ContentRootPath, UserService.ProfilePicturesFolder);
            return (await _service.UpdateMyPicture(CurrentUsername, content.ToArray(), file.ContentType, picturesDirectory)).Adapt<UserDto>();
        }

        private string? CurrentUsername => User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }
}
