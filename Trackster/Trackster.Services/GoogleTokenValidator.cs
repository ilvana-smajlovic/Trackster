using Google.Apis.Auth;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Trackster.Model;

namespace Trackster.Services
{
    public record GoogleAccount(string Subject, string Email, string? Name, string? Picture);

    public interface IGoogleTokenValidator
    {
        // Throws a UserException when the token isn't a valid Google sign-in for this app
        Task<GoogleAccount> Validate(string idToken);
    }

    public class GoogleTokenValidator : IGoogleTokenValidator
    {
        private readonly string[] _clientIds;
        private readonly ILogger<GoogleTokenValidator> _logger;

        public GoogleTokenValidator(IConfiguration configuration, ILogger<GoogleTokenValidator> logger)
        {
            _clientIds = configuration.GetSection("Google:ClientIds").GetChildren()
                .Select(x => x.Value?.Trim())
                .Where(x => !string.IsNullOrEmpty(x))
                .Select(x => x!)
                .ToArray();
            _logger = logger;
        }

        public async Task<GoogleAccount> Validate(string idToken)
        {
            if (_clientIds.Length == 0)
            {
                _logger.LogWarning("Google sign-in was tried but Google:ClientIds isn't set");
                throw new UserException("Google sign-in isn't set up on the server");
            }
            if (string.IsNullOrWhiteSpace(idToken))
            {
                throw new UserException("Google sign-in failed");
            }

            GoogleJsonWebSignature.Payload payload;
            try
            {
                payload = await GoogleJsonWebSignature.ValidateAsync(idToken,
                    new GoogleJsonWebSignature.ValidationSettings { Audience = _clientIds });
            }
            catch (InvalidJwtException e)
            {
                _logger.LogInformation("Rejected a Google ID token: {Reason}", e.Message);
                throw new UserException("Google sign-in failed");
            }

            // Accounts are matched by email, so it has to be one Google has confirmed
            if (string.IsNullOrWhiteSpace(payload.Email) || !payload.EmailVerified)
            {
                throw new UserException("Your Google account's email isn't verified");
            }

            return new GoogleAccount(payload.Subject, payload.Email, payload.Name, payload.Picture);
        }
    }
}
