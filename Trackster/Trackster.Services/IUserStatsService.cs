using Trackster.Model;

namespace Trackster.Services
{
    public interface IUserStatsService
    {
        Task<UserStats> GetForUser(string? username);
        Task<UserStats> GetForUser(int userId);
    }
}
