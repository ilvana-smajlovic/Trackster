import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:trackster_desktop/models/dashboard_stats.dart';

const _months = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

const _accent = PdfColor.fromInt(0xFF81689D);
const _accentDark = PdfColor.fromInt(0xFF4E3F6E);
const _barColor = PdfColor.fromInt(0xFF3987E5);
const _barAlt = PdfColor.fromInt(0xFFD95926);
const _muted = PdfColor.fromInt(0xFF6B6B6B);
const _rule = PdfColor.fromInt(0xFFDDD5E8);

String _two(int n) => n.toString().padLeft(2, '0');
String _dateTime(DateTime d) =>
    "${d.day}. ${d.month}. ${d.year}. ${_two(d.hour)}:${_two(d.minute)}";

String _monthName(String yearMonth) {
  final parts = yearMonth.split("-");
  final month = parts.length == 2 ? int.tryParse(parts[1]) : null;
  return month == null || month < 1 || month > 12
      ? yearMonth
      : "${_months[month - 1]} ${parts[0]}";
}

String _percent(int part, int whole) =>
    whole == 0 ? "-" : "${(part * 100 / whole).round()}%";

// Arial from Windows, so letters like č, ć and đ in titles and genres print;
// the PDF's built-in Helvetica can't draw them. Null elsewhere.
Future<pw.ThemeData?> windowsFontTheme() async {
  try {
    final dir = "${Platform.environment['WINDIR'] ?? r'C:\Windows'}\\Fonts";
    final regular = File("$dir\\arial.ttf");
    final bold = File("$dir\\arialbd.ttf");
    if (!await regular.exists() || !await bold.exists()) return null;
    return pw.ThemeData.withFont(
      base: pw.Font.ttf((await regular.readAsBytes()).buffer.asByteData()),
      bold: pw.Font.ttf((await bold.readAsBytes()).buffer.asByteData()),
    );
  } catch (_) {
    return null;
  }
}

Future<Uint8List> buildDashboardReport(
  DashboardStats stats, {
  required DateTime generatedAt,
  String? generatedBy,
  pw.ThemeData? theme,
}) {
  final doc = pw.Document(
    title: "Trackster dashboard report",
    author: generatedBy ?? "Trackster",
    creator: "Trackster admin",
    theme: theme,
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 36),
      header: (context) => context.pageNumber == 1
          ? pw.SizedBox()
          : pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(bottom: 12),
              child: pw.Text(
                "Trackster dashboard report",
                style: const pw.TextStyle(color: _muted, fontSize: 9),
              ),
            ),
      footer: (context) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 12),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              "Generated ${_dateTime(generatedAt)}",
              style: const pw.TextStyle(color: _muted, fontSize: 9),
            ),
            pw.Text(
              "Page ${context.pageNumber} of ${context.pagesCount}",
              style: const pw.TextStyle(color: _muted, fontSize: 9),
            ),
          ],
        ),
      ),
      build: (context) => [
        _title(generatedAt, generatedBy),
        pw.SizedBox(height: 18),
        _summary(stats),
        _section(
          "Most popular media",
          "Users who have each title on a watchlist",
          _barTable(
            headers: const ["#", "Title", "Users"],
            rows: [
              for (var i = 0; i < stats.popularMedia.length; i++)
                (
                  ["${i + 1}", stats.popularMedia[i].title],
                  stats.popularMedia[i].userCount,
                ),
            ],
            empty: "No titles on any watchlist yet",
          ),
        ),
        _section(
          "Top 5 watched genres",
          "Titles watched by users, counted once per user",
          _barTable(
            headers: const ["Genre", "Titles", "Share"],
            rows: [
              for (final g in stats.topGenres) ([g.name], g.titleCount),
            ],
            share: true,
            empty: "Nothing watched yet",
          ),
        ),
        _section(
          "Preferred media by age",
          stats.usersWithoutBirthDate == 0
              ? "Movies and TV shows watched in each age group"
              : "Movies and TV shows watched in each age group. "
                    "${_users(stats.usersWithoutBirthDate)} without a birth date aren't included.",
          _ageTable(stats),
        ),
        _section(
          "User gender",
          stats.usersWithoutGender == 0
              ? null
              : "Not given by ${_users(stats.usersWithoutGender)}",
          _barTable(
            headers: const ["Gender", "Users", "Share"],
            rows: [
              for (final g in stats.genders) ([g.name], g.count),
            ],
            share: true,
            empty: "No users have added their gender yet",
          ),
        ),
        _section(
          "Users who leave reviews",
          "At least one approved review",
          _barTable(
            headers: const ["", "Users", "Share"],
            rows: [
              (["Leave reviews"], stats.usersWithReviews),
              (["No reviews"], stats.userCount - stats.usersWithReviews),
            ],
            share: true,
            empty: "No users yet",
          ),
        ),
        _section(
          "New users",
          "Sign-ups in each of the last 6 months",
          _barTable(
            headers: const ["Month", "Users"],
            rows: [
              for (final m in stats.newUsersByMonth)
                ([_monthName(m.name)], m.count),
            ],
            empty: "No sign-ups in the last 6 months",
            showEmptyRows: true,
          ),
        ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _title(DateTime generatedAt, String? generatedBy) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Container(height: 4, width: 60, color: _accent),
      pw.SizedBox(height: 10),
      pw.Text(
        "Trackster dashboard report",
        style: pw.TextStyle(
          fontSize: 22,
          fontWeight: pw.FontWeight.bold,
          color: _accentDark,
        ),
      ),
      pw.SizedBox(height: 4),
      pw.Text(
        [
          "Generated ${_dateTime(generatedAt)}",
          if (generatedBy != null && generatedBy.isNotEmpty) "by $generatedBy",
        ].join(" "),
        style: const pw.TextStyle(color: _muted, fontSize: 10),
      ),
      pw.SizedBox(height: 2),
      pw.Text(
        "Users never include admins.",
        style: const pw.TextStyle(color: _muted, fontSize: 10),
      ),
    ],
  );
}

