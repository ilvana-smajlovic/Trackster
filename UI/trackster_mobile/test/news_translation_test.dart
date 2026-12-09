import 'package:flutter_test/flutter_test.dart';
import 'package:trackster_mobile/models/news.dart';

News _article({String? titleBs, String? summaryBs}) => News(
  news_id: 1,
  title: 'Sequel announced',
  summary: 'The studio confirmed it today.',
  title_bs: titleBs,
  summary_bs: summaryBs,
  url: 'https://example.com/a',
  source: 'Variety',
);

void main() {
  group('News language', () {
    test('Bosnian gets the translation when there is one', () {
      final article = _article(
        titleBs: 'Najavljen nastavak',
        summaryBs: 'Studio je to danas potvrdio.',
      );

      expect(article.titleIn('bs'), 'Najavljen nastavak');
      expect(article.summaryIn('bs'), 'Studio je to danas potvrdio.');
      expect(article.isTranslatedFor('bs'), isTrue);
    });

    test('English always gets the original', () {
      final article = _article(titleBs: 'Najavljen nastavak', summaryBs: 'x');

      expect(article.titleIn('en'), 'Sequel announced');
      expect(article.summaryIn('en'), 'The studio confirmed it today.');
      expect(article.isTranslatedFor('en'), isFalse);
    });

    test('falls back to English until the server has translated it', () {
      final article = _article();

      expect(article.titleIn('bs'), 'Sequel announced');
      expect(article.summaryIn('bs'), 'The studio confirmed it today.');
      expect(article.isTranslatedFor('bs'), isFalse);
    });

    test('reads the translations from the API', () {
      final article = News.fromJson({
        'news_id': 1,
        'title': 'Sequel announced',
        'summary': '',
        'title_bs': 'Najavljen nastavak',
        'summary_bs': '',
        'url': 'https://example.com/a',
        'source': 'Variety',
      });

      expect(article.titleIn('bs'), 'Najavljen nastavak');
    });
  });
}
