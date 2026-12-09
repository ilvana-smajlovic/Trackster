using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface IUserService : ICRUDService<Users, UserSearchObject, UserInsertRequest, UserUpdateRequest>
    {
        Task<Users> GetMe(int userId);
        Task<Users> UpdateMyProfile(string? username, UserProfileUpdateRequest request);
        Task<Users> ChangeMyPassword(string? username, ChangePasswordRequest request);
        Task<Users> UpdateMyPicture(string? username, byte[] content, string? contentType, string picturesDirectory);
        Task ForgotPassword(ForgotPasswordRequest request);
        Task VerifyMyPassword(string? username, VerifyPasswordRequest request);
        Task SendResetCode(int userId);
        Task ResetPassword(ResetPasswordRequest request);
        Task<Users> SetBanned(int userId, bool banned, string? adminUsername);
        Task<Users> Register(RegisterRequest request);
        Task<SessionLogin> GoogleLogin(GoogleLoginRequest request);
        Task<SessionLogin> SessionLogin(string username, string password);
        Task EndSession(int userId, int sessionId);
    }
}