pw.Widget _summary(DashboardStats stats) {
  pw.Widget tile(String label, String value, [String? detail]) => pw.Expanded(
    child: pw.Container(
      padding: const pw.EdgeInsets.all(10),
      margin: const pw.EdgeInsets.only(right: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _rule),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(color: _muted, fontSize: 9)),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          if (detail != null) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              detail,
              style: const pw.TextStyle(color: _muted, fontSize: 8),
            ),
          ],
        ],
      ),
    ),
  );

  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      tile(
        "Users",
        "${stats.userCount}",
        "+${stats.newUsersLast30Days} in the last 30 days",
      ),
      tile("Movies", "${stats.movieCount}"),
      tile("TV shows", "${stats.tvShowCount}"),
      tile(
        "Reviews",
        "${stats.reviewCount}",
        stats.averageRating == null
            ? "No ratings yet"
            : "Average ${stats.averageRating!.toStringAsFixed(1)}/10",
      ),
      tile("Waiting for approval", "${stats.pendingReviewCount}", "Reviews"),
    ],
  );
}

pw.Widget _section(String title, String? note, pw.Widget body) {
  return pw.Inseparable(
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 22),
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: _accentDark,
          ),
        ),
        if (note != null) ...[
          pw.SizedBox(height: 2),
          pw.Text(note, style: const pw.TextStyle(color: _muted, fontSize: 9)),
        ],
        pw.SizedBox(height: 8),
        body,
      ],
    ),
  );
}

String _users(int n) => n == 1 ? "1 user" : "$n users";

pw.Widget _bar(double fraction, PdfColor color, {double width = 140}) {
  final filled = (fraction.clamp(0, 1) * width).toDouble();
  return pw.Container(
    width: width,
    height: 8,
    alignment: pw.Alignment.centerLeft,
    color: const PdfColor.fromInt(0xFFF1EDF6),
    child: filled <= 0
        ? null
        : pw.Container(width: filled, height: 8, color: color),
  );
}

