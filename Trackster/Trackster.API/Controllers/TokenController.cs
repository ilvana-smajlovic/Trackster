using Microsoft.AspNetCore.Authorization;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    // Login sessions, so only admins may see or change them
    [Authorize(Roles = Roles.Admin)]
    public class TokenController : BaseCRUDController<Tokens, TokenDto, TokenSearchObject, TokenInsertRequest, TokenUpdateRequest>
    {
        public TokenController(ITokenService service) : base(service)
        {
        }
    }
}
