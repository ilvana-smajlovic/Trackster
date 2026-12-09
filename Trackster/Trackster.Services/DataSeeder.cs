using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services
{
    public static class DataSeeder
    {
        public const string Password = "test";

        public static async Task SeedIfEmpty(TracksterContext context, string seedDirectory, string mediaImagesDirectory,
            string profilePicturesDirectory, ILogger logger)
        {
            if (await context.Users.AnyAsync())
            {
                return;
            }

            var path = Path.Combine(seedDirectory, "seed.json");
            if (!File.Exists(path))
            {
                logger.LogWarning("The database is empty but {Path} is missing, so no test data was added", path);
                return;
            }

            var seed = JsonSerializer.Deserialize<SeedFile>(await File.ReadAllTextAsync(path))
                ?? throw new InvalidOperationException($"{path} is empty");
            var images = Path.Combine(seedDirectory, "images");
            Directory.CreateDirectory(mediaImagesDirectory);
            Directory.CreateDirectory(profilePicturesDirectory);

            await using var transaction = await context.Database.BeginTransactionAsync();
            await new Run(context, seed, DateTime.UtcNow, images, profilePicturesDirectory).All();
            await transaction.CommitAsync();

            logger.LogInformation("Added test data: {Titles} titles, {People} people, {Users} users (password \"{Password}\")",
                seed.media.Count, seed.people.Count, seed.users.Count, Password);
        }

        private class Run
        {
            private readonly TracksterContext _db;
            private readonly SeedFile _seed;
            private readonly DateTime _now;
            private readonly string _images, _profilePictures;

            // seed.json ids -> ids in this database
            private readonly Dictionary<int, int> _genres = new(), _languages = new(), _services = new(),
                _crewRoles = new(), _userRoles = new(), _media = new(), _people = new();
            private readonly Dictionary<int, Movies> _movies = new();
            private readonly Dictionary<int, TVShows> _shows = new();
            private readonly Dictionary<string, Users> _users = new();
            private readonly Dictionary<(string, int), Reviews> _reviews = new();

            public Run(TracksterContext db, SeedFile seed, DateTime now, string images, string profilePictures)
            {
                _db = db; _seed = seed; _now = now;
                _images = images; _profilePictures = profilePictures;
            }

            private DateTime DaysAgo(int days) => _now.AddDays(-days);

            public async Task All()
            {
                await ReferenceData();
                await Catalogue();
                await Accounts();
                await Activity();
                await Notifications();
            }

            private async Task ReferenceData()
            {
                await Add(_seed.genres, _genres, x => new Genres { genre_name = x.name }, e => e.genre_id);
                await Add(_seed.languages, _languages, x => new Languages { language_name = x.name }, e => e.language_id);
                await Add(_seed.streaming_services, _services, x => new StreamingServices { service_name = x.name, url = x.url ?? "" }, e => e.streaming_service_id);
                await Add(_seed.crew_roles, _crewRoles, x => new CrewRoles { crew_role_name = x.name }, e => e.crew_role_id);
                await Add(_seed.user_roles, _userRoles, x => new UserRoles { user_role_name = x.name }, e => e.user_role_id);
                // Genders, MediaStatuses, NotificationTypes and ReviewStatuses come with the migrations
            }

            private async Task Add<T>(List<SeedNamed> rows, Dictionary<int, int> ids, Func<SeedNamed, T> make, Func<T, int> idOf) where T : class
            {
                var made = rows.Select(r => (r.id, entity: make(r))).ToList();
                _db.AddRange(made.Select(m => m.entity));
                await _db.SaveChangesAsync();
                foreach (var (id, entity) in made) ids[id] = idOf(entity);
            }

            private async Task Catalogue()
            {
                var tags = new Dictionary<string, Tags>();
                foreach (var m in _seed.media)
                {
                    var media = new Media
                    {
                        title = m.title,
                        description = m.description,
                        release_date = DateTime.Parse(m.release_date),
                        media_status_id = m.media_status_id,
                        rating = m.rating,
                        language_id = _languages[m.language_id],
                        streaming_service_id = _services[m.streaming_service_id],
                        trailerUrl = m.trailer_url,
                        state_machine = m.state ?? MediaStates.Active,
                        picture = m.picture,
                        backdrop = m.backdrop,
                    };
                    _db.Media.Add(media);
                    await _db.SaveChangesAsync();
                    _media[m.id] = media.media_id;

                    if (m.type == "movie")
                    {
                        var movie = new Movies { media_id = media.media_id, runtime = m.runtime };
                        _db.Movies.Add(movie);
                        _movies[m.id] = movie;
                    }
                    else
                    {
                        var show = new TVShows { media_id = media.media_id, season_count = m.season_count, episode_count = m.episode_count, episode_runtime = m.episode_runtime };
                        _db.TVShows.Add(show);
                        _shows[m.id] = show;
                    }

                    foreach (var genreId in m.genre_ids)
                    {
                        _db.GenreMedia.Add(new GenreMedia { media_id = media.media_id, genre_id = _genres[genreId] });
                    }
                    foreach (var name in m.tags)
                    {
                        if (!tags.TryGetValue(name, out var tag))
                        {
                            tag = new Tags { name = name };
                            tags[name] = tag;
                        }
                        _db.MediaTags.Add(new MediaTags { media_id = media.media_id, tag = tag });
                    }
                }
                await _db.SaveChangesAsync();

                foreach (var p in _seed.people)
                {
                    var person = new People
                    {
                        name = p.name,
                        last_name = p.last_name,
                        birthday = DateTime.Parse(p.birthday),
                        biography = p.biography,
                        gender_id = p.gender_id,
                        picture = p.picture,
                    };
                    _db.People.Add(person);
                    await _db.SaveChangesAsync();
                    _people[p.id] = person.person_id;
                }

                foreach (var c in _seed.credits)
                {
                    _db.MediaPersonRole.Add(new MediaPersonCrewRole
                    {
                        media_id = _media[c.media_id],
                        person_id = _people[c.person_id],
                        crew_role_id = c.crew_role_id == null ? null : _crewRoles[c.crew_role_id.Value],
                        character_name = c.character_name,
                    });
                }
                await _db.SaveChangesAsync();
            }

            private async Task Accounts()
            {
                var roleIds = _seed.user_roles.ToDictionary(r => r.name, r => _userRoles[r.id]);
                foreach (var u in _seed.users)
                {
                    var salt = PasswordHasher.GenerateSalt();
                    var user = new Users
                    {
                        username = u.username,
                        email = u.email,
                        password_salt = salt,
                        password_hash = PasswordHasher.Hash(salt, Password),
                        bio = u.bio,
                        created_at = DaysAgo(u.joined_days_ago),
                        user_role_id = roleIds[u.role],
                        status = true,
                        birth_date = u.birth_date == null ? null : DateTime.Parse(u.birth_date),
                        gender_id = u.gender_id,
                        language = u.language,
                        profile_picture = u.picture == null ? null : CopyProfilePicture(u.picture, $"seed-{u.picture}"),
                    };
                    _db.Users.Add(user);
                    _users[u.username] = user;
                }
                await _db.SaveChangesAsync();

                foreach (var (username, genreIds) in _seed.preferences)
                {
                    var wanted = genreIds.Select(id => _genres[id]).ToList();
                    _db.UserPreferences.Add(new UserPreferences
                    {
                        user_id = _users[username].user_id,
                        preferred_genres = await _db.Genres.Where(g => wanted.Contains(g.genre_id)).ToListAsync(),
                    });
                }
                await _db.SaveChangesAsync();
            }

            private async Task Activity()
            {
                foreach (var w in _seed.watchlist)
                {
                    var userId = _users[w.user].user_id;
                    var added = DaysAgo(w.days_ago);
                    if (_movies.TryGetValue(w.media_id, out var movie))
                    {
                        _db.WatchlistMovie.Add(new WatchlistMovie { user_id = userId, movie_id = movie.movie_id, watch_state = w.state, added_at = added });
                    }
                    else
                    {
                        _db.WatchlistTVShow.Add(new WatchlistTVShow { user_id = userId, tvshow_id = _shows[w.media_id].tvshow_id, watch_state = w.state, added_at = added });
                    }

                    // The watch record the app keeps (see WatchActivity), dated like the entry
                    if (w.state is WatchStates.Watching or WatchStates.Finished)
                    {
                        var mediaId = _media[w.media_id];
                        var finished = w.state == WatchStates.Finished;
                        _db.MediaStatistics.Add(new MediaStatistics
                        {
                            user_id = userId,
                            media_id = mediaId,
                            completed = finished,
                            total_watch_time = finished ? await WatchActivity.FullLength(_db, mediaId) : 0,
                            last_watched_at = added,
                        });
                    }
                }

                foreach (var f in _seed.favorites)
                {
                    _db.UserFavorites.Add(new UserFavorites { user_id = _users[f.user].user_id, media_id = _media[f.media_id], added_at = DaysAgo(f.days_ago) });
                }

                var moderator = _seed.users.First(u => u.role == Roles.Admin).username;
                foreach (var r in _seed.reviews)
                {
                    var status = r.status switch
                    {
                        "pending" => ReviewStatuses.Pending,
                        "rejected" => ReviewStatuses.Rejected,
                        _ => ReviewStatuses.Approved,
                    };
                    var review = new Reviews
                    {
                        user_id = _users[r.user].user_id,
                        media_id = _media[r.media_id],
                        rating = r.rating,
                        review_text = r.text,
                        review_status_id = status,
                        created_at = DaysAgo(r.days_ago),
                        reviewed_by_user_id = status == ReviewStatuses.Pending ? null : _users[moderator].user_id,
                        reviewed_at = status == ReviewStatuses.Pending ? null : DaysAgo(r.days_ago).AddDays(1),
                        rejection_reason = status == ReviewStatuses.Rejected ? r.reason : null,
                    };
                    _db.Reviews.Add(review);
                    _reviews[(r.user, r.media_id)] = review;
                }
                await _db.SaveChangesAsync();

                foreach (var x in _seed.reactions)
                {
                    var review = _reviews[(x.review[0].GetString()!, x.review[1].GetInt32())];
                    _db.ReviewReactions.Add(new ReviewReactions
                    {
                        review_id = review.review_id,
                        user_id = _users[x.user].user_id,
                        is_like = x.like,
                        created_at = review.created_at.AddHours(6),
                    });
                }

                foreach (var pair in _seed.follows)
                {
                    _db.UserFolllow.Add(new UserFollow { follower_id = _users[pair[0]].user_id, followed_user_id = _users[pair[1]].user_id });
                }
                await _db.SaveChangesAsync();
            }

            private async Task Notifications()
            {
                foreach (var n in _seed.notifications)
                {
                    var at = DaysAgo(n.days_ago);
                    _db.Notifications.Add(new Notifications
                    {
                        user_id = _users[n.user].user_id,
                        notification_type_id = NotificationTypes.IdOf(n.type),
                        title = n.title,
                        message = n.message,
                        media_id = n.media_id == null ? null : _media[n.media_id.Value],
                        from_user_id = n.from_user == null ? null : _users[n.from_user].user_id,
                        in_app = true,
                        is_read = n.read,
                        scheduled_time = at,
                        sent_time = at,
                    });
                }
                foreach (var s in _seed.notification_settings)
                {
                    _db.NotificationSettings.Add(new NotificationSettings
                    {
                        user_id = _users[s.user].user_id,
                        notification_type_id = NotificationTypes.IdOf(s.type),
                        push_enabled = s.push,
                        email_enabled = s.email || NotificationTypes.IsEmailRequired(s.type),
                    });
                }
                await _db.SaveChangesAsync();
            }

            // Copies a seed picture from images/users to where uploads are served from
            private string? CopyProfilePicture(string file, string asName)
            {
                var from = Path.Combine(_images, "users", file);
                if (!File.Exists(from)) return null;
                File.Copy(from, Path.Combine(_profilePictures, asName), overwrite: true);
                return $"/{UserService.ProfilePicturesFolder}/{asName}";
            }
        }

        private class SeedFile
        {
            public List<SeedNamed> genres { get; set; } = new();
            public List<SeedNamed> languages { get; set; } = new();
            public List<SeedNamed> streaming_services { get; set; } = new();
            public List<SeedNamed> crew_roles { get; set; } = new();
            public List<SeedNamed> user_roles { get; set; } = new();
            public List<SeedMedia> media { get; set; } = new();
            public List<SeedPerson> people { get; set; } = new();
            public List<SeedCredit> credits { get; set; } = new();
            public List<SeedUser> users { get; set; } = new();
            public Dictionary<string, List<int>> preferences { get; set; } = new();
            public List<SeedWatch> watchlist { get; set; } = new();
            public List<SeedFavorite> favorites { get; set; } = new();
            public List<SeedReview> reviews { get; set; } = new();
            public List<SeedReaction> reactions { get; set; } = new();
            public List<List<string>> follows { get; set; } = new();
            public List<SeedNotification> notifications { get; set; } = new();
            public List<SeedSetting> notification_settings { get; set; } = new();
        }

        private class SeedNamed { public int id { get; set; } public string name { get; set; } = ""; public string? url { get; set; } }
        private class SeedMedia
        {
            public int id { get; set; }
            public string title { get; set; } = "";
            public string description { get; set; } = "";
            public string release_date { get; set; } = "";
            public int media_status_id { get; set; }
            public float rating { get; set; }
            public int language_id { get; set; }
            public int streaming_service_id { get; set; }
            public string? trailer_url { get; set; }
            public string type { get; set; } = "";
            public int? runtime { get; set; }
            public int? season_count { get; set; }
            public int? episode_count { get; set; }
            public int? episode_runtime { get; set; }
            public List<int> genre_ids { get; set; } = new();
            // Image links (TMDB), as set in the admin app
            public string? picture { get; set; }
            public string? backdrop { get; set; }
            public List<string> tags { get; set; } = new();
            // "draft" or "hidden"; published ("active") when left out
            public string? state { get; set; }
        }
        private class SeedPerson
        {
            public int id { get; set; }
            public string name { get; set; } = "";
            public string last_name { get; set; } = "";
            public string birthday { get; set; } = "";
            public string biography { get; set; } = "";
            public int gender_id { get; set; }
            public string? picture { get; set; }
        }
        private class SeedCredit { public int media_id { get; set; } public int person_id { get; set; } public int? crew_role_id { get; set; } public string? character_name { get; set; } }
        private class SeedUser
        {
            public string username { get; set; } = "";
            public string email { get; set; } = "";
            public string role { get; set; } = "";
            public string? bio { get; set; }
            // A file in images/users
            public string? picture { get; set; }
            public string? birth_date { get; set; }
            public int? gender_id { get; set; }
            public string? language { get; set; }
            public int joined_days_ago { get; set; }
        }
        private class SeedWatch { public string user { get; set; } = ""; public int media_id { get; set; } public string state { get; set; } = ""; public int days_ago { get; set; } }
        private class SeedFavorite { public string user { get; set; } = ""; public int media_id { get; set; } public int days_ago { get; set; } }
        // status: "approved", "pending" or "rejected" (with the reason); decided by the first admin a day after it was written
        private class SeedReview { public string user { get; set; } = ""; public int media_id { get; set; } public int rating { get; set; } public string? text { get; set; } public string status { get; set; } = "approved"; public string? reason { get; set; } public int days_ago { get; set; } }
        private class SeedReaction { public string user { get; set; } = ""; public List<JsonElement> review { get; set; } = new(); public bool like { get; set; } }
        private class SeedNotification
        {
            public string user { get; set; } = "";
            public string type { get; set; } = "";
            public int? media_id { get; set; }
            public string? from_user { get; set; }
            public string title { get; set; } = "";
            public string message { get; set; } = "";
            public bool read { get; set; }
            public int days_ago { get; set; }
        }
        private class SeedSetting { public string user { get; set; } = ""; public string type { get; set; } = ""; public bool push { get; set; } public bool email { get; set; } }
    }
}
