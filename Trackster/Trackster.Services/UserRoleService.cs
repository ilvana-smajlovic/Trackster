using System.Linq.Expressions;
using MapsterMapper;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Repository;

namespace Trackster.Services
{
    public class UserRoleService : ReferenceDataService<UserRoles, UserRoleInsertRequest, UserRoleUpdateRequest>, IUserRoleService
    {
        private static readonly string[] BuiltIn = { Roles.Admin, Roles.Regular };

        public UserRoleService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        protected override string Label => "Role";
        protected override Expression<Func<UserRoles, int>> IdOf => r => r.user_role_id;
        protected override Expression<Func<UserRoles, string>> NameOf => r => r.user_role_name;
        protected override string UsedBy => "user";

        protected override IQueryable<int> UsageIds() => Context.Users.Select(u => u.user_role_id);

        public override async Task<UserRoles> Update(int id, UserRoleUpdateRequest request)
        {
            await RefuseBuiltIn(id, "renamed");
            return await base.Update(id, request);
        }

        public override async Task<UserRoles> Delete(int id)
        {
            await RefuseBuiltIn(id, "deleted");
            return await base.Delete(id);
        }

        private async Task RefuseBuiltIn(int id, string action)
        {
            var name = (await Find(id)).user_role_name;
            if (BuiltIn.Contains(name, StringComparer.OrdinalIgnoreCase))
            {
                throw new UserException($"The {name} role can't be {action}: the app's permissions depend on it");
            }
        }
    }
}
