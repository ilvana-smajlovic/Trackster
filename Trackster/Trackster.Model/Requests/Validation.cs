using System.ComponentModel.DataAnnotations;

namespace Trackster.Model.Requests
{
    public class HttpUrlAttribute : ValidationAttribute
    {
        public HttpUrlAttribute() : base("{0} must be a link starting with http:// or https://") { }

        public override bool IsValid(object? value)
        {
            var text = (value as string)?.Trim();
            if (string.IsNullOrEmpty(text)) return true;
            return Uri.TryCreate(text, UriKind.Absolute, out var uri)
                && (uri.Scheme == Uri.UriSchemeHttp || uri.Scheme == Uri.UriSchemeHttps);
        }
    }

    public class DateBetweenAttribute : ValidationAttribute
    {
        private readonly int _firstYear;
        private readonly int _yearsAhead;

        public DateBetweenAttribute(int firstYear, int yearsAhead)
            : base("{0} must be between {1} and {2}")
        {
            _firstYear = firstYear;
            _yearsAhead = yearsAhead;
        }

        private DateTime Latest => DateTime.UtcNow.Date.AddYears(_yearsAhead).AddDays(_yearsAhead == 0 ? 1 : 0);

        public override string FormatErrorMessage(string name) =>
            string.Format(ErrorMessageString, name, _firstYear, _yearsAhead == 0 ? "today" : Latest.Year.ToString());

        public override bool IsValid(object? value)
        {
            if (value is not DateTime date) return true;
            return date >= new DateTime(_firstYear, 1, 1) && date <= Latest;
        }
    }
}
