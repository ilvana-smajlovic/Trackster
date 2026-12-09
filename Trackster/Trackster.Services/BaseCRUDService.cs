using MapsterMapper;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public abstract class BaseCRUDService<TModel, TSearch, TInsert, TUpdate> : BaseService<TModel, TSearch> where TModel : class where TSearch : BaseSearchObject
    {
        public BaseCRUDService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public virtual async Task<TModel> Insert(TInsert request)
        {
            TModel entity = Mapper.Map<TModel>(request);
            await BeforeInsert(request, entity);

            Context.Add(entity);
            await Context.SaveChangesAsync();
            return entity;
        }

        public virtual Task BeforeInsert(TInsert request, TModel entity) => Task.CompletedTask;

        public virtual async Task<TModel> Update(int id, TUpdate request)
        {
            var entity = await Context.Set<TModel>().FindAsync(id)
                ?? throw new NotFoundException("Record not found");

            Mapper.Map(request, entity);
            await BeforeUpdate(request, entity);

            await Context.SaveChangesAsync();
            return entity;
        }

        public virtual Task BeforeUpdate(TUpdate request, TModel entity) => Task.CompletedTask;

        public virtual async Task<TModel> Delete(int id)
        {
            var entity = await Context.Set<TModel>().FindAsync(id) ?? throw new NotFoundException("Record not found");
            Context.Remove(entity);
            await Context.SaveChangesAsync();
            return entity;
        }
    }
}
