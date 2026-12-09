using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Trackster.Model;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;
using Trackster.Services.MediaStateMachine;

namespace Trackster.Services
{
    public class MediaService : BaseCRUDService<Media, MediaSearchObject, MediaInsertRequest, MediaUpdateRequest>, IMediaService
    {
        public const string MediaImagesFolder = "media_images";
        private const int MaxImageBytes = 10 * 1024 * 1024;

        private readonly BaseMediaState _mediaState;
        private readonly ICurrentUser _currentUser;

        public MediaService(TracksterContext context, IMapper mapper, BaseMediaState mediaState, ICurrentUser currentUser) : base(context, mapper)
        {
            _currentUser = currentUser;
            _mediaState = mediaState;
        }

        public override IQueryable<Media> AddFilter(MediaSearchObject search, IQueryable<Media> query)
        {
            // Deleted titles are only listed for admins, who can restore them
            if (search?.include_deleted == true)
            {
                _currentUser.RequireAdmin();
                query = query.IgnoreQueryFilters();
            }

            // Drafts and hidden titles are for admins; users only see published ones
            if (!_currentUser.IsAdmin)
            {
                query = query.Where(x => x.state_machine == MediaStates.Active);
            }

            if (!string.IsNullOrWhiteSpace(search?.title))
            {
                query = query.Where(x => x.title.Contains(search.title));
            }

            if (search?.media_status_id != null)
            {
                query = query.Where(x => x.media_status_id == search.media_status_id);
            }

            // "Coming soon": released after today, soonest first
            if (search?.upcoming == true)
            {
                var today = DateTime.UtcNow.Date;
                return query.Where(x => x.release_date > today).OrderBy(x => x.release_date).ThenBy(x => x.media_id);
            }

            // "Trending": the titles users have done the most with
            if (search?.order_by == MediaOrder.Popular)
            {
                return query
                    .OrderByDescending(m =>
                        Context.UserFavorites.Count(f => f.media_id == m.media_id)
                        + Context.WatchlistMovie.Count(w => w.movie.media_id == m.media_id)
                        + Context.WatchlistTVShow.Count(w => w.tvshow.media_id == m.media_id)
                        + Context.Reviews.Count(r => r.media_id == m.media_id && r.review_status_id == ReviewStatuses.Approved))
                    .ThenBy(m => m.title);
            }
            // The admin app's titles: highest rated first, deleted ones last
            if (search?.order_by == MediaOrder.Rating)
            {
                return query.OrderBy(m => m.is_deleted).ThenByDescending(m => m.rating).ThenBy(m => m.title).ThenBy(m => m.media_id);
            }
            if (!string.IsNullOrWhiteSpace(search?.order_by))
            {
                throw new UserException($"Unknown order_by \"{search.order_by}\"");
            }

            return query.OrderBy(m => m.media_id);
        }

        public override async Task<Media> Insert(MediaInsertRequest request)
        {
            await CheckReferences(request.language_id, request.streaming_service_id, request.media_status_id);
            var media = Mapper.Map<Media>(request);
            media.trailerUrl = string.IsNullOrWhiteSpace(media.trailerUrl) ? null : media.trailerUrl.Trim();

            // New titles start as drafts; users see them once an admin publishes them (MediaStateMachine)
            media.state_machine = MediaStates.Draft;

            Context.Media.Add(media);
            await Context.SaveChangesAsync();
            return media;
        }

        public async Task<string> SaveImage(byte[] content, string? contentType, string imagesDirectory)
        {
            if (content.Length > MaxImageBytes)
            {
                throw new UserException("Image is too large");
            }

            var extension = ImageFiles.Check(content, contentType, "Image");

            var fileName = $"{Guid.NewGuid():N}{extension}";
            Directory.CreateDirectory(imagesDirectory);
            await File.WriteAllBytesAsync(Path.Combine(imagesDirectory, fileName), content);

            return $"/{MediaImagesFolder}/{fileName}";
        }

        private const int TagWeight = 2;

