import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/stats_screen.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  group('formatWatchTime', () {
    test('matches the "days / hours" design', () {
      expect(formatWatchTime(_en, 552 * 60), '23 days / 552 hours');
    });

    test('rounds partial hours and days down', () {
      expect(formatWatchTime(_en, 25 * 60 + 59), '1 day / 25 hours');
    });

    test('uses singular units', () {
      expect(formatWatchTime(_en, 60), '0 days / 1 hour');
    });

    test('shows minutes under an hour instead of "0 hours"', () {
      expect(formatWatchTime(_en, 45), '45 min');
    });

    test('handles no time watched', () {
      expect(formatWatchTime(_en, 0), '0 hours');
    });
  });

  group('toPercentages', () {
    test('calculates each share of the total', () {
      expect(toPercentages([38, 62]), [38, 62]);
      expect(toPercentages([1, 3]), [25, 75]);
    });

    test('rounds to one decimal place', () {
      expect(toPercentages([1, 2]), [33.3, 66.7]);
    });

    test('does not divide by zero', () {
      expect(toPercentages([0, 0]), [0, 0]);
    });
  });

  test('formatPercent drops a trailing .0', () {
    expect(formatPercent(31), '31');
    expect(formatPercent(16.5), '16.5');
  });
}
