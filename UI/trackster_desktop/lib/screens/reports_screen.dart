import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/genre.dart';
import 'package:trackster_desktop/providers/auth_provider.dart';
import 'package:trackster_desktop/providers/dashboard_provider.dart';
import 'package:trackster_desktop/providers/reports_provider.dart';
import 'package:trackster_desktop/reports/dashboard_report.dart';
import 'package:trackster_desktop/reports/save_report.dart';
import 'package:trackster_desktop/reports/title_report.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _savingTitles = false;
  bool _savingDashboard = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<ReportsProvider>().start();
    });
  }

  Future<void> _saveTitles(ReportsProvider provider) async {
    setState(() => _savingTitles = true);
    final rows = provider.rows;
    final filter = provider.filter;
    await saveReport(
      context,
      name: "titles",
      build: (now) async => buildTitleReport(
        rows,
        filter: filter,
        generatedAt: now,
        generatedBy: AuthProvider.username,
        theme: await windowsFontTheme(),
      ),
    );
    if (mounted) setState(() => _savingTitles = false);
  }

  // Always with fresh numbers, so it matches the dashboard right now
  Future<void> _saveDashboard() async {
    final dashboard = context.read<DashboardProvider>();
    setState(() => _savingDashboard = true);
    await dashboard.load();
    if (!mounted) return;
    final stats = dashboard.stats;
    if (dashboard.loadError != null || stats == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(dashboard.loadError ?? "Couldn't load the dashboard"),
        ),
      );
    } else {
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
    }
    if (mounted) setState(() => _savingDashboard = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportsProvider>();

    return AdminShell(
      section: AdminSection.reports,
      searchHint: "Search titles in the report",
      onSearch: provider.search,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FormTitle("Reports"),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ReportCard(
                    key: const Key('titles-report-card'),
                    icon: Icons.movie_outlined,
                    title: "Titles report",
                    description:
                        "Every title's rating, reviews, watchlists and favorites. "
                        "Narrow it with the search bar and the filters below; "
                        "the PDF has what the preview shows.",
                    busy: _savingTitles,
                    onDownload: provider.isLoading || provider.loadError != null
                        ? null
                        : () => _saveTitles(provider),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ReportCard(
                    key: const Key('dashboard-report-card'),
                    icon: Icons.bar_chart,
                    title: "Dashboard report",
                    description:
                        "App-wide statistics: most popular titles, top genres, "
                        "what each age group watches, gender, reviewers and "
                        "sign-ups over the last 6 months.",
                    busy: _savingDashboard,
                    onDownload: _saveDashboard,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _filters(provider),
            const SizedBox(height: 12),
            Expanded(child: _preview(provider)),
          ],
        ),
      ),
    );
  }

  Widget _filters(ReportsProvider provider) {
    final filter = provider.filter;
    final hasFilters =
        filter.type != null || filter.genre != null || filter.status != null;

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _FilterDropdown<String>(
          key: const Key('report-type'),
          label: "Type",
          value: filter.type,
          options: TitleReportFilter.types,
          onChanged: (v) => provider.setFilter(filter.copyWith(type: () => v)),
        ),
        _FilterDropdown<Genre>(
          key: const Key('report-genre'),
          label: "Genre",
          value: filter.genre,
          options: {for (final g in provider.genres) g: g.genre_name ?? ""},
          onChanged: (v) => provider.setFilter(filter.copyWith(genre: () => v)),
        ),
        _FilterDropdown<String>(
          key: const Key('report-status'),
          label: "Status",
          value: filter.status,
          options: TitleReportFilter.statuses,
          onChanged: (v) =>
              provider.setFilter(filter.copyWith(status: () => v)),
        ),
        if (hasFilters)
          TextButton.icon(
            onPressed: () =>
                provider.setFilter(TitleReportFilter(search: filter.search)),
            icon: const Icon(Icons.clear, size: 16, color: Colors.white),
            label: const Text(
              "Clear filters",
              style: TextStyle(color: Colors.white),
            ),
          ),
      ],
    );
  }

  Widget _preview(ReportsProvider provider) {
    if (provider.loadError != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: ErrorBanner(
          message: provider.loadError!,
          onRetry: provider.load,
        ),
      );
    }
    if (provider.isLoading && provider.rows.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    final rows = provider.rows;
    if (rows.isEmpty) {
      return const Text(
        "No titles match these filters",
        style: TextStyle(color: Colors.white70),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        children: [
          const _PreviewRow(
            header: true,
            cells: [
              "Title",
              "Type",
              "Year",
              "Genres",
              "Status",
              "Rating",
              "Reviews",
              "Watchlists",
              "Favorites",
            ],
          ),
          if (provider.isLoading)
            const LinearProgressIndicator(minHeight: 2, color: Colors.white),
          Expanded(
            child: ListView.separated(
              itemCount: rows.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: AppColors.cardDivider),
              itemBuilder: (_, i) {
                final r = rows[i];
                return _PreviewRow(
                  cells: [
                    r.title,
                    r.type,
                    "${r.releaseYear}",
                    r.genres.join(", "),
                    r.status,
                    rating(r.averageRating),
                    r.pendingReviewCount == 0
                        ? "${r.reviewCount}"
                        : "${r.reviewCount} (+${r.pendingReviewCount} pending)",
                    r.finishedCount == 0
                        ? "${r.watchlistCount}"
                        : "${r.watchlistCount} (${r.finishedCount} finished)",
                    "${r.favoriteCount}",
                  ],
                );
              },
            ),
          ),
          Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              "${rows.length} ${rows.length == 1 ? "title" : "titles"} · "
              "${provider.filter.describe()}",
              style: const TextStyle(color: AppColors.label, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool busy;
  final VoidCallback? onDownload;

  const _ReportCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.busy,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.label, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.label,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: AppColors.label, fontSize: 12),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: busy ? null : onDownload,
                  icon: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.picture_as_pdf, size: 18),
                  label: const Text("Download PDF"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// A dropdown with "All" first, which clears the filter
class _FilterDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  const _FilterDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FormLabel(label, width: 70),
        const SizedBox(width: 8),
        SizedBox(
          width: 160,
          child: DropdownButtonFormField<T?>(
            initialValue: options.containsKey(value) ? value : null,
            isDense: true,
            isExpanded: true,
            dropdownColor: AppColors.topBar,
            style: formInputText,
            iconEnabledColor: Colors.white,
            decoration: formInput(null),
            items: [
              const DropdownMenuItem(value: null, child: Text("All")),
              for (final entry in options.entries)
                DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final List<String> cells;
  final bool header;

  const _PreviewRow({required this.cells, this.header = false});

  static const _flex = [4, 2, 1, 4, 2, 1, 3, 3, 2];

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: AppColors.label,
      fontSize: 13,
      fontWeight: header ? FontWeight.bold : FontWeight.normal,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: header
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.label, width: 1.2),
              ),
            )
          : null,
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: _flex[i],
              child: Text(
                cells[i],
                overflow: TextOverflow.ellipsis,
                style: i == 0 && !header
                    ? style.copyWith(fontWeight: FontWeight.w600)
                    : style,
              ),
            ),
        ],
      ),
    );
  }
}
