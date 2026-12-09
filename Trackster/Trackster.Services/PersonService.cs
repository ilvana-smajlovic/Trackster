using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class PersonService : BaseCRUDService<People, PersonSearchObject, PersonInsertRequest, PersonUpdateRequest>, IPersonService
    {
        private readonly ICurrentUser _currentUser;

        public PersonService(TracksterContext context, IMapper mapper, ICurrentUser currentUser) : base(context, mapper)
        {
            _currentUser = currentUser;
        }

        public override IQueryable<People> AddFilter(PersonSearchObject search, IQueryable<People> query)
        {
            query = query.Include(p => p.gender);

            // Deleted people are only listed for admins, who can restore them
            if (search?.include_deleted == true)
            {
                _currentUser.RequireAdmin();
                query = query.IgnoreQueryFilters();
            }
            if (!string.IsNullOrWhiteSpace(search?.name))
            {
                query = query.Where(x => x.name.StartsWith(search.name));
            }
            if (!string.IsNullOrWhiteSpace(search?.last_name))
            {
                query = query.Where(x => x.last_name.StartsWith(search.last_name));
            }
            if (!string.IsNullOrWhiteSpace(search?.search))
            {
                var term = search.search.Trim();
                query = query.Where(x => (x.name + " " + x.last_name).Contains(term));
            }
            if (search?.gender_id != null)
            {
                query = query.Where(x => x.gender_id == search.gender_id);
            }
            return query.OrderBy(x => x.name).ThenBy(x => x.last_name).ThenBy(x => x.person_id);
        }

        public override async Task<People> Insert(PersonInsertRequest request)
        {
            await CheckGender(request.gender_id);
            return await base.Insert(request);
        }

        public override async Task<People> GetById(int id)
        {
            return await Context.People.Include(p => p.gender).FirstOrDefaultAsync(m => m.person_id == id)
                ?? throw new NotFoundException("Person not found");
        }

        private async Task CheckGender(int genderId)
        {
            if (!await Context.Genders.AnyAsync(g => g.gender_id == genderId))
            {
                throw new UserException("Gender not found");
            }
        }

        public override async Task<People> Delete(int id)
        {
            var person = await Context.People.FirstOrDefaultAsync(p => p.person_id == id)
                ?? throw new NotFoundException("Person not found");

            person.is_deleted = true;
            person.deleted_at = DateTime.UtcNow;
            await Context.SaveChangesAsync();
            return person;
        }

        // Deletes a person for good, after their cast and crew roles
        public async Task<People> Purge(int id)
        {
            var person = await Context.People.IgnoreQueryFilters().FirstOrDefaultAsync(p => p.person_id == id)
                ?? throw new NotFoundException("Person not found");
            if (!person.is_deleted)
            {
                throw new UserException("Only a deleted person can be removed for good. Delete them first.");
            }

            await using var transaction = await Context.Database.BeginTransactionAsync();
            await Context.MediaPersonRole.IgnoreQueryFilters().Where(r => r.person_id == id).ExecuteDeleteAsync();
            await Context.People.IgnoreQueryFilters().Where(p => p.person_id == id).ExecuteDeleteAsync();
            await transaction.CommitAsync();
            return person;
        }

        public async Task<People> Restore(int id)
        {
            var person = await Context.People.IgnoreQueryFilters().FirstOrDefaultAsync(p => p.person_id == id)
                ?? throw new NotFoundException("Person not found");

            person.is_deleted = false;
            person.deleted_at = null;
            await Context.SaveChangesAsync();
            return person;
        }
    }
}
