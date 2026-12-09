import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:trackster_desktop/providers/reports_provider.dart';

const _accent = PdfColor.fromInt(0xFF81689D);
const _accentDark = PdfColor.fromInt(0xFF4E3F6E);
const _muted = PdfColor.fromInt(0xFF6B6B6B);
const _rule = PdfColor.fromInt(0xFFDDD5E8);
const _stripe = PdfColor.fromInt(0xFFF6F2FA);

String _two(int n) => n.toString().padLeft(2, '0');
String _dateTime(DateTime d) =>
    "${d.day}. ${d.month}. ${d.year}. ${_two(d.hour)}:${_two(d.minute)}";

String _count(int n, String one, String many) => "$n ${n == 1 ? one : many}";

String rating(double? value) => value == null ? "-" : value.toStringAsFixed(1);

double? overallRating(List<TitleReportRow> rows) {
  final reviews = rows.fold<int>(0, (sum, r) => sum + r.reviewCount);
  if (reviews == 0) return null;
  final total = rows.fold<double>(
    0,
    (sum, r) => sum + (r.averageRating ?? 0) * r.reviewCount,
  );
  return total / reviews;
}

Future<Uint8List> buildTitleReport(
  List<TitleReportRow> rows, {
  required TitleReportFilter filter,
  required DateTime generatedAt,
  String? generatedBy,
  pw.ThemeData? theme,
}) {
  final doc = pw.Document(
    title: "Trackster titles report",
    author: generatedBy ?? "Trackster",
    creator: "Trackster admin",
    theme: theme,
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 32),
      header: (context) => context.pageNumber == 1
          ? pw.SizedBox()
          : pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Text(
                "Trackster titles report · ${filter.describe()}",
                style: const pw.TextStyle(color: _muted, fontSize: 9),
              ),
            ),
      footer: (context) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 10),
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
        _title(filter, generatedAt, generatedBy),
        pw.SizedBox(height: 16),
        _summary(rows),
        pw.SizedBox(height: 18),
        if (rows.isEmpty)
          pw.Text(
            "No titles match these filters",
            style: const pw.TextStyle(color: _muted),
          )
        else
          _table(rows),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _title(
  TitleReportFilter filter,
  DateTime generatedAt,
  String? generatedBy,
) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Container(height: 4, width: 60, color: _accent),
      pw.SizedBox(height: 10),
      pw.Text(
        "Trackster titles report",
        style: pw.TextStyle(
          fontSize: 22,
          fontWeight: pw.FontWeight.bold,
          color: _accentDark,
        ),
      ),
      pw.SizedBox(height: 4),
      pw.Text(filter.describe(), style: const pw.TextStyle(fontSize: 11)),
      pw.SizedBox(height: 2),
      pw.Text(
        [
          "Generated ${_dateTime(generatedAt)}",
          if (generatedBy != null && generatedBy.isNotEmpty) "by $generatedBy",
          "· Ratings are from approved reviews; admins' activity isn't counted.",
        ].join(" "),
        style: const pw.TextStyle(color: _muted, fontSize: 9),
      ),
    ],
  );
}

pw.Widget _summary(List<TitleReportRow> rows) {
  int sum(int Function(TitleReportRow) of) =>
      rows.fold(0, (total, r) => total + of(r));

  pw.Widget tile(String label, String value, [String? detail]) => pw.Expanded(
    child: pw.Container(
      // Fixed, so tiles with and without a detail line match
      height: 72,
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

  final movies = rows.where((r) => r.type == "Movie").length;
  final overall = overallRating(rows);
  return pw.Row(
    children: [
      tile(
        "Titles",
        "${rows.length}",
        "${_count(movies, "movie", "movies")}, "
            "${_count(rows.length - movies, "TV show", "TV shows")}",
      ),
      tile("Average rating", overall == null ? "-" : "${rating(overall)}/10"),
      tile(
        "Reviews",
        "${sum((r) => r.reviewCount)}",
        "${sum((r) => r.pendingReviewCount)} waiting for approval",
      ),
      tile(
        "On watchlists",
        "${sum((r) => r.watchlistCount)}",
        "${sum((r) => r.finishedCount)} finished",
      ),
      tile("Favorites", "${sum((r) => r.favoriteCount)}"),
    ],
  );
}

pw.Widget _table(List<TitleReportRow> rows) {
  const headers = [
    "#",
    "Title",
    "Type",
    "Year",
    "Genres",
    "Status",
    "Rating",
    "Reviews",
    "Pending",
    "Watchlists",
    "Finished",
    "Favorites",
  ];
  const numeric = {0, 3, 6, 7, 8, 9, 10, 11};

  return pw.TableHelper.fromTextArray(
    headers: headers,
    data: [
      for (var i = 0; i < rows.length; i++)
        [
          "${i + 1}",
          rows[i].title,
          rows[i].type,
          "${rows[i].releaseYear}",
          rows[i].genres.join(", "),
          rows[i].status,
          rating(rows[i].averageRating),
          "${rows[i].reviewCount}",
          "${rows[i].pendingReviewCount}",
          "${rows[i].watchlistCount}",
          "${rows[i].finishedCount}",
          "${rows[i].favoriteCount}",
        ],
    ],
    border: null,
    headerStyle: pw.TextStyle(
      fontSize: 9,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    ),
    headerDecoration: const pw.BoxDecoration(color: _accentDark),
    cellStyle: const pw.TextStyle(fontSize: 9),
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
    rowDecoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.5)),
    ),
    oddRowDecoration: const pw.BoxDecoration(color: _stripe),
    columnWidths: const {
      0: pw.FixedColumnWidth(24),
      1: pw.FlexColumnWidth(3),
      2: pw.FixedColumnWidth(48),
      3: pw.FixedColumnWidth(34),
      4: pw.FlexColumnWidth(2.5),
      5: pw.FixedColumnWidth(44),
      6: pw.FixedColumnWidth(42),
      7: pw.FixedColumnWidth(50),
      8: pw.FixedColumnWidth(50),
      9: pw.FixedColumnWidth(62),
      10: pw.FixedColumnWidth(52),
      11: pw.FixedColumnWidth(56),
    },
    headerAlignments: {
      for (var i = 0; i < headers.length; i++)
        i: numeric.contains(i)
            ? pw.Alignment.centerRight
            : pw.Alignment.centerLeft,
    },
    cellAlignments: {
      for (var i = 0; i < headers.length; i++)
        i: numeric.contains(i)
            ? pw.Alignment.centerRight
            : pw.Alignment.centerLeft,
    },
  );
}