        public async Task<List<SimilarMedia>> GetRecommendations(int id, int count)
        {
            count = Math.Clamp(count, 1, 30);

            var genreIds = Context.GenreMedia.Where(g => g.media_id == id).Select(g => g.genre_id);
            var tagIds = Context.MediaTags.Where(t => t.media_id == id).Select(t => t.tag_id);

            var ranked = await Context.Media
                .Where(m => m.media_id != id && m.state_machine != MediaStates.Hidden && m.state_machine != MediaStates.Draft)
                .Select(m => new
                {
                    media = m,
                    similarity =
                        Context.GenreMedia.Count(g => g.media_id == m.media_id && genreIds.Contains(g.genre_id)) +
                        TagWeight * Context.MediaTags.Count(t => t.media_id == m.media_id && tagIds.Contains(t.tag_id)),
                    popularity =
                        Context.UserFavorites.Count(f => f.media_id == m.media_id) +
                        Context.WatchlistMovie.Count(w => w.movie.media_id == m.media_id) +
                        Context.WatchlistTVShow.Count(w => w.tvshow.media_id == m.media_id) +
                        Context.Reviews.Count(r => r.media_id == m.media_id && r.review_status_id == ReviewStatuses.Approved)
                })
                .Where(x => x.similarity > 0)
                .OrderByDescending(x => x.similarity)
                .ThenByDescending(x => x.popularity)
                .ThenByDescending(x => x.media.rating)
                .Take(count)
                .ToListAsync();

            // The genres and tags each pick shares with this title, for the reason
            var ids = ranked.Select(x => x.media.media_id).ToList();
            var sharedGenres = (await Context.GenreMedia
                .Where(g => ids.Contains(g.media_id) && genreIds.Contains(g.genre_id))
                .Select(g => new { g.media_id, g.genre.genre_name })
                .ToListAsync())
                .ToLookup(g => g.media_id, g => g.genre_name);
            var sharedTags = (await Context.MediaTags
                .Where(t => ids.Contains(t.media_id) && tagIds.Contains(t.tag_id))
                .Select(t => new { t.media_id, t.tag!.name })
                .ToListAsync())
                .ToLookup(t => t.media_id, t => t.name);

            return ranked
                .Select(x => new SimilarMedia
                {
                    media = x.media,
                    shared_genres = sharedGenres[x.media.media_id].Distinct().OrderBy(n => n).ToList(),
                    shared_tags = sharedTags[x.media.media_id].Distinct().OrderBy(n => n).ToList(),
                    popularity = x.popularity,
                    similarity = x.similarity,
                })
                .ToList();
        }

        public const int MaxTagLength = 40;
        private const int MaxTagsPerMedia = 20;

        // At most MaxTagsPerMedia, so not paged
        public Task<List<string>> GetTags(int id)
        {
            return Context.MediaTags.Where(t => t.media_id == id)
                .Select(t => t.tag!.name)
                .OrderBy(name => name)
                .ToListAsync();
        }

        // Tags on titles that aren't deleted, most used first, for suggestions while typing
        public Task<PagedResult<string>> GetAllTags(NameSearchObject search)
        {
            var term = search?.name?.Trim();
            return Context.Tags
                .Where(t => string.IsNullOrEmpty(term) || t.name.Contains(term))
                .Select(t => new
                {
                    t.name,
                    uses = Context.MediaTags.Count(m => m.tag_id == t.tag_id &&
                        Context.Media.Any(x => x.media_id == m.media_id))
                })
                .Where(t => t.uses > 0)
                .OrderByDescending(t => t.uses)
                .ThenBy(t => t.name)
                .Select(t => t.name)
                .ToPagedAsync(search);
        }

        public async Task<List<string>> SetTags(int id, List<string>? tags)
        {
            if (!await Context.Media.AnyAsync(m => m.media_id == id))
            {
                throw new NotFoundException("Title not found");
            }

            var names = (tags ?? new List<string>())
                .Select(NormalizeTag)
                .Where(t => t.Length > 0)
                .Distinct()
                .ToList();

            if (names.Any(t => t.Length > MaxTagLength))
            {
                throw new UserException($"Tags can be at most {MaxTagLength} characters");
            }
            if (names.Count > MaxTagsPerMedia)
            {
                throw new UserException($"A title can have at most {MaxTagsPerMedia} tags");
            }

            await using var transaction = await Context.Database.BeginTransactionAsync();

            var existing = await Context.Tags.Where(t => names.Contains(t.name)).ToListAsync();
            foreach (var name in names.Where(n => existing.All(t => t.name != n)))
            {
                var tag = new Tags { name = name };
                Context.Tags.Add(tag);
                existing.Add(tag);
            }

            var links = await Context.MediaTags.Include(t => t.tag).Where(t => t.media_id == id).ToListAsync();
            var removed = links.Where(l => !names.Contains(l.tag!.name)).ToList();
            Context.MediaTags.RemoveRange(removed);
            foreach (var tag in existing.Where(t => links.All(l => l.tag!.name != t.name)))
            {
                Context.MediaTags.Add(new MediaTags { media_id = id, tag = tag });
            }

            await Context.SaveChangesAsync();

            // A tag nothing uses any more would still be suggested, so it goes
            var removedIds = removed.Select(l => l.tag_id).ToList();
            var unused = await Context.Tags
                .Where(t => removedIds.Contains(t.tag_id) && !Context.MediaTags.Any(m => m.tag_id == t.tag_id))
                .ToListAsync();
            if (unused.Count > 0)
            {
                Context.Tags.RemoveRange(unused);
                await Context.SaveChangesAsync();
            }

            await transaction.CommitAsync();
            return await GetTags(id);
        }

        public static string NormalizeTag(string? tag) =>
            string.Join(' ', (tag ?? "").Trim().ToLowerInvariant()
                .Split(' ', StringSplitOptions.RemoveEmptyEntries));

