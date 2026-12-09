using MapsterMapper;
using Trackster.Model;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class BaseService<TModel, TSearch> : IService<TModel, TSearch> where TSearch : BaseSearchObject where TModel : class
    {
        public TracksterContext Context { get; set; }
        public IMapper Mapper { get; set; }

        public BaseService(TracksterContext context, IMapper mapper)
        {
            Context = context;
            Mapper = mapper;
        }

        public virtual Task<PagedResult<TModel>> GetPaged(TSearch search)
        {
            return AddFilter(search, Context.Set<TModel>().AsQueryable()).ToPagedAsync(search);
        }

        public virtual IQueryable<TModel> AddFilter(TSearch search, IQueryable<TModel> query)
        {
            return query;
        }

        public virtual async Task<TModel> GetById(int id)
        {
            return await Context.Set<TModel>().FindAsync(id) ?? throw new NotFoundException("Record not found");
        }
    }
}
