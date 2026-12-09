import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:trackster_desktop/chart_colors.dart';

String percent(num part, num whole) =>
    whole == 0 ? "0%" : "${(part * 100 / whole).round()}%";

class ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  final String? footnote;

  const ChartCard({
    super.key,
    required this.title,
    required this.child,
    this.footnote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: ChartColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: ChartColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          child,
          if (footnote != null) ...[
            const SizedBox(height: 12),
            Text(
              footnote!,
              style: const TextStyle(
                color: ChartColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class EmptyChart extends StatelessWidget {
  final String message;

  const EmptyChart(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: ChartColors.textSecondary,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String? detail;
  final VoidCallback? onTap;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ChartColors.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: ChartColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: ChartColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // The line is kept even when empty, so a row of tiles lines up
              Text(
                detail ?? "",
                style: const TextStyle(
                  color: ChartColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PieSlice {
  final String label;
  final num value;
  final Color color;

  PieSlice(this.label, this.value, this.color);
}

class PieChart extends StatefulWidget {
  final List<PieSlice> slices;
  final double size;
  final String unit;
  final String emptyMessage;

  const PieChart({
    super.key,
    required this.slices,
    required this.unit,
    this.size = 150,
    this.emptyMessage = "No data yet",
  });

  @override
  State<PieChart> createState() => _PieChartState();
}

class _PieChartState extends State<PieChart> {
  int? _hovered;
  Offset _pointer = Offset.zero;

  List<PieSlice> get _shown => widget.slices.where((s) => s.value > 0).toList();

  num get _total => _shown.fold<num>(0, (sum, s) => sum + s.value);

  int? _sliceAt(Offset position) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final offset = position - center;
    // A little past the edge still counts, so thin slices are easy to hit
    if (offset.distance > widget.size / 2 + 6) return null;
    var angle = atan2(offset.dy, offset.dx) + pi / 2;
    if (angle < 0) angle += 2 * pi;
    var start = 0.0;
    for (var i = 0; i < _shown.length; i++) {
      final sweep = 2 * pi * _shown[i].value / _total;
      if (angle >= start && angle < start + sweep) return i;
      start += sweep;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown.isEmpty) return EmptyChart(widget.emptyMessage);
    final total = _total;
    final hovered = _hovered;

    return Wrap(
      spacing: 24,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        MouseRegion(
          onHover: (e) => setState(() {
            _pointer = e.localPosition;
            _hovered = _sliceAt(e.localPosition);
          }),
          onExit: (_) => setState(() => _hovered = null),
          child: SizedBox.square(
            dimension: widget.size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PiePainter(
                      shown,
                      total,
                      hovered,
                      DefaultTextStyle.of(context).style,
                    ),
                  ),
                ),
                if (hovered != null)
                  Positioned(
                    left: _pointer.dx + 12,
                    top: _pointer.dy + 12,
                    child: ChartTooltip(
                      title: shown[hovered].label,
                      line:
                          "${shown[hovered].value} ${widget.unit} · ${percent(shown[hovered].value, total)}",
                    ),
                  ),
              ],
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < shown.length; i++)
              LegendRow(
                color: shown[i].color,
                label: shown[i].label,
                value: "${shown[i].value} · ${percent(shown[i].value, total)}",
              ),
          ],
        ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  final List<PieSlice> slices;
  final num total;
  final int? hovered;
  // The app's text style, which a painter doesn't pick up by itself
  final TextStyle baseStyle;

  _PiePainter(this.slices, this.total, this.hovered, this.baseStyle);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    var start = -pi / 2;
    final boundaries = <double>[];
    for (var i = 0; i < slices.length; i++) {
      final sweep = 2 * pi * slices[i].value / total;
      // The hovered slice grows a little; the rest stay put
      final r = i == hovered ? radius + 4 : radius;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        start,
        sweep,
        true,
        Paint()..color = slices[i].color,
      );
      boundaries.add(start);
      start += sweep;
    }

    // 2px gaps in the surface color between slices
    if (slices.length > 1) {
      final gap = Paint()
        ..color = ChartColors.surface
        ..strokeWidth = 2;
      for (final angle in boundaries) {
        canvas.drawLine(
          center,
          center + Offset(cos(angle), sin(angle)) * (radius + 5),
          gap,
        );
      }
    }

    // Shares on slices wide enough to hold them
    start = -pi / 2;
    for (final slice in slices) {
      final sweep = 2 * pi * slice.value / total;
      if (sweep > 0.45) {
        final mid = start + sweep / 2;
        final label = TextPainter(
          text: TextSpan(
            text: percent(slice.value, total),
            style: baseStyle.copyWith(
              color: ChartColors.textOnMark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final at = slices.length == 1
            ? center
            : center + Offset(cos(mid), sin(mid)) * radius * 0.62;
        label.paint(canvas, at - Offset(label.width / 2, label.height / 2));
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.slices != slices || old.total != total || old.hovered != hovered;
}

class LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String? value;

  const LegendRow({
    super.key,
    required this.color,
    required this.label,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: ChartColors.textPrimary,
              fontSize: 13,
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 8),
            Text(
              value!,
              style: const TextStyle(
                color: ChartColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ChartTooltip extends StatelessWidget {
  final String title;
  final String line;

  const ChartTooltip({super.key, required this.title, required this.line});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xF0141019),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: ChartColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              line,
              style: const TextStyle(
                color: ChartColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _barTooltip(String title, String line) => "$title\n$line";

class BarSeries {
  final String name;
  final Color color;

  BarSeries(this.name, this.color);
}

class BarGroup {
  final String label;
  final List<double> values;
  final List<String> details;
  // Shown instead of the bars when the group has no data at all
  final String? noDataLabel;

  BarGroup(this.label, this.values, this.details, {this.noDataLabel});
}

class GroupedBarChart extends StatelessWidget {
  final List<BarSeries> series;
  final List<BarGroup> groups;
  final double maxValue;
  final String Function(double) format;
  final double height;
  final double barWidth;

  const GroupedBarChart({
    super.key,
    required this.series,
    required this.groups,
    required this.maxValue,
    required this.format,
    this.height = 150,
    this.barWidth = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height + 18,
          child: Stack(
            children: [
              // Recessive gridlines at 0, half and the top
              for (final f in [0.0, 0.5, 1.0])
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: f * height,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 36,
                        child: Text(
                          format(maxValue * f),
                          style: const TextStyle(
                            color: ChartColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(height: 1, color: ChartColors.grid),
                      ),
                    ],
                  ),
                ),
              Positioned.fill(
                left: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final group in groups)
                      if (group.noDataLabel != null)
                        SizedBox(
                          width:
                              barWidth * series.length +
                              2 * (series.length - 1),
                          height: 30,
                          child: OverflowBox(
                            maxWidth: 90,
                            child: Text(
                              group.noDataLabel!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: ChartColors.textSecondary,
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var s = 0; s < series.length; s++) ...[
                              if (s > 0) const SizedBox(width: 2),
                              _Bar(
                                value: group.values[s],
                                label: format(group.values[s]),
                                color: series[s].color,
                                width: barWidth,
                                height: maxValue == 0
                                    ? 0
                                    : height * group.values[s] / maxValue,
                                tooltip: _barTooltip(
                                  "${group.label} · ${series[s].name}",
                                  group.details[s],
                                ),
                              ),
                            ],
                          ],
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final group in groups)
                SizedBox(
                  width: barWidth * series.length + 2 * (series.length - 1),
                  height: 16,
                  child: OverflowBox(
                    maxWidth: 90,
                    child: Text(
                      group.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ChartColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (series.length > 1) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            children: [
              for (final s in series) LegendRow(color: s.color, label: s.name),
            ],
          ),
        ],
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final double value;
  final String label;
  final Color color;
  final double width;
  final double height;
  final String tooltip;

  const _Bar({
    required this.value,
    required this.label,
    required this.color,
    required this.width,
    required this.height,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: Duration.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Allowed wider than the bar, so the label never wraps
          SizedBox(
            width: width,
            height: 14,
            child: OverflowBox(
              maxWidth: width + 24,
              child: Text(
                label,
                style: const TextStyle(
                  color: ChartColors.textPrimary,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: width,
            height: max(height, value > 0 ? 2 : 0),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RankedItem {
  final String label;
  final int value;
  final Widget? leading;

  RankedItem(this.label, this.value, {this.leading});
}

// Horizontal bars, largest first, one color: for comparing a handful of items
class RankedBarChart extends StatelessWidget {
  final List<RankedItem> items;
  final String unit;
  final Color color;
  final String emptyMessage;

  const RankedBarChart({
    super.key,
    required this.items,
    required this.unit,
    this.color = const Color(0xFF3987E5),
    this.emptyMessage = "No data yet",
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return EmptyChart(emptyMessage);
    final top = items.map((i) => i.value).reduce(max);

    return Column(
      children: [
        for (final item in items)
          Tooltip(
            message: "${item.label}\n${item.value} $unit",
            waitDuration: Duration.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  if (item.leading != null) ...[
                    item.leading!,
                    const SizedBox(width: 8),
                  ],
                  SizedBox(
                    width: 130,
                    child: Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ChartColors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Bar and the space after it split the track by value, so the longest bar fills it
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          flex: max(1, item.value),
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 28,
                          child: Text(
                            "${item.value}",
                            style: const TextStyle(
                              color: ChartColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (top > item.value) Spacer(flex: top - item.value),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
