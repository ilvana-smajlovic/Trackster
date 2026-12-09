import 'package:material_ui/material_ui.dart';
import 'package:trackster_desktop/chart_colors.dart';
import 'package:trackster_desktop/models/admin_user.dart';
import 'package:trackster_desktop/widgets/charts.dart';

class GenrePieChart extends StatelessWidget {
  final List<GenreStat> genres;

  const GenrePieChart({super.key, required this.genres});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ChartColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: PieChart(
        unit: "titles",
        emptyMessage: "Nothing watched yet",
        slices: [
          for (var i = 0; i < genres.length && i < 5; i++)
            PieSlice(
              genres[i].name,
              genres[i].titleCount,
              ChartColors.series[i],
            ),
        ],
      ),
    );
  }
}
