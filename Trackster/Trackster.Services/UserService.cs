using System.Security.Cryptography;
using System.Text.RegularExpressions;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Trackster.Model;
using Trackster.Model.Messages;
using Trackster.Model.Requests;
using Trackster.Model.SearchObjects;
using Trackster.Repository;

namespace Trackster.Services
{
    public class UserService : BaseCRUDService<Users, UserSearchObject, UserInsertRequest, UserUpdateRequest>, IUserService
    {
        public const string ProfilePicturesFolder = "profile_pictures";

        private const int MaxBioLength = 150;
        private const int MaxEmailLength = 254;
        private const int MinPasswordLength = 8;
        private const int MaxPictureBytes = 5 * 1024 * 1024;

        private static readonly Regex UsernameFormat = new Regex(@"^[A-Za-z0-9._-]{3,30}$");
        private static readonly Regex EmailFormat = new Regex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$");

        private const string GeneratedPasswordChars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";
        private const int GeneratedPasswordLength = 12;

        // Anyone can ask for a reset code without logging in
        private static readonly TimeSpan ResetCooldown = TimeSpan.FromMinutes(1);
        // Reset codes are 6 digits, so they're short-lived and stop working after a few wrong tries
        private const int ResetCodeLength = 6;
        private const int MaxResetAttempts = 5;
        private static readonly TimeSpan ResetCodeLifetime = TimeSpan.FromMinutes(15);

        private readonly ILogger<UserService> _logger;
        private readonly INotificationSender _notificationSender;
        private readonly IEmailQueue _emailQueue;
        private readonly IGoogleTokenValidator _googleTokenValidator;
        private readonly Sessions _sessions;
        private readonly ICurrentUser _currentUser;

        public UserService(TracksterContext context, IMapper mapper, ILogger<UserService> logger, INotificationSender notificationSender, IEmailQueue emailQueue, IGoogleTokenValidator googleTokenValidator, Sessions sessions, ICurrentUser currentUser) : base(context, mapper)
        {
            _currentUser = currentUser;
            _logger = logger;
            _sessions = sessions;
            _googleTokenValidator = googleTokenValidator;
            _notificationSender = notificationSender;
            _emailQueue = emailQueue;
        }

        public override IQueryable<Users> AddFilter(UserSearchObject search, IQueryable<Users> query)
        {
            query = query.Include(u => u.user_role).Include(u => u.gender);
            if (!string.IsNullOrWhiteSpace(search?.username))
            {
                query = query.Where(x => x.username.StartsWith(search.username));
            }
            if (!string.IsNullOrWhiteSpace(search?.email))
            {
                query = query.Where(x => x.email.StartsWith(search.email));
            }
            if (!string.IsNullOrWhiteSpace(search?.search))
            {
                var term = search.search.Trim();
                query = query.Where(x => x.username.Contains(term) || x.email.Contains(term));
            }
            return query.OrderBy(x => x.username).ThenBy(x => x.user_id);
        }

        public override async Task BeforeInsert(UserInsertRequest request, Users entity)
        {
            if (request.password != request.password_repeat)
            {
                throw new UserException("Passwords don't match");
            }
            SetPassword(entity, request.password);
            await base.BeforeInsert(request, entity);
        }

        public override async Task<Users> GetById(int id)
        {
            _currentUser.RequireSelfOrAdmin(id);
            return await Context.Users
                .Include(u => u.user_role).Include(u => u.gender)
                .FirstOrDefaultAsync(m => m.user_id == id)
                ?? throw new NotFoundException("User not found");
        }

