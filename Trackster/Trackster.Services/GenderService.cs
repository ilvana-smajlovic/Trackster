using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class GenderService : ReferenceDataService<Genders, GenderInsertRequest, GenderUpdateRequest>, IGenderService
    {
        public GenderService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Gender";
        protected override Expression<Func<Genders, int>> IdOf => g => g.gender_id;
        protected override Expression<Func<Genders, string>> NameOf => g => g.gender_name;
        protected override string UsedBy => "profile";

        // People (deleted ones too, so they can be restored) and users
        protected override IQueryable<int> UsageIds() =>
            Context.People.IgnoreQueryFilters().Select(p => p.gender_id)
                .Concat(Context.Users.Where(u => u.gender_id != null).Select(u => u.gender_id!.Value));
    }
}
