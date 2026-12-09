using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Trackster.Model;
using Trackster.Model.Dtos;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Services;

namespace Trackster.API.Controllers
{
    // Reviews are Pending until an admin approves or rejects them (see ReviewService)
    [ApiController]
    [Route("[controller]/[action]")]
    public class ReviewController : UserDataController<Reviews, ReviewDto, ReviewSearchObject, ReviewInsertRequest, ReviewUpdateRequest>
    {
        protected new IReviewService _service;

        public ReviewController(IReviewService service) : base(service)
        {
            _service = service;
        }

        [HttpGet]
        [Authorize(Roles = Roles.Admin)]
        public override Task<PagedResult<ReviewDto>> GetList([FromQuery] ReviewSearchObject searchObject)
        {
            return base.GetList(searchObject);
        }

        [HttpGet("{id}")]
        [Authorize(Roles = Roles.Admin)]
        public override Task<ReviewDto> GetById(int id)
        {
            return base.GetById(id);
        }

        [HttpPost]
        public override Task<ReviewDto> Insert(ReviewInsertRequest request)
        {
            return base.Insert(request);
        }

        // The author withdraws their own review, e.g. to write it again
        [HttpDelete("{id}")]
        public async Task<ReviewDto> DeleteMine(int id)
        {
            return (await _service.DeleteMine(id)).Adapt<ReviewDto>();
        }

        // A title's approved reviews, the user's own first; none is a normal state, so an empty page rather than 404
        [HttpGet("{mediaId}")]
        public async Task<PagedResult<ReviewDto>> GetByMediaId(int mediaId, [FromQuery] BaseSearchObject search)
        {
            return (await _service.GetByMediaId(mediaId, CurrentUsername, search)).Adapt<PagedResult<ReviewDto>>();
        }

        [HttpPost]
        public async Task<ReviewDto> React(ReviewReactionRequest request)
        {
            return (await _service.React(CurrentUsername, request)).Adapt<ReviewDto>();
        }

        [HttpPut]
        [Authorize(Roles = Roles.Admin)]
        public async Task<ReviewDto> ApproveReview(int review_id)
        {
            return (await _service.ApproveReview(review_id)).Adapt<ReviewDto>();
        }

        [HttpPost]
        [Authorize(Roles = Roles.Admin)]
        public async Task<ReviewDto> RejectReview(ReviewRejectRequest request)
        {
            return (await _service.RejectReview(request)).Adapt<ReviewDto>();
        }

        // Admin: reviews waiting to be approved, oldest first
        [HttpGet]
        [Authorize(Roles = Roles.Admin)]
        public async Task<PagedResult<ReviewDto>> GetPending([FromQuery] ReviewSearchObject search)
        {
            return (await _service.GetPending(search)).Adapt<PagedResult<ReviewDto>>();
        }

        [HttpDelete]
        [Authorize(Roles = Roles.Admin)]
        public override Task<ReviewDto> Delete(int id)
        {
            return base.Delete(id);
        }

        private string? CurrentUsername => User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
    }
}
