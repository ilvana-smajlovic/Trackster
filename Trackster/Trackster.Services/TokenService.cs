using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class TokenService : BaseCRUDService<Tokens, TokenSearchObject, TokenInsertRequest, TokenUpdateRequest>, ITokenService
    {
        public TokenService(TracksterContext context, IMapper mapper) : base(context, mapper)
        {
        }

        public override IQueryable<Tokens> AddFilter(TokenSearchObject search, IQueryable<Tokens> query)
        {
            query = query.Include(x => x.user);
            if (search?.token_id != null) query = query.Where(x => x.token_id == search.token_id);
            if (search?.user_id != null) query = query.Where(x => x.user_id == search.user_id);
            return query.OrderByDescending(x => x.expiration);
        }
    }
}
