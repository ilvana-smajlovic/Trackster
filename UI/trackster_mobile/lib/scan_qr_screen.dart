import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/profile_qr_dialog.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/user_follow_provider.dart';

class ScanQrScreen extends StatefulWidget {
  // Lets tests feed in codes, since there's no camera to scan with
  @visibleForTesting
  final Widget Function(ValueChanged<String?> onCode)? scannerBuilder;

  const ScanQrScreen({super.key, this.scannerBuilder});

  @override
  _ScanQrScreenState createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  // The camera keeps reporting a code while it's in view, so handle one at a time
  bool _isHandlingCode = false;
  bool _isFollowing = false;
  // A wrong code is only reported once, not again each time the camera sees it
  String? _rejectedCode;

  Future<void> _onCode(String? code) async {
    if (_isHandlingCode || code == null || code == _rejectedCode) return;
    _isHandlingCode = true;

    final userId = parseFollowQr(code);
    if (userId == null) {
      _rejectedCode = code;
      await _showMessage(context.l10n.notTracksterCode);
    } else if (userId == AuthProvider.user?.user_id) {
      _rejectedCode = code;
      await _showMessage(context.l10n.ownCode);
    } else {
      await _follow(userId);
    }

    _isHandlingCode = false;
  }

  Future<void> _follow(int userId) async {
    final provider = context.read<UserFollowProvider>();
    final l10n = context.l10n;
    setState(() {
      _isFollowing = true;
    });

    try {
      final result = await provider.followUser(userId);
      if (!mounted) return;
      setState(() {
        _isFollowing = false;
      });

      await _showMessage(
        result.already_following
            ? l10n.alreadyFollow(result.user.username)
            : l10n.nowFollowing(result.user.username),
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isFollowing = false;
      });
      // e.g. "You can't follow yourself" from the API
      await _showMessage(errorText(context, error, l10n.followFailed));
    }
  }

  Future<void> _showMessage(String message) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scannerBuilder = widget.scannerBuilder;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          context.l10n.scanACode,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          scannerBuilder != null
              ? scannerBuilder(_onCode)
              : MobileScanner(
                  onDetect: (capture) {
                    for (final barcode in capture.barcodes) {
                      _onCode(barcode.rawValue);
                    }
                  },
                  errorBuilder: (context, error) =>
                      _CameraError(error.errorCode),
                ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 32,
            child: Text(
              context.l10n.scanInstructions,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
          if (_isFollowing)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  final MobileScannerErrorCode errorCode;

  const _CameraError(this.errorCode);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          errorCode == MobileScannerErrorCode.permissionDenied
              ? context.l10n.allowCamera
              : context.l10n.cameraFailed,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: Colors.white70),
        ),
      ),
    );
  }
}
