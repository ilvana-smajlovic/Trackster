using System.Net;

namespace Trackster.Services
{
    public record NotificationContent(string Title, string Message);

    public static class NotificationTexts
    {
        private static bool IsBosnian(string? language) => language == "bs";

        public static NotificationContent NewFollower(string? language, string username)
        {
            return IsBosnian(language)
                ? new("Novi pratilac", $"{username} te sada prati.")
                : new("New follower", $"{username} started following you.");
        }

        public static NotificationContent ReviewLiked(string? language, string username, int others, string mediaTitle)
        {
            if (IsBosnian(language))
            {
                return others > 0
                    ? new("Sviđa im se tvoja recenzija", $"Tvoja recenzija za {mediaTitle} se sviđa korisniku {username} i još {others}.")
                    : new("Sviđa im se tvoja recenzija", $"Tvoja recenzija za {mediaTitle} se sviđa korisniku {username}.");
            }

            return others switch
            {
                0 => new("Your review got a like", $"{username} liked your review of {mediaTitle}."),
                1 => new("Your review got likes", $"{username} and 1 other person liked your review of {mediaTitle}."),
                _ => new("Your review got likes", $"{username} and {others} others liked your review of {mediaTitle}.")
            };
        }

        public static NotificationContent ReviewApproved(string? language, string mediaTitle)
        {
            return IsBosnian(language)
                ? new("Recenzija odobrena", $"Tvoja recenzija za {mediaTitle} je sada javna.")
                : new("Review approved", $"Your review of {mediaTitle} is now public.");
        }

        // The admin's reason is added as written, in whatever language they used
        // A rejected review is kept, visible only to its author, who can delete it and write a new one
        public static NotificationContent ReviewRejected(string? language, string mediaTitle, string reason)
        {
            if (IsBosnian(language))
            {
                return new("Recenzija odbijena",
                    $"Tvoja recenzija za {mediaTitle} nije objavljena. Razlog: {reason.Trim()}. Možeš je obrisati i napisati novu.");
            }

            return new("Review not approved",
                $"Your review of {mediaTitle} wasn't published. Reason: {reason.Trim()}. You can delete it and write a new one.");
        }
        public static NotificationContent WatchlistRelease(string? language, string mediaTitle)
        {
            return IsBosnian(language)
                ? new("Izlazi danas", $"{mediaTitle} s tvoje liste za gledanje izlazi danas.")
                : new("Out today", $"{mediaTitle} from your watchlist comes out today.");
        }

        public static NotificationContent News(string? language, int count, string latestTitle)
        {
            if (IsBosnian(language))
            {
                return new(count == 1 ? "Nova vijest" : $"Nove vijesti ({count})", latestTitle);
            }

            return new(count == 1 ? "New article" : $"{count} new articles", latestTitle);
        }

        public static NotificationContent PasswordChanged(string? language)
        {
            return IsBosnian(language)
                ? new("Lozinka promijenjena", "Lozinka tvog Trackster računa je upravo promijenjena. Ako to nisi bio/la ti, odmah se javi Trackster timu.")
                : new("Password changed", "Your Trackster password was just changed. If this wasn't you, contact the Trackster team right away.");
        }

        public static NotificationContent PasswordResetCode(string? language, string username, string code, int minutes)
        {
            return IsBosnian(language)
                ? new("Kod za novu lozinku", $"Zatražena je nova lozinka za Trackster račun {username}. Tvoj kod je: {code}\n\nU aplikaciji ga upiši na ekranu \"Nova lozinka\" i izaberi novu lozinku. Kod važi {minutes} minuta. Ako ovo nisi zatražio/la ti, zanemari ovaj email: lozinka ostaje ista.")
                : new("Your password reset code", $"A password reset was requested for the Trackster account {username}. Your code is: {code}\n\nEnter it in the app on the \"New password\" screen and choose a new password. The code is valid for {minutes} minutes. If you didn't ask for this, ignore this email: your password stays the same.");
        }

        public static string EmailFooter(string? language, bool canTurnOff)
        {
            if (!canTurnOff)
            {
                return IsBosnian(language)
                    ? "Ovaj email se uvijek šalje kako bi tvoj račun bio siguran."
                    : "This email is always sent to keep your account safe.";
            }

            return IsBosnian(language)
                ? "Ovaj email ti je poslan prema tvojim postavkama obavijesti. Možeš ih promijeniti u aplikaciji pod Postavke → Obavijesti."
                : "You got this email because of your notification settings. You can change them in the app under Settings → Notifications.";
        }

        public static string EmailHtml(NotificationContent content, string footer)
        {
            var title = WebUtility.HtmlEncode(content.Title);
            var message = WebUtility.HtmlEncode(content.Message).Replace("\n", "<br>");
            var footerHtml = WebUtility.HtmlEncode(footer);

            return $@"<!DOCTYPE html>
<html>
<body style=""margin:0;padding:24px;background:#f3eef8;font-family:Arial,Helvetica,sans-serif;"">
  <div style=""max-width:520px;margin:0 auto;background:#ffffff;border-radius:8px;overflow:hidden;"">
    <div style=""background:#81689D;color:#ffffff;padding:16px 24px;font-size:20px;font-weight:bold;"">Trackster</div>
    <div style=""padding:24px;color:#2E2A4D;"">
      <h2 style=""margin:0 0 12px;font-size:18px;"">{title}</h2>
      <p style=""margin:0;font-size:15px;line-height:1.5;"">{message}</p>
    </div>
    <div style=""padding:16px 24px;border-top:1px solid #e6dff0;color:#7a7390;font-size:12px;"">{footerHtml}</div>
  </div>
</body>
</html>";
        }
    }
}