        // Deleting an account deletes what belongs to it, children before parents
        public override async Task<Users> Delete(int id)
        {
            var user = await Context.Users.Include(u => u.user_role).FirstOrDefaultAsync(u => u.user_id == id)
                ?? throw new NotFoundException("User not found");

            if (user.user_role?.user_role_name == Roles.Admin
                && !await Context.Users.AnyAsync(u => u.user_id != id && u.user_role.user_role_name == Roles.Admin))
            {
                throw new UserException("This is the only admin account, so it can't be deleted");
            }

            await using var transaction = await Context.Database.BeginTransactionAsync();

            var reviewIds = Context.Reviews.Where(r => r.user_id == id).Select(r => r.review_id);
            await Context.ReviewReactions.Where(x => x.user_id == id || reviewIds.Contains(x.review_id)).ExecuteDeleteAsync();
            await Context.Reviews.Where(r => r.user_id == id).ExecuteDeleteAsync();
            // Reviews this admin moderated stay, without the link to them
            await Context.Reviews.Where(r => r.reviewed_by_user_id == id)
                .ExecuteUpdateAsync(s => s.SetProperty(r => r.reviewed_by_user_id, (int?)null));
            await Context.UserFolllow.Where(f => f.follower_id == id || f.followed_user_id == id).ExecuteDeleteAsync();
            await Context.UserFavorites.Where(f => f.user_id == id).ExecuteDeleteAsync();
            await Context.WatchlistMovie.Where(w => w.user_id == id).ExecuteDeleteAsync();
            await Context.WatchlistTVShow.Where(w => w.user_id == id).ExecuteDeleteAsync();
            await Context.MediaStatistics.Where(s => s.user_id == id).ExecuteDeleteAsync();
            foreach (var preference in await Context.UserPreferences.Include(p => p.preferred_genres).Where(p => p.user_id == id).ToListAsync())
            {
                preference.preferred_genres.Clear();
                Context.UserPreferences.Remove(preference);
            }
            await Context.SaveChangesAsync();
            // Notifications about this user (as the new follower) go too
            await Context.Notifications.Where(n => n.user_id == id || n.from_user_id == id).ExecuteDeleteAsync();
            await Context.NotificationSettings.Where(s => s.user_id == id).ExecuteDeleteAsync();
            await Context.DeviceTokens.Where(t => t.user_id == id).ExecuteDeleteAsync();
            await Context.Tokens.Where(t => t.user_id == id).ExecuteDeleteAsync();
            await Context.PasswordResetCodes.Where(c => c.user_id == id).ExecuteDeleteAsync();
            Context.Users.Remove(user);
            await Context.SaveChangesAsync();

            await transaction.CommitAsync();
            _sessions.Forget(id);
            return user;
        }

        private static void SetPassword(Users user, string password)
        {
            user.password_salt = PasswordHasher.GenerateSalt();
            user.password_hash = PasswordHasher.Hash(user.password_salt, password);
        }

        public async Task<Users> GetMe(int userId)
        {
            return await Context.Users.Include(x => x.user_role).Include(x => x.gender).FirstOrDefaultAsync(x => x.user_id == userId)
                ?? throw new NotFoundException("User not found");
        }

        public async Task<Users> Register(RegisterRequest request)
        {
            var username = request?.username?.Trim() ?? "";
            var email = request?.email?.Trim() ?? "";

            if (!UsernameFormat.IsMatch(username))
            {
                throw new UserException("Username must be 3-30 letters, numbers, dots, dashes or underscores");
            }
            if (email.Length > MaxEmailLength || !EmailFormat.IsMatch(email))
            {
                throw new UserException("Enter an email address in the format name@example.com");
            }
            if (request!.password == null || request.password.Length < MinPasswordLength)
            {
                throw new UserException($"Password must be at least {MinPasswordLength} characters");
            }
            if (request.password != request.password_repeat)
            {
                throw new UserException("Passwords don't match");
            }
            if (await Context.Users.AnyAsync(u => u.username.ToLower() == username.ToLower()))
            {
                throw new UserException("Username is already taken");
            }
            if (await Context.Users.AnyAsync(u => u.email.ToLower() == email.ToLower()))
            {
                throw new UserException("Email is already in use");
            }

            var user = await NewUser(username, email, request.password);
            Context.Users.Add(user);
            await Context.SaveChangesAsync();

            _logger.LogInformation("New account signed up: {User}", user.user_id);
            return await GetMe(user.user_id);
        }

