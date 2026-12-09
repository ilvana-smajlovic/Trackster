import 'package:trackster_mobile/models/constants.dart';
import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/dialog_title.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/models/media.dart';
import 'package:trackster_mobile/providers/review_provider.dart';
import 'package:trackster_mobile/review_screen.dart';

const _removeChoice = '__remove__';
const _sheetColor = Color(0xFF6F5A8A);

Future<void> manageWatchlistItem(
  BuildContext context, {
  required Media? media,
  required List<String> states,
  required String? currentState,
  required Future<void> Function(String state) changeState,
  required Future<void> Function() remove,
  required VoidCallback onChanged,
}) async {
  final l10n = context.l10n;
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: _sheetColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => _WatchStateSheet(
      title: media?.title ?? l10n.watchlistItem,
      states: states,
      currentState: currentState,
    ),
  );

  if (choice == null || choice == currentState || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final reviewProvider = context.read<ReviewProvider>();

  if (choice == _removeChoice) {
    // The watch status can't be brought back, so this asks first
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          l10n.removeFromWatchlistTitle(media?.title ?? l10n.watchlistItem),
        ),
        content: Text(l10n.removeFromWatchlistMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('confirm-remove-watchlist'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
  }

  try {
    if (choice == _removeChoice) {
      await remove();
      onChanged();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.removedFromWatchlist)),
      );
      return;
    }

    await changeState(choice);
    onChanged();

    // Finishing something is a good moment to suggest a review
    final canReview = choice == WatchStates.finished && media?.media_id != null;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.movedTo(watchStateLabel(l10n, choice))),
        persist: false,
        action: canReview
            ? SnackBarAction(
                label: l10n.writeReview,
                textColor: const Color(0xFFF8CDE3),
                onPressed: () => _openReview(
                  l10n,
                  navigator,
                  messenger,
                  reviewProvider,
                  media!,
                ),
              )
            : null,
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(errorText(context, e, l10n.watchlistUpdateFailed)),
      ),
    );
  }
}

Future<void> _openReview(
  AppLocalizations l10n,
  NavigatorState navigator,
  ScaffoldMessengerState messenger,
  ReviewProvider reviewProvider,
  Media media,
) async {
  await reviewProvider.getReviewsByMediaId(media.media_id!);
  if (reviewProvider.hasUserReviewed) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.alreadyReviewed)));
    return;
  }

  navigator.push(
    MaterialPageRoute(
      builder: (_) => ReviewScreen(
        mediaId: media.media_id!,
        title: media.title ?? '',
        year: media.release_date?.year,
        posterUrl: media.picture,
      ),
    ),
  );
}

class _WatchStateSheet extends StatelessWidget {
  final String title;
  final List<String> states;
  final String? currentState;

  const _WatchStateSheet({
    required this.title,
    required this.states,
    required this.currentState,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const DialogCloseButton(color: Colors.white),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                context.l10n.moveTo,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
            for (final state in states)
              ListTile(
                leading: Icon(
                  state == currentState
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: Colors.white,
                ),
                title: Text(
                  watchStateLabel(context.l10n, state),
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: state == currentState
                    ? Text(
                        context.l10n.currentState,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      )
                    : null,
                onTap: () => Navigator.pop(context, state),
              ),
            const Divider(color: Colors.white38, height: 16),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: Color(0xFFF8CDE3),
              ),
              title: Text(
                context.l10n.removeFromWatchlist,
                style: const TextStyle(color: Color(0xFFF8CDE3)),
              ),
              onTap: () => Navigator.pop(context, _removeChoice),
            ),
          ],
        ),
      ),
    );
  }
}
