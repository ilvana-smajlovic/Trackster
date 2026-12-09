using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class ReviewService : BaseCRUDService<Reviews, ReviewSearchObject, ReviewInsertRequest, ReviewUpdateRequest>, IReviewService
    {
        private static readonly Dictionary<int, int[]> AllowedTransitions = new()
        {
            [ReviewStatuses.Pending] = new[] { ReviewStatuses.Approved, ReviewStatuses.Rejected },
            [ReviewStatuses.Approved] = Array.Empty<int>(),
            [ReviewStatuses.Rejected] = Array.Empty<int>(),
        };

        private readonly INotificationSender _notificationSender;
        private readonly ICurrentUser _currentUser;

        public ReviewService(TracksterContext context, IMapper mapper, INotificationSender notificationSender, ICurrentUser currentUser) : base(context, mapper)
        {
            _currentUser = currentUser;
            _notificationSender = notificationSender;
        }

        public override IQueryable<Reviews> AddFilter(ReviewSearchObject search, IQueryable<Reviews> query)
        {
            query = WithDetails(query);

            if (search?.rating != null)
            {
                query = query.Where(x => x.rating == search.rating);
            }
            if (search?.user_id != null)
            {
                query = query.Where(x => x.user_id == search.user_id);
            }
            if (search?.media_id != null)
            {
                query = query.Where(x => x.media_id == search.media_id);
            }
            if (search?.review_status_id != null)
            {
                query = query.Where(x => x.review_status_id == search.review_status_id);
            }
            query = Matching(query, search?.search);
            return query.OrderByDescending(x => x.created_at).ThenByDescending(x => x.review_id);
        }

        private static IQueryable<Reviews> Matching(IQueryable<Reviews> query, string? term)
        {
            term = term?.Trim();
            return string.IsNullOrEmpty(term)
                ? query
                : query.Where(r => r.media.title.Contains(term) || r.user.username.Contains(term)
                    || (r.review_text != null && r.review_text.Contains(term)));
        }

        private static IQueryable<Reviews> WithDetails(IQueryable<Reviews> query) => query
            .Include(r => r.user)
            .Include(r => r.media)
            .Include(r => r.review_status)
            .Include(r => r.reviewed_by);

        // Always written as the logged-in user, whatever the app sends
        public override async Task<Reviews> Insert(ReviewInsertRequest request)
        {
            request.user_id = _currentUser.RequireUserId();
            if (request.rating < 1 || request.rating > 10)
            {
                throw new UserException("Rating must be between 1 and 10");
            }

            var media = await Context.Media.FirstOrDefaultAsync(m => m.media_id == request.media_id)
                ?? throw new UserException("Media not found");

            // A title can only be reviewed once it's out
            if (media.release_date > DateTime.UtcNow.Date)
            {
                throw new UserException($"{media.title} isn't released yet. You can review it from {media.release_date:d MMM yyyy}.");
            }

            // One review per user per media; a rejected one has to be deleted before writing again
            if (await Context.Reviews.AnyAsync(r => r.user_id == request.user_id && r.media_id == request.media_id))
            {
                throw new UserException("You have already reviewed this title");
            }

            var review = Mapper.Map<Reviews>(request);
            review.review_text = string.IsNullOrWhiteSpace(request.review_text) ? null : request.review_text;
            // Pending until an admin approves it; only then is it public
            review.review_status_id = ReviewStatuses.Pending;
            review.created_at = DateTime.UtcNow;

            Context.Reviews.Add(review);
            await Context.SaveChangesAsync();
            // With its author, title and status, as every review the API answers with
            return await GetById(review.review_id);
        }

        public async Task<Reviews> ApproveReview(int review_id)
        {
            var review = await Moderate(review_id, ReviewStatuses.Approved, null);
            var mediaTitle = await MediaTitle(review.media_id);
            await _notificationSender.Notify(new[] { review.user_id }, NotificationTypes.ReviewApproved,
                language => NotificationTexts.ReviewApproved(language, mediaTitle), review.media_id);

            // The approval and its notification are saved together
            await Context.SaveChangesAsync();
            return review;
        }

        public async Task<Reviews> RejectReview(ReviewRejectRequest request)
        {
            var reason = request.reason.Trim();
            var review = await Moderate(request.review_id, ReviewStatuses.Rejected, reason);
            var mediaTitle = await MediaTitle(review.media_id);
            await _notificationSender.Notify(new[] { review.user_id }, NotificationTypes.ReviewRejected,
                language => NotificationTexts.ReviewRejected(language, mediaTitle, reason), review.media_id);

            // The rejection and its notification are saved together
            await Context.SaveChangesAsync();
            return review;
        }

        // Moves a review to another status, recording who did it and when; the caller saves
        private async Task<Reviews> Moderate(int reviewId, int to, string? reason)
        {
            var review = await WithDetails(Context.Reviews).FirstOrDefaultAsync(r => r.review_id == reviewId)
                ?? throw new NotFoundException("Review not found");

            if (!AllowedTransitions[review.review_status_id].Contains(to))
            {
                throw new UserException(review.review_status_id switch
                {
                    ReviewStatuses.Approved => "This review was already approved",
                    ReviewStatuses.Rejected => "This review was already rejected",
                    _ => "This review can't be moved to that status"
                });
            }

            review.review_status_id = to;
            review.reviewed_by = await Context.Users.FindAsync(_currentUser.RequireUserId());
            review.reviewed_at = DateTime.UtcNow;
            review.rejection_reason = reason;
            return review;
        }

        // Admin: reviews waiting to be approved, oldest first
        public Task<PagedResult<Reviews>> GetPending(ReviewSearchObject search)
        {
            return Matching(WithDetails(Context.Reviews), search?.search)
                .Where(r => r.review_status_id == ReviewStatuses.Pending)
                .OrderBy(r => r.created_at)
                .ThenBy(r => r.review_id)
                .ToPagedAsync(search);
        }

        public override async Task<Reviews> GetById(int id)
        {
            return await WithDetails(Context.Reviews).FirstOrDefaultAsync(r => r.review_id == id)
                ?? throw new NotFoundException("Review not found");
        }

        // Everyone sees approved reviews; the author also sees their own pending or rejected one, first
        public async Task<PagedResult<Reviews>> GetByMediaId(int mediaId, string? username, BaseSearchObject search)
        {
            var page = await WithDetails(Context.Reviews)
                .Where(r => r.media_id == mediaId &&
                    (r.review_status_id == ReviewStatuses.Approved || r.user.username == username))
                .OrderByDescending(r => r.user.username == username)
                .ThenByDescending(r => r.created_at)
                .ThenByDescending(r => r.review_id)
                .ToPagedAsync(search);

            await FillReactions(page.ResultList, username);
            return page;
        }

        public async Task<Reviews> React(string? username, ReviewReactionRequest request)
        {
            var user = await Context.Users.FirstOrDefaultAsync(u => u.username == username)
                ?? throw new NotFoundException("User not found");

            var review = await WithDetails(Context.Reviews).FirstOrDefaultAsync(r => r.review_id == request.review_id)
                ?? throw new NotFoundException("Review not found");

            if (review.user_id == user.user_id)
            {
                throw new UserException("You can't react to your own review");
            }
            if (review.review_status_id != ReviewStatuses.Approved)
            {
                throw new UserException("Only published reviews can be liked or disliked");
            }

            var existing = await Context.ReviewReactions.FirstOrDefaultAsync(x => x.review_id == review.review_id && x.user_id == user.user_id);

            // Only a new like tells the author; removing one or disliking doesn't
            var becameLike = request.is_like && (existing == null || !existing.is_like);

            // The like is saved first so the notification can count it
            await using var transaction = await Context.Database.BeginTransactionAsync();

            if (existing == null)
            {
                Context.ReviewReactions.Add(new ReviewReactions
                {
                    review_id = review.review_id,
                    user_id = user.user_id,
                    is_like = request.is_like,
                    created_at = DateTime.UtcNow
                });
            }
            else if (existing.is_like == request.is_like)
            {
                Context.ReviewReactions.Remove(existing);
            }
            else
            {
                existing.is_like = request.is_like;
            }

            await Context.SaveChangesAsync();

            if (becameLike)
            {
                var likes = await Context.ReviewReactions.CountAsync(x => x.review_id == review.review_id && x.is_like);
                var mediaTitle = await MediaTitle(review.media_id);

                // Collected into one notification until the author reads it
                await _notificationSender.NotifyOrUpdateUnread(review.user_id, NotificationTypes.ReviewLiked,
                    language => NotificationTexts.ReviewLiked(language, user.username, likes - 1, mediaTitle), review.media_id);
                await Context.SaveChangesAsync();
            }
            await transaction.CommitAsync();

            await FillReactions(new List<Reviews> { review }, username);
            return review;
        }

        private async Task<string> MediaTitle(int mediaId)
        {
            return await Context.Media.Where(m => m.media_id == mediaId).Select(m => m.title).FirstOrDefaultAsync() ?? "";
        }

        private async Task FillReactions(IList<Reviews> reviews, string? username)
        {
            var reviewIds = reviews.Select(r => r.review_id).ToList();
            var reactions = await Context.ReviewReactions
                .Where(x => reviewIds.Contains(x.review_id))
                .Select(x => new { x.review_id, x.is_like, x.user.username })
                .ToListAsync();

            foreach (var review in reviews)
            {
                var reviewReactions = reactions.Where(x => x.review_id == review.review_id).ToList();
                review.like_count = reviewReactions.Count(x => x.is_like);
                review.dislike_count = reviewReactions.Count(x => !x.is_like);
                review.user_reaction = reviewReactions.FirstOrDefault(x => x.username == username)?.is_like;
            }
        }

        public override async Task<Reviews> Delete(int id)
        {
            var review = await GetById(id);
            await RemoveWithReactions(review);
            return review;
        }

        // The author withdraws their own review, e.g. to write it again after a rejection
        public async Task<Reviews> DeleteMine(int id)
        {
            var review = await GetById(id);
            if (review.user_id != _currentUser.RequireUserId())
            {
                throw new ForbiddenException("You can only delete your own reviews");
            }
            await RemoveWithReactions(review);
            return review;
        }

        // Foreign keys don't cascade, so the likes go first, in one transaction
        private async Task RemoveWithReactions(Reviews review)
        {
            await using var transaction = await Context.Database.BeginTransactionAsync();
            await Context.ReviewReactions.Where(x => x.review_id == review.review_id).ExecuteDeleteAsync();
            Context.Reviews.Remove(review);
            await Context.SaveChangesAsync();
            await transaction.CommitAsync();
        }
    }
}
