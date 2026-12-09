using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class StreamingServiceService : ReferenceDataService<StreamingServices, StreamingServiceInsertRequest, StreamingServiceUpdateRequest>, IStreamingServiceService
    {
        public StreamingServiceService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Streaming service";
        protected override Expression<Func<StreamingServices, int>> IdOf => s => s.streaming_service_id;
        protected override Expression<Func<StreamingServices, string>> NameOf => s => s.service_name;

        // Deleted titles too: they keep their service so they can be restored
        protected override IQueryable<int> UsageIds() =>
            Context.Media.IgnoreQueryFilters().Select(m => m.streaming_service_id);

        // The apps open this link, so it has to be a web address
        protected override void Validate(StreamingServices entity)
        {
            var url = entity.url?.Trim() ?? "";
            if (url.Length == 0)
            {
                throw new UserException("Website is required");
            }
            if (url.Length > 200
                || !Uri.TryCreate(url, UriKind.Absolute, out var uri)
                || (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps))
            {
                throw new UserException("Website must be a link starting with http:// or https://");
            }
            entity.url = url;
        }
    }
}
