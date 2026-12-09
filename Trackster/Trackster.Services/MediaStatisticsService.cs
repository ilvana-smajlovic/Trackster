using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class MediaStatisticsService : BaseCRUDService<MediaStatistics, MediaStatisticsSearchObject, MediaStatisticsInsertRequest, MediaStatisticsUpdateRequest>, IMediaStatisticsService
    {
        public MediaStatisticsService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public override IQueryable<MediaStatistics> AddFilter(MediaStatisticsSearchObject search, IQueryable<MediaStatistics> query)
        {
            query = query.Include(x => x.media).Include(x => x.user);
            if (search?.statistic_id != null) query = query.Where(x => x.statistic_id == search.statistic_id);
            if (search?.user_id != null) query = query.Where(x => x.user_id == search.user_id);
            if (search?.media_id != null) query = query.Where(x => x.media_id == search.media_id);
            return query.OrderByDescending(x => x.last_watched_at);
        }
    }
}
