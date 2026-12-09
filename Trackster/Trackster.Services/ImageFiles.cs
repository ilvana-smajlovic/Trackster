using Trackster.Model;

namespace Trackster.Services
{
    // Checks an uploaded image (profile picture, poster, backdrop) before it's saved
    public static class ImageFiles
    {
        private static readonly byte[] JpegSignature = { 0xFF, 0xD8, 0xFF };
        private static readonly byte[] PngSignature = { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A };

        public static string Check(byte[] content, string? contentType, string what)
        {
            var declared = (contentType ?? "").Split(';')[0].Trim().ToLowerInvariant();
            var isJpeg = content.Take(JpegSignature.Length).SequenceEqual(JpegSignature);
            var isPng = content.Take(PngSignature.Length).SequenceEqual(PngSignature);

            if (isJpeg && declared is "image/jpeg" or "image/jpg")
            {
                return ".jpg";
            }
            if (isPng && declared == "image/png")
            {
                return ".png";
            }
            throw new UserException($"{what} must be a JPEG or PNG");
        }
    }
}
