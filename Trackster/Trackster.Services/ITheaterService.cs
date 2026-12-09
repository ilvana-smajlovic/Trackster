using Trackster.Model;

namespace Trackster.Services
{
    public interface ITheaterService
    {
        Task<List<Theater>> Search(double latitude, double longitude, string? query, string? language);
    }
}
