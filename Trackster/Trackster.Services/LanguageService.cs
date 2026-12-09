using System.Linq.Expressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class LanguageService : ReferenceDataService<Languages, LanguageInsertRequest, LanguageUpdateRequest>, ILanguageService
    {
        public LanguageService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Language";
        protected override Expression<Func<Languages, int>> IdOf => l => l.language_id;
        protected override Expression<Func<Languages, string>> NameOf => l => l.language_name;

        // Deleted titles too: they keep their language so they can be restored
        protected override IQueryable<int> UsageIds() =>
            Context.Media.IgnoreQueryFilters().Select(m => m.language_id);
    }
}
