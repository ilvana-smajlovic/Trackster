namespace Trackster.Services
{
    public interface ITranslator
    {
        // False when no translation service is set up, so callers can skip it
        bool IsConfigured { get; }

        // One translation per text, in the same order. Throws if the service fails.
        Task<List<string>> Translate(IReadOnlyList<string> texts, string toLanguage, CancellationToken cancellationToken = default);
    }
}