        // Signs in with Google, making an account the first time
        public async Task<SessionLogin> GoogleLogin(GoogleLoginRequest request)
        {
            var account = await _googleTokenValidator.Validate(request?.id_token ?? "");

            var email = account.Email.Trim();
            var user = await Context.Users.FirstOrDefaultAsync(u => u.email.ToLower() == email.ToLower());
            var isNew = user == null;

            // A new account is saved before its session (which needs its id);
            // both are one transaction, so a failed login leaves no half account
            await using var transaction = await Context.Database.BeginTransactionAsync();
            if (user == null)
            {
                // Nobody knows this password
                user = await NewUser(await UniqueUsername(account), email, GeneratePassword() + GeneratePassword());
                if (!string.IsNullOrWhiteSpace(account.Picture))
                {
                    user.profile_picture = account.Picture;
                }
                Context.Users.Add(user);
                await Context.SaveChangesAsync();
                _logger.LogInformation("New account signed up with Google: {User}", user.user_id);
            }

            if (user.status == false)
            {
                throw new UserException("This account has been banned");
            }

            var login = await StartSession(user.user_id, isNew);
            await transaction.CommitAsync();
            return login;
        }

        public async Task<SessionLogin> SessionLogin(string username, string password)
        {
            // Checking an old-style password saves its new hash
            await using var transaction = await Context.Database.BeginTransactionAsync();
            var user = await Context.Users.FirstOrDefaultAsync(x => x.username == username);
            if (user == null || !await IsCurrentPassword(user, password))
            {
                throw new UserException("Invalid username or password");
            }
            if (user.status == false)
            {
                throw new UserException("This account has been banned");
            }

            var login = await StartSession(user.user_id, isNewUser: false);
            await transaction.CommitAsync();
            return login;
        }

        private async Task<SessionLogin> StartSession(int userId, bool isNewUser)
        {
            var user = await Context.Users.Include(x => x.user_role).FirstAsync(x => x.user_id == userId);
            var session = await _sessions.Begin(user);
            await Context.SaveChangesAsync();
            return new SessionLogin
            {
                user = user,
                access_token = _sessions.IssueToken(user, session),
                expires_at = session.ExpiresAt,
                is_new_user = isNewUser
            };
        }

        public async Task EndSession(int userId, int sessionId)
        {
            await _sessions.End(userId, sessionId);
            await Context.SaveChangesAsync();
        }

        private async Task<Users> NewUser(string username, string email, string password)
        {
            var salt = PasswordHasher.GenerateSalt();
            return new Users
            {
                username = username,
                email = email,
                password_salt = salt,
                password_hash = PasswordHasher.Hash(salt, password),
                profile_picture = null,
                bio = null,
                created_at = DateTime.UtcNow,
                status = true,
                user_role_id = await Context.UserRoles.Where(r => r.user_role_name == Roles.Regular)
                    .Select(r => (int?)r.user_role_id).FirstOrDefaultAsync()
                    ?? throw new UserException("The Regular user role is missing; an admin needs to restore it")
            };
        }

        private async Task<string> UniqueUsername(GoogleAccount account)
        {
            static string Clean(string? value) =>
                Regex.Replace(value ?? "", @"[^A-Za-z0-9._-]", "").Trim('.', '-', '_');

            var start = Clean(account.Email.Split('@')[0]);
            if (start.Length < 3)
            {
                start = Clean(account.Name?.Replace(' ', '.'));
            }
            if (start.Length < 3)
            {
                start = "user";
            }
            start = start.Length > 26 ? start[..26] : start;

            // Every taken name with this start, in one query
            var lowered = start.ToLower();
            var taken = (await Context.Users.Where(u => u.username.ToLower().StartsWith(lowered))
                .Select(u => u.username.ToLower()).ToListAsync()).ToHashSet();

            var username = start;
            for (int i = 2; taken.Contains(username.ToLower()); i++)
            {
                username = $"{start}{i}";
            }
            return username;
        }

