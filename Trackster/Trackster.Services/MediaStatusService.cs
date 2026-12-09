using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class MediaStatusService : ReferenceDataService<MediaStatuses, MediaStatusInsertRequest, MediaStatusUpdateRequest>, IMediaStatusService
    {
        public MediaStatusService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Status";
        protected override Expression<Func<MediaStatuses, int>> IdOf => s => s.media_status_id;
        protected override Expression<Func<MediaStatuses, string>> NameOf => s => s.status_name;

        // Deleted titles too: they keep their status so they can be restored
        protected override IQueryable<int> UsageIds() =>
            Context.Media.IgnoreQueryFilters().Select(m => m.media_status_id);
    }
}