// Labels, then a count with a bar sized against the largest
pw.Widget _barTable({
  required List<String> headers,
  required List<(List<String>, int)> rows,
  required String empty,
  bool share = false,
  bool showEmptyRows = false,
}) {
  final total = rows.fold<int>(0, (n, r) => n + r.$2);
  if (rows.isEmpty || (total == 0 && !showEmptyRows)) {
    return pw.Text(
      empty,
      style: const pw.TextStyle(color: _muted, fontSize: 10),
    );
  }
  final top = rows.fold<int>(0, (m, r) => r.$2 > m ? r.$2 : m);

  pw.Widget cell(String text, {bool bold = false, bool right = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: pw.Text(
          text,
          textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );

  final labelColumns = rows.first.$1.length;
  return pw.Table(
    border: const pw.TableBorder(
      horizontalInside: pw.BorderSide(color: _rule, width: 0.5),
      bottom: pw.BorderSide(color: _rule, width: 0.5),
    ),
    columnWidths: {
      for (var i = 0; i < labelColumns; i++)
        i: labelColumns > 1 && i == 0
            ? const pw.FixedColumnWidth(24)
            : const pw.FlexColumnWidth(),
      labelColumns: const pw.FixedColumnWidth(56),
      labelColumns + 1: const pw.FixedColumnWidth(150),
      if (share) labelColumns + 2: const pw.FixedColumnWidth(44),
    },
    defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF1EDF6)),
        children: [
          for (var i = 0; i < labelColumns; i++)
            cell(i < headers.length ? headers[i] : "", bold: true),
          cell(
            headers.length > labelColumns ? headers[labelColumns] : "",
            bold: true,
            right: true,
          ),
          cell(""),
          if (share) cell(headers.last, bold: true, right: true),
        ],
      ),
      for (final row in rows)
        pw.TableRow(
          children: [
            for (final label in row.$1) cell(label),
            cell("${row.$2}", right: true),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 6),
              child: _bar(top == 0 ? 0 : row.$2 / top, _barColor),
            ),
            if (share) cell(_percent(row.$2, total), right: true),
          ],
        ),
    ],
  );
}

pw.Widget _ageTable(DashboardStats stats) {
  final withAge = stats.ageGroups.fold<int>(0, (n, g) => n + g.userCount);
  if (withAge == 0) {
    return pw.Text(
      "No users have added their birth date yet",
      style: const pw.TextStyle(color: _muted, fontSize: 10),
    );
  }

  pw.Widget cell(String text, {bool bold = false, bool right = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: pw.Text(
          text,
          textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );

  return pw.Table(
    border: const pw.TableBorder(
      horizontalInside: pw.BorderSide(color: _rule, width: 0.5),
      bottom: pw.BorderSide(color: _rule, width: 0.5),
    ),
    columnWidths: const {
      0: pw.FlexColumnWidth(),
      1: pw.FixedColumnWidth(44),
      2: pw.FixedColumnWidth(52),
      3: pw.FixedColumnWidth(58),
      4: pw.FixedColumnWidth(130),
    },
    defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF1EDF6)),
        children: [
          cell("Age group", bold: true),
          cell("Users", bold: true, right: true),
          cell("Movies", bold: true, right: true),
          cell("TV shows", bold: true, right: true),
          cell("Movies / TV shows", bold: true),
        ],
      ),
      for (final g in stats.ageGroups)
        pw.TableRow(
          children: [
            cell(g.ageGroup),
            cell("${g.userCount}", right: true),
            cell(
              "${g.moviesWatched} (${_percent(g.moviesWatched, g.totalWatched)})",
              right: true,
            ),
            cell(
              "${g.tvShowsWatched} (${_percent(g.tvShowsWatched, g.totalWatched)})",
              right: true,
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 6),
              child: g.totalWatched == 0
                  ? pw.Text(
                      g.userCount == 0 ? "No users" : "Nothing watched",
                      style: const pw.TextStyle(color: _muted, fontSize: 9),
                    )
                  : pw.Row(
                      children: [
                        pw.Container(
                          width: 120 * g.moviesWatched / g.totalWatched,
                          height: 8,
                          color: _barColor,
                        ),
                        pw.Container(
                          width: 120 * g.tvShowsWatched / g.totalWatched,
                          height: 8,
                          color: _barAlt,
                        ),
                      ],
                    ),
            ),
          ],
        ),
    ],
  );
}

Future<File> reportFile(
  DateTime now, {
  Directory? folder,
  String name = "dashboard",
}) async {
  final home =
      Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
  final downloads = home == null
      ? null
      : Directory("$home${Platform.pathSeparator}Downloads");
  final dir =
      folder ??
      (downloads != null && await downloads.exists()
          ? downloads
          : Directory.systemTemp);

  final base =
      "Trackster-$name-${now.year}-${_two(now.month)}-${_two(now.day)}";
  var file = File("${dir.path}${Platform.pathSeparator}$base.pdf");
  for (var i = 2; await file.exists(); i++) {
    file = File("${dir.path}${Platform.pathSeparator}$base ($i).pdf");
  }
  return file;
}
