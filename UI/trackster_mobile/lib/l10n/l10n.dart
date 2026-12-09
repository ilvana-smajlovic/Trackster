import 'package:flutter/widgets.dart';
import 'package:trackster_mobile/l10n/app_localizations.dart';

export 'package:trackster_mobile/l10n/app_localizations.dart';

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

// Notification types as the API names them
(String, String) notificationTypeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case 'news':
      return (l10n.notifTypeNews, l10n.notifTypeNewsHint);
    case 'new_follower':
      return (l10n.notifTypeNewFollower, l10n.notifTypeNewFollowerHint);
    case 'review_liked':
      return (l10n.notifTypeReviewLiked, l10n.notifTypeReviewLikedHint);
    case 'review_approved':
      return (l10n.notifTypeReviewApproved, l10n.notifTypeReviewApprovedHint);
    case 'review_rejected':
      return (l10n.notifTypeReviewRejected, l10n.notifTypeReviewRejectedHint);
    case 'watchlist_release':
      return (
        l10n.notifTypeWatchlistRelease,
        l10n.notifTypeWatchlistReleaseHint,
      );
    case 'password_changed':
      return (l10n.notifTypePasswordChanged, l10n.notifTypePasswordChangedHint);
    default:
      return (type, '');
  }
}

// Watch states are stored in English on the server, so only the label changes
String watchStateLabel(AppLocalizations l10n, String state) {
  switch (state) {
    case 'Planning':
      return l10n.statePlanning;
    case 'Watching':
      return l10n.stateWatching;
    case 'Finished':
      return l10n.stateFinished;
    default:
      return state;
  }
}
