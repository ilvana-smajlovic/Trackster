using Microsoft.EntityFrameworkCore;
using Trackster.Model;

namespace Trackster.Repository
{
    public class TracksterContext : DbContext
    {   
        public TracksterContext(DbContextOptions<TracksterContext> dbContext)
          : base(dbContext) { }

        public DbSet<GenreMedia> GenreMedia { get; set; }
        public DbSet<Genres> Genres { get; set; }
        public DbSet<Languages> Languages { get; set; }
        public DbSet<Media> Media { get; set; }
        public DbSet<MediaPersonCrewRole> MediaPersonRole { get; set; }
        public DbSet<MediaStatistics> MediaStatistics { get; set; }
        public DbSet<Movies> Movies { get; set; }
        public DbSet<News> News { get; set; }
        public DbSet<Notifications> Notifications { get; set; }
        public DbSet<NotificationSettings> NotificationSettings { get; set; }
        public DbSet<DeviceTokens> DeviceTokens { get; set; }
        public DbSet<People> People { get; set; }
        public DbSet<Reviews> Reviews { get; set; }
        public DbSet<ReviewReactions> ReviewReactions { get; set; }
        public DbSet<CrewRoles> CrewRoles { get; set; }
        public DbSet<StreamingServices> StreamingServices { get; set; }
        public DbSet<Tokens> Tokens { get; set; }
        public DbSet<PasswordResetCodes> PasswordResetCodes { get; set; }
        public DbSet<TVShows> TVShows { get; set; }
        public DbSet<UserFavorites> UserFavorites { get; set; }
        public DbSet<UserFollow> UserFolllow { get; set; }
        public DbSet<UserPreferences> UserPreferences { get; set; }
        public DbSet<Users> Users { get; set; }
        public DbSet<UserRoles> UserRoles { get; set; }
        public DbSet<WatchlistMovie> WatchlistMovie { get; set; }
        public DbSet<WatchlistTVShow> WatchlistTVShow { get; set; }
        public DbSet<Tags> Tags { get; set; }
        public DbSet<MediaTags> MediaTags { get; set; }
        public DbSet<Genders> Genders { get; set; }
        public DbSet<MediaStatuses> MediaStatuses { get; set; }
        public DbSet<NotificationTypes> NotificationTypes { get; set; }
        public DbSet<ReviewStatuses> ReviewStatuses { get; set; }