        public async Task<Users> UpdateMyProfile(string? username, UserProfileUpdateRequest request)
        {
            var user = await GetLoggedInUser(username);

            var newUsername = request.username?.Trim() ?? "";
            var newEmail = request.email?.Trim() ?? "";
            var newBio = request.bio?.Trim() ?? "";

            // Only checked when changed, so older accounts can still edit their other fields
            if (newUsername != user.username)
            {
                if (!UsernameFormat.IsMatch(newUsername))
                {
                    throw new UserException("Username must be 3-30 letters, numbers, dots, dashes or underscores");
                }
                if (await Context.Users.AnyAsync(u => u.user_id != user.user_id && u.username.ToLower() == newUsername.ToLower()))
                {
                    throw new UserException("Username is already taken");
                }
            }

            if (newEmail != user.email)
            {
                if (newEmail.Length > MaxEmailLength || !EmailFormat.IsMatch(newEmail))
                {
                    throw new UserException("Enter an email address in the format name@example.com");
                }
                if (await Context.Users.AnyAsync(u => u.user_id != user.user_id && u.email.ToLower() == newEmail.ToLower()))
                {
                    throw new UserException("Email is already in use");
                }
            }

            if (newBio.Length > MaxBioLength)
            {
                throw new UserException($"Status can be at most {MaxBioLength} characters");
            }

            if (request.gender_id != null && !await Context.Genders.AnyAsync(g => g.gender_id == request.gender_id))
            {
                throw new UserException("Gender not found");
            }

            user.username = newUsername;
            user.email = newEmail;
            user.bio = newBio.Length == 0 ? null : newBio;
            // Both optional: the app always sends what the user has, so null clears
            user.birth_date = request.birth_date?.Date;
            user.gender_id = request.gender_id;
            await Context.SaveChangesAsync();
            await Context.Entry(user).Reference(u => u.gender).LoadAsync();
            // The username is in the claims of every open session
            _sessions.Forget(user.user_id);

            return user;
        }

        public async Task<Users> ChangeMyPassword(string? username, ChangePasswordRequest request)
        {
            var user = await GetLoggedInUser(username);

            if (!await IsCurrentPassword(user, request.current_password))
            {
                throw new UserException("Current password is incorrect");
            }
            if (request.password != request.password_repeat)
            {
                throw new UserException("Passwords don't match");
            }
            if (request.password == null || request.password.Length < MinPasswordLength)
            {
                throw new UserException($"Password must be at least {MinPasswordLength} characters");
            }

            SetPassword(user, request.password);
            await _sessions.EndAll(user.user_id);

            // Always emailed, whatever the user's settings, in case it wasn't them
            await _notificationSender.Notify(new[] { user.user_id }, NotificationTypes.PasswordChanged,
                language => NotificationTexts.PasswordChanged(language));
            // The new password, the ended sessions and the notification are saved together
            await Context.SaveChangesAsync();

            return user;
        }

        // First step of "Forgot password": emails a reset code
        public async Task ForgotPassword(ForgotPasswordRequest request)
        {
            var user = await FindByUsernameOrEmail(request?.username_or_email);
            if (user == null)
            {
                _logger.LogInformation("Password reset asked for an unknown account");
                return;
            }

            // Handed to the mailer without waiting: whether it was sent would tell a stranger the account exists
            await SendResetCode(user, waitForEmail: false);
        }

