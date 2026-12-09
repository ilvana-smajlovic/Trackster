import 'package:trackster_mobile/providers/base_provider.dart'
    show imageHeaders;
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:trackster_mobile/models/news.dart';
import 'package:trackster_mobile/news_screen.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';

class NewsArticleScreen extends StatelessWidget {
  final News article;

  const NewsArticleScreen({super.key, required this.article});

  Future<void> _openFullArticle(BuildContext context) async {
    final uri = Uri.tryParse(article.url);
    final opened =
        uri != null &&
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        ).catchError((_) => false);

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.linkOpenFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = article.image_url;
    final language = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: const Color(0xFF81689D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [ProfileAvatarButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text(
            article.titleIn(language),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            [
              formatNewsDate(article.published_at),
              article.source,
            ].where((s) => s.isNotEmpty).join('   ·   '),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          // Machine translations can be off, and the full article is English
          if (article.isTranslatedFor(language)) ...[
            const SizedBox(height: 6),
            Text(
              context.l10n.machineTranslated,
              key: const Key('machine-translated'),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (image != null && image.isNotEmpty) ...[
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                image,
                headers: imageHeaders(image),
                width: double.infinity,
                fit: BoxFit.cover,
                // Leave the space empty rather than show a broken picture
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            article.summaryIn(language),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),
          InkWell(
            onTap: () => _openFullArticle(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        context.l10n.readFullArticle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.open_in_new,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    article.url,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