        protected override void OnModelCreating(ModelBuilder builder)
        {
            base.OnModelCreating(builder);

            // One like/dislike per user per review
            builder.Entity<ReviewReactions>()
                .HasIndex(x => new { x.review_id, x.user_id })
                .IsUnique();

            // One setting per user per notification type
            builder.Entity<NotificationSettings>()
                .HasIndex(x => new { x.user_id, x.notification_type_id })
                .IsUnique();

            // A phone belongs to whoever logged in on it last
            builder.Entity<DeviceTokens>()
                .HasIndex(x => x.token)
                .IsUnique();

            // The Notifications screen and the "already sent?" checks
            builder.Entity<Notifications>()
                .HasIndex(x => new { x.user_id, x.notification_type_id, x.media_id });
            // Two links to Users: who it's for, and who it's about
            builder.Entity<Notifications>()
                .HasOne(x => x.user).WithMany().HasForeignKey(x => x.user_id);
            builder.Entity<Notifications>()
                .HasOne(x => x.from_user).WithMany().HasForeignKey(x => x.from_user_id);

            // The same article shows up in every refresh of its feed
            builder.Entity<News>()
                .HasIndex(x => x.url)
                .IsUnique();

            // The app lists the newest articles first
            builder.Entity<News>()
                .HasIndex(x => x.published_at);

            MarkTimestampsUtc(builder);

            // A user's favourite genres: many users can like the same genre
            builder.Entity<UserPreferences>()
                .HasMany(p => p.preferred_genres)
                .WithMany()
                .UsingEntity(j => j.ToTable("UserPreferredGenres"));
            builder.Entity<UserPreferences>()
                .HasIndex(p => p.user_id)
                .IsUnique();
            // One watch record per user and title (see WatchActivity)
            builder.Entity<MediaStatistics>()
                .HasIndex(s => new { s.user_id, s.media_id })
                .IsUnique();

            // A tag exists once, and is put on a title once
            builder.Entity<Tags>()
                .HasIndex(x => x.name)
                .IsUnique();
            builder.Entity<MediaTags>()
                .HasIndex(x => new { x.media_id, x.tag_id })
                .IsUnique();

            // Reference data that existing rows were converted to
            builder.Entity<Genders>().HasIndex(x => x.gender_name).IsUnique();
            builder.Entity<Genders>().HasData(
                new Genders { gender_id = 1, gender_name = "Female" },
                new Genders { gender_id = 2, gender_name = "Male" },
                new Genders { gender_id = 3, gender_name = "Other" });

            builder.Entity<MediaStatuses>().HasIndex(x => x.status_name).IsUnique();
            builder.Entity<MediaStatuses>().HasData(
                new MediaStatuses { media_status_id = 1, status_name = "Released" },
                new MediaStatuses { media_status_id = 2, status_name = "Upcoming" },
                new MediaStatuses { media_status_id = 3, status_name = "In production" },
                new MediaStatuses { media_status_id = 4, status_name = "Ongoing" },
                new MediaStatuses { media_status_id = 5, status_name = "Ended" });

            // Fixed: each id is tied to code (NotificationTypes.IdOf)
            builder.Entity<NotificationTypes>().HasIndex(x => x.code).IsUnique();
            builder.Entity<NotificationTypes>().HasData(
                Trackster.Model.NotificationTypes.All.Select((code, i) =>
                    new NotificationTypes { notification_type_id = i + 1, code = code }));

            // Fixed: each id is a ReviewStatuses constant
            builder.Entity<ReviewStatuses>().HasIndex(x => x.status_name).IsUnique();
            builder.Entity<ReviewStatuses>().HasData(
                Trackster.Model.ReviewStatuses.Names.Select(s =>
                    new ReviewStatuses { review_status_id = s.Key, status_name = s.Value }));

            // Two links to Users: the author, and the admin who approved or rejected it
            builder.Entity<Reviews>()
                .HasOne(x => x.user).WithMany().HasForeignKey(x => x.user_id);
            builder.Entity<Reviews>()
                .HasOne(x => x.reviewed_by).WithMany().HasForeignKey(x => x.reviewed_by_user_id);
            // The moderation queue
            builder.Entity<Reviews>()
                .HasIndex(x => x.review_status_id);

            // Soft-deleted titles and people are left out of every query
            builder.Entity<Media>().HasQueryFilter(m => !m.is_deleted);
            builder.Entity<People>().HasQueryFilter(p => !p.is_deleted);

            // The database uses NO ACTION on every foreign key
            foreach (var foreignKey in builder.Model.GetEntityTypes().SelectMany(e => e.GetForeignKeys()))
            {
                foreignKey.DeleteBehavior = DeleteBehavior.NoAction;
            }
        }

        // Calendar dates with no time of day, which aren't moments in UTC
        private static readonly HashSet<(Type, string)> CalendarDates = new()
        {
            (typeof(Media), nameof(Trackster.Model.Media.release_date)),
            (typeof(People), nameof(Trackster.Model.People.birthday)),
            (typeof(Users), nameof(Trackster.Model.Users.birth_date)),
        };

        private static void MarkTimestampsUtc(ModelBuilder builder)
        {
            var toUtc = new Microsoft.EntityFrameworkCore.Storage.ValueConversion.ValueConverter<DateTime, DateTime>(
                v => v, v => DateTime.SpecifyKind(v, DateTimeKind.Utc));
            var nullableToUtc = new Microsoft.EntityFrameworkCore.Storage.ValueConversion.ValueConverter<DateTime?, DateTime?>(
                v => v, v => v.HasValue ? DateTime.SpecifyKind(v.Value, DateTimeKind.Utc) : v);

            foreach (var entity in builder.Model.GetEntityTypes())
            {
                foreach (var property in entity.GetProperties())
                {
                    if (CalendarDates.Contains((entity.ClrType, property.Name)))
                    {
                        continue;
                    }
                    if (property.ClrType == typeof(DateTime))
                    {
                        property.SetValueConverter(toUtc);
                    }
                    else if (property.ClrType == typeof(DateTime?))
                    {
                        property.SetValueConverter(nullableToUtc);
                    }
                }
            }
        }
    }
}   