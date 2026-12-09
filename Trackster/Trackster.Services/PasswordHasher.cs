using System.Security.Cryptography;
using System.Text;

namespace Trackster.Services
{
    public static class PasswordHasher
    {
        private const string Scheme = "pbkdf2-sha512";

        private const int Iterations = 210_000;
        private const int SaltBytes = 16;
        private const int HashBytes = 32;

        public static string GenerateSalt()
        {
            return Convert.ToBase64String(RandomNumberGenerator.GetBytes(SaltBytes));
        }

        public static string Hash(string salt, string password)
        {
            var hash = Derive(password, Convert.FromBase64String(salt), Iterations);
            return $"{Scheme}${Iterations}${Convert.ToBase64String(hash)}";
        }

        public static bool Verify(string? salt, string? storedHash, string? password)
        {
            if (string.IsNullOrEmpty(salt) || string.IsNullOrEmpty(storedHash) || string.IsNullOrEmpty(password))
            {
                return false;
            }

            var parts = storedHash.Split('$');
            if (parts.Length == 3 && parts[0] == Scheme && int.TryParse(parts[1], out var iterations))
            {
                var expected = Convert.FromBase64String(parts[2]);
                var actual = Derive(password, Convert.FromBase64String(salt), iterations, expected.Length);
                // Constant time, so the comparison doesn't leak how much of the hash matched
                return CryptographicOperations.FixedTimeEquals(actual, expected);
            }

            return VerifyLegacy(salt, storedHash, password);
        }

        public static bool NeedsRehash(string? storedHash)
        {
            var parts = storedHash?.Split('$');
            return parts == null || parts.Length != 3 || parts[0] != Scheme ||
                !int.TryParse(parts[1], out var iterations) || iterations < Iterations;
        }

        private static byte[] Derive(string password, byte[] salt, int iterations, int length = HashBytes)
        {
            return Rfc2898DeriveBytes.Pbkdf2(Encoding.UTF8.GetBytes(password), salt, iterations,
                HashAlgorithmName.SHA512, length);
        }

        // Accounts made before PBKDF2 have salted SHA1 hashes
        private static bool VerifyLegacy(string salt, string storedHash, string password)
        {
            byte[] saltBytes = Convert.FromBase64String(salt);
            byte[] passwordBytes = Encoding.Unicode.GetBytes(password);
            byte[] salted = new byte[saltBytes.Length + passwordBytes.Length];
            Buffer.BlockCopy(saltBytes, 0, salted, 0, saltBytes.Length);
            Buffer.BlockCopy(passwordBytes, 0, salted, saltBytes.Length, passwordBytes.Length);

            byte[] actual = SHA1.HashData(salted);
            byte[] expected;
            try
            {
                expected = Convert.FromBase64String(storedHash);
            }
            catch (FormatException)
            {
                return false;
            }
            return CryptographicOperations.FixedTimeEquals(actual, expected);
        }
    }
}
