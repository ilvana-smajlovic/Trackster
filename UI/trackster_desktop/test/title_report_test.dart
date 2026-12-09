import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:trackster_desktop/models/genre.dart';
import 'package:trackster_desktop/providers/reports_provider.dart';
import 'package:trackster_desktop/reports/title_report.dart';

bool _isPdf(List<int> bytes) =>
    bytes.length > 1000 && ascii.decode(bytes.sublist(0, 5)) == '%PDF-';

TitleReportRow _row(String title, {double? rating, int reviews = 0}) =>
    TitleReportRow.fromJson({
      'media_id': title.hashCode,
      'title': title,
      'type': 'Movie',
      'release_year': 2024,
      'genres': ['Action', 'Drama'],
      'status': 'Active',
      'average_rating': rating,
      'review_count': reviews,
      'pending_review_count': 1,
      'watchlist_count': 3,
      'finished_count': 2,
      'favorite_count': 1,
    });

void main() {
  test('builds a PDF of the titles, over several pages', () async {
    final bytes = await buildTitleReport(
      [for (var i = 0; i < 80; i++) _row("Title $i", rating: 7.5, reviews: 2)],
      filter: TitleReportFilter(
        type: "movie",
        genre: Genre(genre_id: 1, genre_name: "Action"),
      ),
      generatedAt: DateTime(2026, 12, 7, 15, 0),
      generatedBy: 'admin',
    );
    expect(_isPdf(bytes), isTrue);
  });

  test('works when nothing matches', () async {
    final bytes = await buildTitleReport(
      [],
      filter: const TitleReportFilter(search: "zzz"),
      generatedAt: DateTime(2026, 12, 7),
    );
    expect(_isPdf(bytes), isTrue);
  });

  test('describes the filters and sends them to the API', () {
    const none = TitleReportFilter();
    expect(none.describe(), "All titles");
    expect(none.query, isEmpty);

    final some = TitleReportFilter(
      search: "  bad ",
      type: "tvshow",
      genre: Genre(genre_id: 6, genre_name: "Crime"),
      status: "active",
    );
    expect(
      some.describe(),
      'TV shows · Genre: Crime · Status: Active · Title contains "bad"',
    );
    expect(some.query, {
      'search': 'bad',
      'type': 'tvshow',
      'genre_id': '6',
      'status': 'active',
    });
    expect(
      some.copyWith(genre: () => null).query.containsKey('genre_id'),
      isFalse,
    );
  });

  test('overall rating weighs titles by their reviews', () {
    expect(overallRating([_row("A")]), isNull);
    expect(
      overallRating([
        _row("A", rating: 9, reviews: 3),
        _row("B", rating: 5, reviews: 1),
      ]),
      8.0,
    );
  });
}
