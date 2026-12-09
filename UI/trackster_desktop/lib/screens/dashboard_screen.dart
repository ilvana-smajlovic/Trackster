import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/chart_colors.dart';
import 'package:trackster_desktop/providers/auth_provider.dart';
import 'package:trackster_desktop/reports/dashboard_report.dart';
import 'package:trackster_desktop/reports/save_report.dart';
import 'package:trackster_desktop/models/dashboard_stats.dart';
import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/providers/dashboard_provider.dart';
import 'package:trackster_desktop/screens/reviews_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/charts.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';
import 'package:trackster_desktop/widgets/review_widgets.dart';

const _months = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
];

String monthLabel(String yearMonth) {
  final month = int.tryParse(yearMonth.split("-").last);
  return month == null || month < 1 || month > 12
      ? yearMonth
      : _months[month - 1];
}

String _users(int n) => n == 1 ? "1 user" : "$n users";

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<DashboardProvider>().load();
    });
  }

  Future<void> _exportPdf(DashboardStats stats) async {
    setState(() => _exporting = true);
    await saveReport(
      context,
      name: "dashboard",
      build: (now) async => buildDashboardReport(
        stats,
        generatedAt: now,
        generatedBy: AuthProvider.username,
        theme: await windowsFontTheme(),
      ),
    );
    if (mounted) setState(() => _exporting = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final stats = provider.stats;

    return AdminShell(
      section: AdminSection.dashboard,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const FormTitle("Dashboard"),
                const Spacer(),
                ElevatedButton.icon(
                  key: const Key('pdf-report-button'),
                  onPressed: stats == null || _exporting
                      ? null
                      : () => _exportPdf(stats),
                  icon: _exporting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.picture_as_pdf, size: 18),
                  label: const Text("PDF report"),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: "Refresh",
                  onPressed: provider.isLoading ? null : provider.load,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (provider.loadError != null)
              ErrorBanner(message: provider.loadError!, onRetry: provider.load)
            else if (stats == null)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              )
            else
              _content(stats),
          ],
        ),
      ),
    );
  }

  Widget _content(DashboardStats stats) {
    return LayoutBuilder(
      builder: (context, box) {
        // Two charts per row where there's room, otherwise one
        final columns = box.maxWidth >= 900 ? 2 : 1;
        final cardWidth = (box.maxWidth - 16 * (columns - 1)) / columns;
        final tileWidth = (box.maxWidth - 12 * 4) / 5;

        Widget tile(Widget child) =>
            SizedBox(width: max(150.0, tileWidth), child: child);

        final charts = [
          _popularMedia(stats),
          _topGenres(stats),
          _mediaByAge(stats),
          _genders(stats),
          _reviewers(stats),
          _newUsers(stats),
        ];

        // Charts in the same row share its height, so the grid stays even
        final rows = <Widget>[
          for (var i = 0; i < charts.length; i += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (
                    var j = i;
                    j < i + columns && j < charts.length;
                    j++
                  ) ...[
                    if (j > i) const SizedBox(width: 16),
                    SizedBox(width: cardWidth, child: charts[j]),
                  ],
                ],
              ),
            ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                tile(
                  StatTile(
                    label: "Users",
                    value: "${stats.userCount}",
                    detail: "+${stats.newUsersLast30Days} in the last 30 days",
                  ),
                ),
                tile(StatTile(label: "Movies", value: "${stats.movieCount}")),
                tile(
                  StatTile(label: "TV shows", value: "${stats.tvShowCount}"),
                ),
                tile(
                  StatTile(
                    label: "Reviews",
                    value: "${stats.reviewCount}",
                    detail: stats.averageRating == null
                        ? "No ratings yet"
                        : "Average rating ${stats.averageRating!.toStringAsFixed(1)}/10",
                  ),
                ),
                tile(
                  StatTile(
                    label: "Waiting for approval",
                    value: "${stats.pendingReviewCount}",
                    detail: "Open reviews",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReviewsScreen()),
                    ),
                  ),
                ),
              ],
            ),
            for (final row in rows) ...[const SizedBox(height: 16), row],
          ],
        );
      },
    );
  }

  Widget _popularMedia(DashboardStats stats) {
    return ChartCard(
      title: "Most popular media",
      footnote: "Users who have each title on a watchlist",
      child: RankedBarChart(
        unit: "users",
        emptyMessage: "No titles on any watchlist yet",
        items: [
          for (final m in stats.popularMedia)
            RankedItem(
              m.title,
              m.userCount,
              leading: Poster(
                media: Media(picture: m.picture),
                width: 20,
                height: 30,
              ),
            ),
        ],
      ),
    );
  }

  Widget _topGenres(DashboardStats stats) {
    return ChartCard(
      title: "Top 5 watched genres",
      footnote: "Titles watched by users, counted once per user",
      child: PieChart(
        unit: "titles",
        emptyMessage: "Nothing watched yet",
        slices: [
          for (var i = 0; i < stats.topGenres.length; i++)
            PieSlice(
              stats.topGenres[i].name,
              stats.topGenres[i].titleCount,
              ChartColors.series[i % ChartColors.series.length],
            ),
        ],
      ),
    );
  }

  Widget _mediaByAge(DashboardStats stats) {
    final withAge = stats.ageGroups.fold<int>(0, (n, g) => n + g.userCount);
    return ChartCard(
      title: "Preferred media by age",
      footnote: stats.usersWithoutBirthDate == 0
          ? "Share of what each age group watched"
          : "Share of what each age group watched. ${_users(stats.usersWithoutBirthDate)} without a birth date aren't included.",
      child: withAge == 0
          ? const EmptyChart("No users have added their birth date yet")
          : GroupedBarChart(
              maxValue: 100,
              format: (v) => "${v.round()}%",
              series: [
                BarSeries("Movies", ChartColors.series[0]),
                BarSeries("TV shows", ChartColors.series[1]),
              ],
              groups: [
                for (final g in stats.ageGroups)
                  BarGroup(
                    g.ageGroup,
                    [
                      g.totalWatched == 0
                          ? 0
                          : g.moviesWatched * 100 / g.totalWatched,
                      g.totalWatched == 0
                          ? 0
                          : g.tvShowsWatched * 100 / g.totalWatched,
                    ],
                    [
                      "${g.moviesWatched} movies watched by ${_users(g.userCount)}",
                      "${g.tvShowsWatched} TV shows watched by ${_users(g.userCount)}",
                    ],
                    noDataLabel: g.userCount == 0
                        ? "No users"
                        : g.totalWatched == 0
                        ? "Nothing watched"
                        : null,
                  ),
              ],
            ),
    );
  }

  Widget _genders(DashboardStats stats) {
    return ChartCard(
      title: "User gender",
      footnote: stats.usersWithoutGender == 0
          ? null
          : "${_users(stats.usersWithoutGender)} haven't said",
      child: PieChart(
        unit: "users",
        emptyMessage: "No users have added their gender yet",
        slices: [
          for (var i = 0; i < stats.genders.length; i++)
            PieSlice(
              stats.genders[i].name,
              stats.genders[i].count,
              ChartColors.series[i % ChartColors.series.length],
            ),
        ],
      ),
    );
  }

  Widget _reviewers(DashboardStats stats) {
    return ChartCard(
      title: "Users who leave reviews",
      footnote: "At least one approved review",
      child: PieChart(
        unit: "users",
        emptyMessage: "No users yet",
        slices: [
          PieSlice("Review", stats.usersWithReviews, ChartColors.series[0]),
          PieSlice(
            "No reviews",
            stats.userCount - stats.usersWithReviews,
            ChartColors.muted,
          ),
        ],
      ),
    );
  }

  Widget _newUsers(DashboardStats stats) {
    final top = stats.newUsersByMonth.fold<int>(0, (m, c) => max(m, c.count));
    // Round the axis up to a whole number that halves evenly
    final axisMax = top <= 2 ? 2.0 : (top + top % 2).toDouble();
    return ChartCard(
      title: "New users",
      footnote: "Sign-ups in each of the last 6 months",
      child: GroupedBarChart(
        maxValue: axisMax,
        format: (v) => "${v.round()}",
        barWidth: 26,
        series: [BarSeries("New users", ChartColors.series[0])],
        groups: [
          for (final m in stats.newUsersByMonth)
            BarGroup(
              monthLabel(m.name),
              [m.count.toDouble()],
              ["${_users(m.count)} signed up"],
            ),
        ],
      ),
    );
  }
}