        public override async Task<Media> GetById(int id)
        {
            return await Context.Media
                .Include(x => x.streaming_service)
                .Include(x => x.language)
                .FirstOrDefaultAsync(m => m.media_id == id)
                ?? throw new NotFoundException("Title not found");
        }

        public override Task BeforeUpdate(MediaUpdateRequest request, Media entity)
        {
            return CheckReferences(request.language_id, request.streaming_service_id, request.media_status_id);
        }

        // A title's language, streaming service and status must exist; null means unchanged
        private async Task CheckReferences(int? languageId, int? streamingServiceId, int? mediaStatusId)
        {
            if (mediaStatusId != null && !await Context.MediaStatuses.AnyAsync(s => s.media_status_id == mediaStatusId))
            {
                throw new UserException("Status not found");
            }
            if (languageId != null && !await Context.Languages.AnyAsync(l => l.language_id == languageId))
            {
                throw new UserException("Language not found");
            }
            if (streamingServiceId != null && !await Context.StreamingServices.AnyAsync(s => s.streaming_service_id == streamingServiceId))
            {
                throw new UserException("Streaming service not found");
            }
        }

        public override async Task<Media> Delete(int id)
        {
            var media = await Context.Media.FirstOrDefaultAsync(m => m.media_id == id)
                ?? throw new NotFoundException("Title not found");

            media.is_deleted = true;
            media.deleted_at = DateTime.UtcNow;
            await Context.SaveChangesAsync();
            return media;
        }

        // Undoes Delete; reviews, cast, genres and tags are all still there
        public async Task<Media> Restore(int id)
        {
            var media = await Context.Media.IgnoreQueryFilters().FirstOrDefaultAsync(m => m.media_id == id)
                ?? throw new NotFoundException("Title not found");

            media.is_deleted = false;
            media.deleted_at = null;
            await Context.SaveChangesAsync();
            return media;
        }

        // Deletes a title for good, children before the title itself
        public async Task<Media> Purge(int id)
        {
            var media = await Context.Media.IgnoreQueryFilters().FirstOrDefaultAsync(m => m.media_id == id)
                ?? throw new NotFoundException("Title not found");
            if (!media.is_deleted)
            {
                throw new UserException("Only a deleted title can be removed for good. Delete it first.");
            }

            await using var transaction = await Context.Database.BeginTransactionAsync();

            var reviews = Context.Reviews.IgnoreQueryFilters().Where(r => r.media_id == id);
            await Context.ReviewReactions.IgnoreQueryFilters().Where(x => reviews.Select(r => r.review_id).Contains(x.review_id)).ExecuteDeleteAsync();
            await reviews.ExecuteDeleteAsync();
            await Context.Notifications.IgnoreQueryFilters().Where(n => n.media_id == id).ExecuteDeleteAsync();
            await Context.UserFavorites.IgnoreQueryFilters().Where(f => f.media_id == id).ExecuteDeleteAsync();
            await Context.WatchlistMovie.IgnoreQueryFilters().Where(w => w.movie.media_id == id).ExecuteDeleteAsync();
            await Context.WatchlistTVShow.IgnoreQueryFilters().Where(w => w.tvshow.media_id == id).ExecuteDeleteAsync();
            await Context.MediaStatistics.IgnoreQueryFilters().Where(s => s.media_id == id).ExecuteDeleteAsync();
            await Context.GenreMedia.IgnoreQueryFilters().Where(g => g.media_id == id).ExecuteDeleteAsync();
            await Context.MediaTags.IgnoreQueryFilters().Where(t => t.media_id == id).ExecuteDeleteAsync();
            await Context.MediaPersonRole.IgnoreQueryFilters().Where(r => r.media_id == id).ExecuteDeleteAsync();
            await Context.Movies.IgnoreQueryFilters().Where(m => m.media_id == id).ExecuteDeleteAsync();
            await Context.TVShows.IgnoreQueryFilters().Where(s => s.media_id == id).ExecuteDeleteAsync();
            await Context.Media.IgnoreQueryFilters().Where(m => m.media_id == id).ExecuteDeleteAsync();

            await transaction.CommitAsync();
            return media;
        }

        public async Task<Media> Activate(int id) => await (await StateOf(id)).Activate(id);

        public async Task<Media> Edit(int id) => await (await StateOf(id)).Edit(id);

        public async Task<Media> Hide(int id) => await (await StateOf(id)).Hide(id);

        public async Task<List<string>> AllowedActions(int id)
        {
            if (id <= 0)
            {
                return _mediaState.CreateState(MediaStates.Initial).AllowedActions(null);
            }
            var entity = await Context.Media.FindAsync(id) ?? throw new NotFoundException("Title not found");
            return _mediaState.CreateState(entity.state_machine).AllowedActions(entity);
        }

        private async Task<BaseMediaState> StateOf(int id)
        {
            var entity = await GetById(id);
            return _mediaState.CreateState(entity!.state_machine);
        }
    }
}
