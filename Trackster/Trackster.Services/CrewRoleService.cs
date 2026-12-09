using System.Linq.Expressions;
using MapsterMapper;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class CrewRoleService : ReferenceDataService<CrewRoles, CrewRoleInsertRequest, CrewRoleUpdateRequest>, ICrewRoleService
    {
        public const string ActorRole = "Actor";

        public CrewRoleService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Crew role";
        protected override Expression<Func<CrewRoles, int>> IdOf => r => r.crew_role_id;
        protected override Expression<Func<CrewRoles, string>> NameOf => r => r.crew_role_name;
        protected override string UsedBy => "cast or crew entry";

        protected override IQueryable<int> UsageIds() =>
            Context.MediaPersonRole.Where(r => r.crew_role_id != null).Select(r => r.crew_role_id!.Value);

        // Character names depend on "Actor", so it can't be renamed away
        public override async Task<CrewRoles> Update(int id, CrewRoleUpdateRequest request)
        {
            var current = await Find(id);
            if (string.Equals(current.crew_role_name, ActorRole, StringComparison.OrdinalIgnoreCase)
                && !string.Equals(request.crew_role_name?.Trim(), ActorRole, StringComparison.OrdinalIgnoreCase))
            {
                throw new UserException("The Actor role can't be renamed: actors' character names depend on it");
            }
            return await base.Update(id, request);
        }

        public override async Task<CrewRoles> Delete(int id)
        {
            if (string.Equals((await Find(id)).crew_role_name, ActorRole, StringComparison.OrdinalIgnoreCase))
            {
                throw new UserException("The Actor role can't be deleted: actors' character names depend on it");
            }
            return await base.Delete(id);
        }
    }
}