        public async Task ResetPassword(ResetPasswordRequest request)
        {
            if (request?.password != request?.password_repeat)
            {
                throw new UserException("Passwords don't match");
            }
            if (request?.password == null || request.password.Length < MinPasswordLength)
            {
                throw new UserException($"Password must be at least {MinPasswordLength} characters");
            }

            const string invalid = "The code is wrong or has expired";
            var code = new string((request.code ?? "").Where(char.IsDigit).ToArray());
            var user = await FindByUsernameOrEmail(request.username_or_email);
            if (user == null || code.Length != ResetCodeLength)
            {
                throw new UserException(invalid);
            }

            var now = DateTime.UtcNow;
            var reset = await Context.PasswordResetCodes
                .Where(c => c.user_id == user.user_id)
                .OrderByDescending(c => c.created_at)
                .FirstOrDefaultAsync();
            if (reset == null || reset.expires_at <= now || reset.failed_attempts >= MaxResetAttempts)
            {
                throw new UserException(invalid);
            }

            if (!PasswordHasher.Verify(reset.code_salt, reset.code_hash, code))
            {
                reset.failed_attempts++;
                await Context.SaveChangesAsync();
                _logger.LogInformation("Wrong reset code for user {User} ({Attempts} of {Max})",
                    user.user_id, reset.failed_attempts, MaxResetAttempts);
                throw new UserException(reset.failed_attempts >= MaxResetAttempts
                    ? "Too many wrong codes. Ask for a new one."
                    : invalid);
            }

            SetPassword(user, request.password);
            await _sessions.EndAll(user.user_id);
            // A code works once
            Context.PasswordResetCodes.RemoveRange(await Context.PasswordResetCodes.Where(c => c.user_id == user.user_id).ToListAsync());

            // Always emailed, whatever the user's settings, in case it wasn't them
            await _notificationSender.Notify(new[] { user.user_id }, NotificationTypes.PasswordChanged,
                language => NotificationTexts.PasswordChanged(language));
            // The new password, the used code and the notification are saved together
            await Context.SaveChangesAsync();
            _logger.LogInformation("User {User} reset their password with an emailed code", user.user_id);
        }

        private async Task<Users?> FindByUsernameOrEmail(string? value)
        {
            value = value?.Trim();
            if (string.IsNullOrEmpty(value))
            {
                throw new UserException("Enter your username or email");
            }

            var lowered = value.ToLower();
            return await Context.Users.FirstOrDefaultAsync(x => x.username == value)
                ?? await Context.Users.FirstOrDefaultAsync(x => x.email.ToLower() == lowered);
        }

        public async Task VerifyMyPassword(string? username, VerifyPasswordRequest request)
        {
            var user = await GetLoggedInUser(username);
            if (!await IsCurrentPassword(user, request?.current_password))
            {
                throw new UserException("Current password is incorrect");
            }
        }

        private async Task<bool> IsCurrentPassword(Users user, string? password)
        {
            if (!PasswordHasher.Verify(user.password_salt, user.password_hash, password))
            {
                return false;
            }

            // Accounts from before PBKDF2 get a PBKDF2 hash now that the password is known
            if (PasswordHasher.NeedsRehash(user.password_hash))
            {
                SetPassword(user, password!);
                await Context.SaveChangesAsync();
                _logger.LogInformation("Upgraded the password hash of user {User}", user.user_id);
            }
            return true;
        }

        public async Task SendResetCode(int userId)
        {
            var user = await GetUserById(userId);
            if (string.IsNullOrWhiteSpace(user.email))
            {
                throw new UserException("This user has no email to send a code to");
            }
            switch (await SendResetCode(user, waitForEmail: true))
            {
                case ResetResult.TooSoon:
                    throw new UserException("A code was sent moments ago, try again in a minute");
                case ResetResult.EmailFailed:
                    throw new UserException("The email couldn't be sent. Check that RabbitMQ and the mailer are running.");
            }
        }

        // Admin: banned users can't log in until unbanned
        public async Task<Users> SetBanned(int userId, bool banned, string? adminUsername)
        {
            var user = await GetUserById(userId);
            if (banned && user.username == adminUsername)
            {
                throw new UserException("You can't ban your own account");
            }

            user.status = !banned;
            await Context.SaveChangesAsync();
            // Their open sessions are checked again on the next request
            _sessions.Forget(user.user_id);
            return user;
        }

        private async Task<Users> GetUserById(int userId)
        {
            return await Context.Users.FirstOrDefaultAsync(x => x.user_id == userId)
                ?? throw new NotFoundException("User not found");
        }

        private enum ResetResult { Sent, NoEmail, TooSoon, EmailFailed }

