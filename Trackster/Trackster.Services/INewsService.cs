using Trackster.Model;
using Trackster.Model.SearchObjects;

namespace Trackster.Services
{
    public interface INewsService : IService<News, NewsSearchObject>
    {
        // Reads every feed in News:Feeds and saves the articles that aren't stored yet
        Task<int> RefreshFeeds(CancellationToken cancellationToken = default);
    }
}
