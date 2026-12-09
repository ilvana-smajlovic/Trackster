using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Primitives;
using Trackster.Model;
using Trackster.Repository;

namespace Trackster.Services
{
    public interface IAccessTokenIssuer
    {
        string Issue(Users user, int sessionId, string sessionSecret, DateTime expiresAt);
    }

    public class Sessions
    {
        public static readonly TimeSpan Lifetime = TimeSpan.FromDays(30);
        // Every request checks its session, so open sessions are kept in memory this long
        private static readonly TimeSpan CacheFor = TimeSpan.FromMinutes(1);

        private readonly TracksterContext _context;
        private readonly IAccessTokenIssuer _issuer;
        private readonly IMemoryCache _cache;

        public Sessions(TracksterContext context, IAccessTokenIssuer issuer, IMemoryCache cache)
        {
            _context = context;
            _issuer = issuer;
            _cache = cache;
        }

        private record CachedSession(int UserId, string TokenHash, DateTime ExpiresAt, Users User);

        private static string SessionKey(int sessionId) => $"session:{sessionId}";
        private static string UserKey(int userId) => $"sessions-of:{userId}";

        // Adds a session for the user to the shared DbContext; the caller saves
        public async Task<NewSession> Begin(Users user)
        {
            var now = DateTime.UtcNow;
            // Expired sessions are cleared out as new ones start
            _context.Tokens.RemoveRange(await _context.Tokens.Where(t => t.user_id == user.user_id && t.expiration < now).ToListAsync());

            var secret = Convert.ToBase64String(RandomNumberGenerator.GetBytes(32))
                .TrimEnd('=').Replace('+', '-').Replace('/', '_');
            var expiresAt = now.Add(Lifetime);
            var session = new Tokens { user_id = user.user_id, token = Hash(secret), expiration = expiresAt };
            _context.Tokens.Add(session);
            return new NewSession(session, secret, expiresAt);
        }

        public string IssueToken(Users user, NewSession session) =>
            _issuer.Issue(user, session.Row.token_id, session.Secret, session.ExpiresAt);

        // The user behind a JWT's claims, if its session is still open and the account isn't banned
        public async Task<Users?> Validate(int userId, int sessionId, string? secret)
        {
            if (string.IsNullOrEmpty(secret))
            {
                return null;
            }

            if (!_cache.TryGetValue(SessionKey(sessionId), out CachedSession? session))
            {
                var now = DateTime.UtcNow;
                var row = await _context.Tokens.AsNoTracking()
                    .Where(t => t.token_id == sessionId && t.expiration > now)
                    .Select(t => new { t.user_id, t.token, t.expiration })
                    .FirstOrDefaultAsync();
                if (row == null)
                {
                    return null;
                }
                var user = await _context.Users.AsNoTracking().Include(u => u.user_role)
                    .FirstOrDefaultAsync(u => u.user_id == row.user_id);
                if (user == null || user.status == false)
                {
                    return null;
                }

                session = new CachedSession(row.user_id, row.token, row.expiration, user);
                _cache.Set(SessionKey(sessionId), session, new MemoryCacheEntryOptions()
                    .SetAbsoluteExpiration(CacheFor)
                    .AddExpirationToken(UserChanged(row.user_id)));
            }

            return session!.UserId == userId && session.TokenHash == Hash(secret) && session.ExpiresAt > DateTime.UtcNow
                ? session.User
                : null;
        }

        // Removes a session (sign-out); the caller saves
        public async Task End(int userId, int sessionId)
        {
            _context.Tokens.RemoveRange(await _context.Tokens.Where(t => t.token_id == sessionId && t.user_id == userId).ToListAsync());
            _cache.Remove(SessionKey(sessionId));
        }

        // Removes every session of the user, e.g. after a password change; the caller saves
        public async Task EndAll(int userId)
        {
            _context.Tokens.RemoveRange(await _context.Tokens.Where(t => t.user_id == userId).ToListAsync());
            Forget(userId);
        }

        // Drops the user's cached sessions, so a ban or role change counts on the next request
        public void Forget(int userId)
        {
            if (_cache.TryGetValue(UserKey(userId), out CancellationTokenSource? changed))
            {
                _cache.Remove(UserKey(userId));
                changed!.Cancel();
                changed.Dispose();
            }
        }

        private IChangeToken UserChanged(int userId)
        {
            var changed = _cache.GetOrCreate(UserKey(userId), _ => new CancellationTokenSource())!;
            return new CancellationChangeToken(changed.Token);
        }

        // Only a hash is saved, so reading the table gives nobody a way in
        public static string Hash(string secret) =>
            Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(secret)));
    }

    // A session Begin added but that may not be saved yet
    public record NewSession(Tokens Row, string Secret, DateTime ExpiresAt);
}
