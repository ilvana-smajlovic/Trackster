import 'package:material_ui/material_ui.dart';

class ChartColors {
  static const surface = Color(0xFF33294D);

  // Categorical, assigned in this order and never cycled
  static const series = [
    Color(0xFF3987E5), // blue
    Color(0xFFD95926), // orange
    Color(0xFF199E70), // aqua
    Color(0xFFC98500), // yellow
    Color(0xFFD55181), // magenta
  ];

  static const muted = Color(0xFFA59FB3);

  // Text never takes a series color
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFCFC8DC);
  static const textOnMark = Color(0xFF141019);
  static const grid = Color(0x33FFFFFF);
}
