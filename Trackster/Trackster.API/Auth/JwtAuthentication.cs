using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using Trackster.Model;
using Trackster.Services;

namespace Trackster.API.Auth
{
    public static class JwtAuthentication
    {
        public const string Issuer = "Trackster.API";
        public const string Audience = "Trackster.Apps";

        public static void AddTracksterJwt(this WebApplicationBuilder builder)
        {
            var key = new SymmetricSecurityKey(SigningKey(builder));

            builder.Services.AddSingleton<IAccessTokenIssuer>(new JwtAccessTokenIssuer(key));
            builder.Services.AddScoped<Sessions>();

            builder.Services
                .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
                .AddJwtBearer(options =>
                {
                    // Claim names stay as written ("sub", "sid"), not mapped to long URIs
                    options.MapInboundClaims = false;
                    options.TokenValidationParameters = new TokenValidationParameters
                    {
                        ValidateIssuer = true,
                        ValidIssuer = Issuer,
                        ValidateAudience = true,
                        ValidAudience = Audience,
                        ValidateIssuerSigningKey = true,
                        IssuerSigningKey = key,
                        ValidAlgorithms = new[] { SecurityAlgorithms.HmacSha256 },
                        ValidateLifetime = true,
                        ClockSkew = TimeSpan.FromMinutes(1),
                    };
                    options.Events = new JwtBearerEvents
                    {
                        OnTokenValidated = async context =>
                        {
                            var principal = context.Principal!;
                            var sessions = context.HttpContext.RequestServices.GetRequiredService<Sessions>();
                            var user = int.TryParse(principal.FindFirst(JwtRegisteredClaimNames.Sub)?.Value, out var userId)
                                && int.TryParse(principal.FindFirst(CurrentUser.SessionIdClaim)?.Value, out var sessionId)
                                ? await sessions.Validate(userId, sessionId, principal.FindFirst(JwtRegisteredClaimNames.Jti)?.Value)
                                : null;
                            if (user == null)
                            {
                                context.Fail("The session has ended or the account is banned");
                                return;
                            }

                            // The claims the rest of the API reads (see CurrentUser), from the account as it is now
                            var claims = new List<Claim>
                            {
                                new(ClaimTypes.NameIdentifier, user.username),
                                new(CurrentUser.UserIdClaim, user.user_id.ToString()),
                                new(CurrentUser.SessionIdClaim, principal.FindFirst(CurrentUser.SessionIdClaim)!.Value),
                            };
                            if (!string.IsNullOrEmpty(user.email))
                            {
                                claims.Add(new Claim(ClaimTypes.Email, user.email));
                            }
                            if (!string.IsNullOrEmpty(user.user_role?.user_role_name))
                            {
                                claims.Add(new Claim(ClaimTypes.Role, user.user_role.user_role_name));
                            }
                            context.Principal = new ClaimsPrincipal(
                                new ClaimsIdentity(claims, JwtBearerDefaults.AuthenticationScheme));
                        }
                    };
                });
        }

        private static byte[] SigningKey(WebApplicationBuilder builder)
        {
            var configured = builder.Configuration["Jwt:Key"]
                ?? throw new InvalidOperationException("Jwt:Key isn't set");
            byte[] key;
            try
            {
                key = Convert.FromBase64String(configured.Trim());
            }
            catch (FormatException)
            {
                throw new InvalidOperationException("Jwt:Key must be base64-encoded");
            }
            if (key.Length < 32)
            {
                throw new InvalidOperationException("Jwt:Key must be at least 32 bytes (44 base64 characters)");
            }
            return key;
        }
    }

    public class JwtAccessTokenIssuer : IAccessTokenIssuer
    {
        private readonly SigningCredentials _credentials;

        public JwtAccessTokenIssuer(SymmetricSecurityKey key)
        {
            _credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);
        }

        public string Issue(Users user, int sessionId, string sessionSecret, DateTime expiresAt)
        {
            var claims = new List<Claim>
            {
                new(JwtRegisteredClaimNames.Sub, user.user_id.ToString()),
                new(JwtRegisteredClaimNames.UniqueName, user.username),
                new(JwtRegisteredClaimNames.Jti, sessionSecret),
                new(CurrentUser.SessionIdClaim, sessionId.ToString()),
            };
            if (!string.IsNullOrEmpty(user.user_role?.user_role_name))
            {
                claims.Add(new Claim("role", user.user_role.user_role_name));
            }

            var token = new JwtSecurityToken(
                issuer: JwtAuthentication.Issuer,
                audience: JwtAuthentication.Audience,
                claims: claims,
                notBefore: DateTime.UtcNow,
                expires: expiresAt,
                signingCredentials: _credentials);
            return new JwtSecurityTokenHandler().WriteToken(token);
        }
    }
}
