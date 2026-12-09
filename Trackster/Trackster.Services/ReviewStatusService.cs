using System.Linq.Expressions;
using MapsterMapper;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class ReviewStatusService : ReferenceDataService<ReviewStatuses, ReviewStatusInsertRequest, ReviewStatusUpdateRequest>, IReviewStatusService
    {
        public ReviewStatusService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Review status";
        protected override Expression<Func<ReviewStatuses, int>> IdOf => s => s.review_status_id;
        protected override Expression<Func<ReviewStatuses, string>> NameOf => s => s.status_name;
        protected override string UsedBy => "review";

        protected override IQueryable<int> UsageIds() => Context.Reviews.Select(r => r.review_status_id);

        public override async Task<ReviewStatuses> Update(int id, ReviewStatusUpdateRequest request)
        {
            RefuseBuiltIn(id, "renamed");
            return await base.Update(id, request);
        }

        public override async Task<ReviewStatuses> Delete(int id)
        {
            RefuseBuiltIn(id, "deleted");
            return await base.Delete(id);
        }

        private static void RefuseBuiltIn(int id, string action)
        {
            if (ReviewStatuses.Names.TryGetValue(id, out var name))
            {
                throw new UserException($"The {name} status can't be {action}: review moderation depends on it");
            }
        }
    }
}