        private async Task<ResetResult> SendResetCode(Users user, bool waitForEmail)
        {
            if (string.IsNullOrWhiteSpace(user.email))
            {
                _logger.LogWarning("Can't send a reset code to user {User}, who has no email", user.user_id);
                return ResetResult.NoEmail;
            }

            var now = DateTime.UtcNow;
            var earlier = await Context.PasswordResetCodes.Where(c => c.user_id == user.user_id).ToListAsync();
            if (earlier.Any(c => now - c.created_at < ResetCooldown))
            {
                _logger.LogInformation("Skipped a reset code for user {User}, who got one moments ago", user.user_id);
                return ResetResult.TooSoon;
            }

            var code = RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");
            var salt = PasswordHasher.GenerateSalt();
            Context.PasswordResetCodes.RemoveRange(earlier);
            var saved = new PasswordResetCodes
            {
                user_id = user.user_id,
                code_salt = salt,
                code_hash = PasswordHasher.Hash(salt, code),
                created_at = now,
                expires_at = now + ResetCodeLifetime,
            };
            Context.PasswordResetCodes.Add(saved);
            await Context.SaveChangesAsync();

            // Emailed directly rather than through the notification sender
            var text = NotificationTexts.PasswordResetCode(user.language, user.username, code,
                (int)ResetCodeLifetime.TotalMinutes);
            var footer = NotificationTexts.EmailFooter(user.language, canTurnOff: false);
            var email = new EmailMessage
            {
                to = user.email,
                subject = $"Trackster: {text.Title}",
                text_body = $"{text.Message}\n\n{footer}",
                html_body = NotificationTexts.EmailHtml(text, footer)
            };

            if (!waitForEmail)
            {
                _emailQueue.Enqueue(email);
                return ResetResult.Sent;
            }

            if (!await _emailQueue.SendNow(email))
            {
                // Nobody has the code, so it can be asked for again straight away
                Context.PasswordResetCodes.Remove(saved);
                await Context.SaveChangesAsync();
                _logger.LogWarning("Reset code for user {User} not sent", user.user_id);
                return ResetResult.EmailFailed;
            }
            return ResetResult.Sent;
        }

        private static string GeneratePassword()
        {
            var chars = new char[GeneratedPasswordLength];
            for (int i = 0; i < chars.Length; i++)
            {
                chars[i] = GeneratedPasswordChars[RandomNumberGenerator.GetInt32(GeneratedPasswordChars.Length)];
            }
            return new string(chars);
        }

        public async Task<Users> UpdateMyPicture(string? username, byte[] content, string? contentType, string picturesDirectory)
        {
            var user = await GetLoggedInUser(username);

            if (content.Length > MaxPictureBytes)
            {
                throw new UserException("Picture is too large");
            }

            var extension = ImageFiles.Check(content, contentType, "Picture");

            var fileName = $"{Guid.NewGuid():N}{extension}";
            Directory.CreateDirectory(picturesDirectory);
            await File.WriteAllBytesAsync(Path.Combine(picturesDirectory, fileName), content);

            var previousPicture = user.profile_picture;
            user.profile_picture = $"/{ProfilePicturesFolder}/{fileName}";
            await Context.SaveChangesAsync();

            DeleteUploadedPicture(previousPicture, picturesDirectory);

            return user;
        }

        private async Task<Users> GetLoggedInUser(string? username)
        {
            return await Context.Users.FirstOrDefaultAsync(x => x.username == username)
                ?? throw new NotFoundException("User not found");
        }

        // Older pictures can be links to other sites, and those aren't ours to delete
        private void DeleteUploadedPicture(string? picture, string picturesDirectory)
        {
            if (string.IsNullOrEmpty(picture) || !picture.StartsWith($"/{ProfilePicturesFolder}/"))
            {
                return;
            }

            try
            {
                File.Delete(Path.Combine(picturesDirectory, Path.GetFileName(picture)));
            }
            catch (IOException e)
            {
                _logger.LogWarning(e, "Could not delete old profile picture {Picture}", picture);
            }
        }
    }
}
