using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class MediaPersonRoleService : BaseCRUDService<MediaPersonCrewRole, MediaPersonRoleSearchObject, MediaPersonRoleInsertRequest, MediaPersonRoleUpdateRequest>, IMediaPersonRoleService
    {
        public MediaPersonRoleService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public override IQueryable<MediaPersonCrewRole> AddFilter(MediaPersonRoleSearchObject search, IQueryable<MediaPersonCrewRole> query)
        {
            query = query.Include(x => x.person).Include(x => x.media).Include(x => x.crew_role);
            if (search?.media_id != null) query = query.Where(x => x.media_id == search.media_id);
            if (search?.person_id != null) query = query.Where(x => x.person_id == search.person_id);
            if (search?.role_id != null) query = query.Where(x => x.crew_role_id == search.role_id);
            return query.OrderBy(x => x.mediapersonrole_id);
        }

        public override async Task<MediaPersonCrewRole> Insert(MediaPersonRoleInsertRequest request)
        {
            await CheckLink(request.media_id, request.person_id, request.crew_role_id, request.character_name, null);
            return await base.Insert(request);
        }

        public override Task BeforeUpdate(MediaPersonRoleUpdateRequest request, MediaPersonCrewRole entity)
        {
            return CheckLink(request.media_id, request.person_id, request.crew_role_id, request.character_name, entity.mediapersonrole_id);
        }

        // The title, person and role must exist, a person has each role on a title once
        private async Task CheckLink(int mediaId, int personId, int crewRoleId, string? characterName, int? ownId)
        {
            if (!await Context.Media.AnyAsync(m => m.media_id == mediaId))
            {
                throw new UserException("Title not found");
            }
            if (!await Context.People.AnyAsync(p => p.person_id == personId))
            {
                throw new UserException("Person not found");
            }
            var role = await Context.CrewRoles.FindAsync(crewRoleId)
                ?? throw new UserException("Role not found");
            if (!string.IsNullOrWhiteSpace(characterName)
                && !string.Equals(role.crew_role_name, CrewRoleService.ActorRole, StringComparison.OrdinalIgnoreCase))
            {
                throw new UserException("Only actors can have a character name");
            }
            if (await Context.MediaPersonRole.AnyAsync(r => r.media_id == mediaId && r.person_id == personId
                && r.crew_role_id == crewRoleId && r.mediapersonrole_id != ownId))
            {
                throw new UserException("This person already has that role on the title");
            }
        }

        public override async Task<MediaPersonCrewRole> GetById(int id)
        {
            return await Context.MediaPersonRole.FirstOrDefaultAsync(m => m.mediapersonrole_id == id)
                ?? throw new NotFoundException("Role not found");
        }

        public override async Task<MediaPersonCrewRole> Delete(int id)
        {
            var role = await Context.MediaPersonRole.FindAsync(id) ?? throw new NotFoundException("Role not found");
            Context.MediaPersonRole.Remove(role);
            await Context.SaveChangesAsync();
            return role;
        }
    }
}
