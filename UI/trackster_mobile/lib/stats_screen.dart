import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/models/user_stats.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/providers/user_stats_provider.dart';

const _kGenreColors = [
  Color(0xFF840705),
  Color(0xFFB80E08),
  Color(0xFFE61610),
  Color(0xFFFF4E00),
  Color(0xFFFF9100),
];
const _kMoviesColor = Color(0xFF490766);
const _kTvShowsColor = Color(0xFF7A0076);

const _kMinLabeledPercent = 5.0;

String formatWatchTime(AppLocalizations l10n, int totalMinutes) {
  if (totalMinutes <= 0) return l10n.hours(0);
  if (totalMinutes < 60) return formatRuntime(totalMinutes);

  final hours = totalMinutes ~/ 60;
  return '${l10n.days(hours ~/ 24)} / ${l10n.hours(hours)}';
}

List<double> toPercentages(List<int> counts) {
  final total = counts.fold<int>(0, (sum, count) => sum + count);
  if (total == 0) return counts.map((_) => 0.0).toList();
  return counts
      .map((count) => double.parse((count * 100 / total).toStringAsFixed(1)))
      .toList();
}

String formatPercent(double percent) => percent == percent.roundToDouble()
    ? percent.toInt().toString()
    : percent.toStringAsFixed(1);

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  _StatisticsScreenState createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  UserStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final stats = await context.read<UserStatsProvider>().getMyStats();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint("Error fetching stats: $error");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF81689D),
      drawer: Menu(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
        actions: const [ProfileAvatarButton()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(context.l10n.stats),
          Divider(height: 1, thickness: 1.5, color: kListDividerColor),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final stats = _stats;
    if (stats == null) {
      return _StatsMessage(context.l10n.statsError);
    }
    if (stats.movie_count == 0 && stats.tvshow_count == 0) {
      return _StatsMessage(context.l10n.statsEmpty);
    }

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(context.l10n.totalWatchTime),
              const SizedBox(height: 10),
              Text(
                formatWatchTime(context.l10n, stats.total_minutes),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, thickness: 1.5, color: kListDividerColor),
        if (stats.top_genres.isNotEmpty)
          _ChartSection(
            title: stats.top_genres.length == 1
                ? context.l10n.topGenre
                : context.l10n.topGenres(stats.top_genres.length),
            slices: [
              for (var i = 0; i < stats.top_genres.length; i++)
                _Slice(
                  stats.top_genres[i].genre_name,
                  stats.top_genres[i].title_count,
                  _kGenreColors[i % _kGenreColors.length],
                ),
            ],
          ),
        _ChartSection(
          title: context.l10n.typeOfMedia,
          slices: [
            _Slice(context.l10n.movies, stats.movie_count, _kMoviesColor),
            _Slice(context.l10n.tvShows, stats.tvshow_count, _kTvShowsColor),
          ],
        ),
      ],
    );
  }
}

class _StatsMessage extends StatelessWidget {
  final String text;

  const _StatsMessage(this.text);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: Colors.white70),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white70, fontSize: 18),
    );
  }
}

class _Slice {
  final String label;
  final int count;
  final Color color;

  const _Slice(this.label, this.count, this.color);
}

class _ChartSection extends StatelessWidget {
  final String title;
  final List<_Slice> slices;

  const _ChartSection({required this.title, required this.slices});

  @override
  Widget build(BuildContext context) {
    final percentages = toPercentages(slices.map((s) => s.count).toList());

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 150,
                height: 150,
                child: PieChart(
                  PieChartData(
                    startDegreeOffset: -90,
                    centerSpaceRadius: 0,
                    // The reds are close together, so keep slices visibly apart
                    sectionsSpace: 2,
                    pieTouchData: PieTouchData(enabled: false),
                    sections: [
                      for (var i = 0; i < slices.length; i++)
                        PieChartSectionData(
                          value: slices[i].count.toDouble(),
                          color: slices[i].color,
                          radius: 75,
                          // Pulled towards the edge, where the slice is widest
                          titlePositionPercentageOffset: 0.62,
                          showTitle: percentages[i] >= _kMinLabeledPercent,
                          title: formatPercent(percentages[i]),
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final slice in slices) _LegendRow(slice)],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final _Slice slice;

  const _LegendRow(this.slice);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(width: 22, height: 12, color: slice.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              slice.label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
