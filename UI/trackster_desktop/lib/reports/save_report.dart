import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:trackster_desktop/reports/dashboard_report.dart';

Future<bool> saveReport(
  BuildContext context, {
  required String name,
  required Future<Uint8List> Function(DateTime now) build,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final now = DateTime.now();
    final bytes = await build(now);
    final file = await reportFile(now, name: name);
    await file.writeAsBytes(bytes, flush: true);

    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 8),
        content: Text("Report saved to ${file.path}"),
        persist: false,
        action: SnackBarAction(
          label: "Open",
          onPressed: () => launchUrl(Uri.file(file.path)),
        ),
      ),
    );
    return true;
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text("Couldn't create the report: $e")),
    );
    return false;
  }
}
