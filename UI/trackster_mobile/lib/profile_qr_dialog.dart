import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/dialog_title.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/scan_qr_screen.dart';

const _kFollowQrPrefix = 'trackster://follow/';

String followQrData(int userId) => '$_kFollowQrPrefix$userId';

// The user id in a scanned code, or null if it isn't one of our follow codes
int? parseFollowQr(String? data) {
  if (data == null || !data.startsWith(_kFollowQrPrefix)) return null;

  final userId = int.tryParse(data.substring(_kFollowQrPrefix.length));
  return userId != null && userId > 0 ? userId : null;
}

class ProfileQrDialog extends StatelessWidget {
  const ProfileQrDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthProvider.user;

    return Dialog(
      backgroundColor: const Color(0xFF1F2544),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Stack(
        // Centred when the dialog's minimum width is wider than its content (narrow phones)
        alignment: Alignment.topCenter,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.white,
                  child: CurrentUserAvatar(radius: 40),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.username ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFDEE2E6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: QrImageView(
                    data: followQrData(user!.user_id!),
                    size: 180,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(context.l10n.scanACode),
                  onPressed: () {
                    final navigator = Navigator.of(context);
                    navigator.pop();
                    navigator.push(
                      MaterialPageRoute(
                        builder: (context) => const ScanQrScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const Positioned(
            top: 4,
            right: 4,
            child: DialogCloseButton(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
