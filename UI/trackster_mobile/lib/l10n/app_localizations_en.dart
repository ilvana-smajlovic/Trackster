// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get favorites => 'Favorites';

  @override
  String get watchlist => 'Watchlist';

  @override
  String get stats => 'Stats';

  @override
  String get theaters => 'Theaters';

  @override
  String get notifications => 'Notifications';

  @override
  String get settings => 'Settings';

  @override
  String get followers => 'Followers';

  @override
  String get following => 'Following';

  @override
  String followerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count followers',
      one: '$count follower',
    );
    return '$_temp0';
  }

  @override
  String followingCount(int count) {
    return '$count following';
  }

  @override
  String get login => 'Login';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get invalidLogin => 'Invalid username or password.';

  @override
  String get cannotConnect =>
      'Unable to connect to the server. Please try again.';

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get serverErrorSuffix =>
      'The server ran into a problem; please try again later.';

  @override
  String get accountBanned => 'This account has been banned.';

  @override
  String get search => 'Search';

  @override
  String get noMedia => 'No media items available.';

  @override
  String get untitled => 'Untitled';

  @override
  String get trendingNow => 'Trending now';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get noUpcoming => 'No upcoming titles announced yet.';

  @override
  String get forYou => 'For you';

  @override
  String get noResults => 'No results found';

  @override
  String get unknown => 'Unknown';

  @override
  String get actorProfile => 'Actor Profile';

  @override
  String get actorNotFound => 'Actor not found';

  @override
  String born(Object date) {
    return 'Born: $date';
  }

  @override
  String get biography => 'Biography';

  @override
  String get noBiography => 'No biography available.';

  @override
  String get noFavorites => 'No favorites added yet!';

  @override
  String alsoBy(Object names) {
    return 'also by $names';
  }

  @override
  String get followListError => 'Couldn\'t load this list. Please try again.';

  @override
  String get noFollowers => 'No followers yet!';

  @override
  String get notFollowingAnyone => 'You\'re not following anyone yet!';

  @override
  String failedToLoad(Object error) {
    return 'Failed to load data: $error';
  }

  @override
  String get alreadyReviewed => 'You have already reviewed this title.';

  @override
  String get reactionFailed => 'Could not save your reaction.';

  @override
  String get mediaNotFound => 'Media details not found.';

  @override
  String get addedToFavorites => 'Added to favorites!';

  @override
  String get alreadyInFavorites => 'Already in favorites!';

  @override
  String get favoritesFailed => 'Failed to add to favorites.';

  @override
  String get addedToWatchlist => 'Added to watchlist!';

  @override
  String get alreadyInWatchlist => 'Already in watchlist!';

  @override
  String get watchlistAddFailed => 'Failed to add to watchlist.';

  @override
  String get noDescription => 'No description available.';

  @override
  String get unknownRole => 'Unknown Role';

  @override
  String get castAndCrew => 'Cast and Crew';

  @override
  String get moreLikeThis => 'More like this';

  @override
  String get titlePlaceholder => 'Title';

  @override
  String get reviews => 'Reviews';

  @override
  String get sortTop => 'Popular';

  @override
  String get sortRecent => 'Most Recent';

  @override
  String get writeReview => 'Write a review';

  @override
  String get noReviews => 'No reviews yet. Be the first!';

  @override
  String get anonymous => 'Anonymous';

  @override
  String reviewBy(Object username) {
    return 'By: $username';
  }

  @override
  String get reviewSubmitted =>
      'Review submitted. It will be public once an admin approves it.';

  @override
  String get reviewPending => 'In review';

  @override
  String get reviewPendingNote =>
      'Only you can see this until an admin approves it.';

  @override
  String get reviewRejected => 'Rejected';

  @override
  String reviewRejectedNote(String reason) {
    return 'An admin rejected this review: $reason. Only you can see it. Delete it to write a new one.';
  }

  @override
  String reviewAfterRelease(String date) {
    return 'You can review this once it\'s out, on $date.';
  }

  @override
  String get showMoreReviews => 'Show more reviews';

  @override
  String get reviewFailed => 'Failed to submit review';

  @override
  String get yourRating => 'Your rating';

  @override
  String get selectRating => 'Select a rating to submit';

  @override
  String get leaveReview => 'Leave a review';

  @override
  String get addComment => 'Add comment';

  @override
  String get submit => 'Submit';

  @override
  String get statsError => 'Couldn\'t load your stats. Please try again.';

  @override
  String get statsEmpty =>
      'Finish a movie or start a TV show to see your stats!';

  @override
  String get totalWatchTime => 'Total time watching';

  @override
  String get topGenre => 'Top Genre';

  @override
  String topGenres(int count) {
    return 'Top $count Genres';
  }

  @override
  String get typeOfMedia => 'Type of Media';

  @override
  String get movies => 'Movies';

  @override
  String get tvShows => 'TV Shows';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String get yourWatchlist => 'Your watchlist';

  @override
  String get watchlistItem => 'Watchlist item';

  @override
  String get removedFromWatchlist => 'Removed from watchlist';

  @override
  String movedTo(Object state) {
    return 'Moved to $state';
  }

  @override
  String get watchlistUpdateFailed => 'Could not update your watchlist.';

  @override
  String get moveTo => 'Move to';

  @override
  String get currentState => 'current';

  @override
  String get removeFromWatchlist => 'Remove from watchlist';

  @override
  String removeFromWatchlistTitle(String title) {
    return 'Remove \"$title\" from your watchlist?';
  }

  @override
  String get removeFromWatchlistMessage =>
      'Its watch status is lost. You can add it again later.';

  @override
  String get remove => 'Remove';

  @override
  String get noMoviesInCategory => 'No movies in this category!';

  @override
  String get noShowsInCategory => 'No TV shows in this category!';

  @override
  String get unknownTitle => 'Unknown Title';

  @override
  String get moveOrRemove => 'Move or remove';

  @override
  String get statePlanning => 'Planning';

  @override
  String get stateWatching => 'Watching';

  @override
  String get stateFinished => 'Finished';

  @override
  String get scanACode => 'Scan a code';

  @override
  String get scanInstructions =>
      'Point the camera at another user\'s code to follow them';

  @override
  String nowFollowing(Object name) {
    return 'You\'re now following $name!';
  }

  @override
  String get unfollow => 'Unfollow';

  @override
  String unfollowTitle(Object name) {
    return 'Unfollow $name?';
  }

  @override
  String get unfollowMessage =>
      'They won\'t be told. To follow them again, scan their code.';

  @override
  String unfollowed(Object name) {
    return 'You no longer follow $name.';
  }

  @override
  String get unfollowFailed => 'Couldn\'t unfollow them. Try again.';

  @override
  String alreadyFollow(Object name) {
    return 'You already follow $name.';
  }

  @override
  String get ownCode => 'This is your own code.';

  @override
  String get notTracksterCode => 'This isn\'t a Trackster code.';

  @override
  String get followFailed => 'Couldn\'t follow this user. Please try again.';

  @override
  String get ok => 'OK';

  @override
  String get allowCamera =>
      'Allow camera access in your phone settings to scan codes.';

  @override
  String get cameraFailed => 'Couldn\'t start the camera.';

  @override
  String joined(Object date) {
    return 'Joined $date';
  }

  @override
  String get userNotFound => 'User not found';

  @override
  String usernameValue(Object value) {
    return 'Username: $value';
  }

  @override
  String emailValue(Object value) {
    return 'Email: $value';
  }

  @override
  String get addStatus => 'Add status';

  @override
  String get location => 'Location';

  @override
  String get language => 'Language';

  @override
  String get changePassword => 'Change password';

  @override
  String get changeProfilePicture => 'Change profile picture';

  @override
  String get changeUsername => 'Change username';

  @override
  String get changeEmail => 'Change email';

  @override
  String get changeStatus => 'Change status';

  @override
  String get email => 'Email';

  @override
  String get status => 'Status';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordRule => 'At least 8 characters';

  @override
  String get repeatPassword => 'Repeat new password';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get pictureChanged => 'Profile picture changed';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notificationsHint =>
      'Shows notifications on this phone. Choose which ones below.';

  @override
  String get locationDenied => 'Location access was not allowed.';

  @override
  String get locationServiceOff => 'Location is turned off on your phone.';

  @override
  String get machineTranslated => 'Machine-translated';

  @override
  String get notificationsDenied => 'Notifications were not allowed.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get errorUsernameFormat =>
      'Username must be 3-30 letters, numbers, dots, dashes or underscores.';

  @override
  String get errorUsernameTaken => 'This username is already taken.';

  @override
  String get errorEmailInvalid =>
      'Enter an email address in the format name@example.com.';

  @override
  String get errorEmailTaken => 'This email is already in use.';

  @override
  String get errorStatusLong => 'Status can be at most 150 characters.';

  @override
  String get errorCurrentPassword => 'Current password is incorrect.';

  @override
  String get errorCurrentPasswordRequired => 'Enter your current password.';

  @override
  String get errorUsernameRequired => 'Enter your username.';

  @override
  String get errorPasswordRequired => 'Enter your password.';

  @override
  String fieldSaved(String field) {
    return '$field saved.';
  }

  @override
  String get errorPasswordMatch => 'Passwords don\'t match.';

  @override
  String get errorPasswordShort => 'Password must be at least 8 characters.';

  @override
  String get errorPictureLarge => 'Picture is too large (5 MB at most).';

  @override
  String get errorPictureType => 'Picture must be a JPEG or PNG.';

  @override
  String get errorSaveFailed =>
      'Couldn\'t save your changes. Please try again.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get myLocation => 'My location';

  @override
  String get theatersLocationHint =>
      'Turn on location to see theaters near you.';

  @override
  String get locationUnavailable =>
      'Couldn\'t find your location. Check that location is on.';

  @override
  String get noTheatersFound => 'No theaters found.';

  @override
  String get theaterSearchFailed =>
      'Couldn\'t search for theaters. Please try again.';

  @override
  String get news => 'News';

  @override
  String get noNews => 'No news yet.';

  @override
  String get newsLoadFailed => 'Couldn\'t load the news. Please try again.';

  @override
  String get readFullArticle => 'Read full article';

  @override
  String get linkOpenFailed => 'Couldn\'t open the link.';

  @override
  String get open => 'Open';

  @override
  String get tryAgain => 'Try again';

  @override
  String get push => 'Push';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get notificationsLoadFailed =>
      'Couldn\'t load notifications. Please try again.';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get notificationSettingsFailed =>
      'Couldn\'t load your notification settings.';

  @override
  String get phoneNotificationsOff =>
      'Notifications are off on this phone, so the ones you turn on below only show in the app\'s Notifications screen.';

  @override
  String get notificationTypesHint =>
      'Push notifications also show in the app\'s Notifications screen.';

  @override
  String get alwaysEmailed => 'Always emailed';

  @override
  String get notifTypeNews => 'News';

  @override
  String get notifTypeNewsHint =>
      'A summary of new articles, at most every few hours';

  @override
  String get notifTypeNewFollower => 'New followers';

  @override
  String get notifTypeNewFollowerHint => 'When someone starts following you';

  @override
  String get notifTypeReviewLiked => 'Likes on your reviews';

  @override
  String get notifTypeReviewLikedHint =>
      'When someone likes one of your reviews';

  @override
  String get notifTypeReviewApproved => 'Approved reviews';

  @override
  String get notifTypeReviewApprovedHint =>
      'When your review is approved and becomes public';

  @override
  String get notifTypeReviewRejected => 'Rejected reviews';

  @override
  String get notifTypeReviewRejectedHint =>
      'When your review is removed for not following the guidelines';

  @override
  String get notifTypeWatchlistRelease => 'Watchlist releases';

  @override
  String get notifTypeWatchlistReleaseHint =>
      'When something on your watchlist comes out';

  @override
  String get notifTypePasswordChanged => 'Password changes';

  @override
  String get notifTypePasswordChangedHint =>
      'Always emailed, to keep your account safe';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordHint =>
      'Enter your username or email and we\'ll email you a 6-digit code for choosing a new password.';

  @override
  String get usernameOrEmail => 'Username or email';

  @override
  String get send => 'Send';

  @override
  String get resetCodeSent =>
      'If that account exists, a code is on its way to its email.';

  @override
  String get resetPasswordTitle => 'New password';

  @override
  String resetCodeHint(String account) {
    return 'Enter the 6-digit code we emailed to $account and choose a new password. The code is valid for 15 minutes.';
  }

  @override
  String get resetCode => 'Code from the email';

  @override
  String get setNewPassword => 'Set new password';

  @override
  String get sendNewCode => 'Send a new code';

  @override
  String get haveResetCode => 'I already have a code';

  @override
  String get errorResetCodeFormat => 'Enter the 6-digit code from the email.';

  @override
  String get errorResetCodeInvalid => 'The code is wrong or has expired.';

  @override
  String get errorResetCodeTooManyTries =>
      'Too many wrong codes. Send a new one.';

  @override
  String get passwordResetDone =>
      'Password changed. Log in with your new password.';

  @override
  String get errorUsernameOrEmailRequired => 'Enter your username or email.';

  @override
  String get next => 'Next';

  @override
  String get signUp => 'Sign up';

  @override
  String get createAccount => 'Create account';

  @override
  String get noAccountSignUp => 'Don\'t have an account? Sign up';

  @override
  String get haveAccountLogIn => 'Already have an account? Log in';

  @override
  String get repeatPasswordSignUp => 'Repeat password';

  @override
  String get orSeparator => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get googleNotConfigured =>
      'Google sign-in isn\'t available right now.';

  @override
  String get googleSignInFailed => 'Google sign-in failed. Please try again.';

  @override
  String get signUpFailed => 'Couldn\'t create the account. Please try again.';

  @override
  String get watchTrailer => 'Watch trailer';

  @override
  String get noTrailer => 'No trailer available.';

  @override
  String get couldNotOpenLink => 'Couldn\'t open the link.';

  @override
  String get watchOn => 'Watch on';

  @override
  String get watchOnNone => 'Not available to stream yet.';

  @override
  String get watchTypeFree => 'Free';

  @override
  String get watchTypeAds => 'With ads';

  @override
  String get watchTypeRent => 'Rent';

  @override
  String get watchTypeBuy => 'Buy';

  @override
  String get noSimilarTitles => 'No similar titles yet.';

  @override
  String reasonBecauseFavorited(String title) {
    return 'Because you added $title to your favorites';
  }

  @override
  String reasonBecauseWatched(String title) {
    return 'Because you watched $title';
  }

  @override
  String reasonBecauseRated(String title, int rating) {
    return 'Because you rated $title $rating/10';
  }

  @override
  String reasonBecauseWatchlisted(String title) {
    return 'Because $title is on your watchlist';
  }

  @override
  String reasonSimilarUsers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users with taste like yours enjoyed this',
      one: 'A user with taste like yours enjoyed this',
    );
    return '$_temp0';
  }

  @override
  String reasonTopGenre(String genre) {
    return 'Because you mostly watch $genre';
  }

  @override
  String get reasonPopular => 'Popular with Trackster users';

  @override
  String get forYouEmpty => 'Nothing to recommend yet.';

  @override
  String get forYouLoadFailed => 'Couldn\'t load your recommendations.';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get markAsUnread => 'Mark as unread';

  @override
  String get statusRead => 'Read';

  @override
  String get statusUnread => 'Unread';

  @override
  String get notificationActions => 'Notification options';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutMessage =>
      'You\'ll need to log in again to use Trackster on this phone.';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get removedFromFavorites => 'Removed from favorites';

  @override
  String get favoritesRemoveFailed =>
      'Couldn\'t remove it from your favorites.';

  @override
  String get favoriteActions => 'Favorite options';

  @override
  String get undo => 'Undo';

  @override
  String get deleteReview => 'Delete review';

  @override
  String get deleteReviewTitle => 'Delete your review?';

  @override
  String get deleteReviewMessage =>
      'It will be removed for good. You can write a new one afterwards.';

  @override
  String get delete => 'Delete';

  @override
  String get reviewDeleted => 'Review deleted';

  @override
  String get reviewDeleteFailed => 'Couldn\'t delete your review.';

  @override
  String get reviewActions => 'Review options';

  @override
  String get activity => 'My activity';

  @override
  String get activityAll => 'All';

  @override
  String get activitySearchHint => 'Search by title';

  @override
  String get activityAddedToWatchlist => 'Added to watchlist';

  @override
  String get activityWroteReview => 'Wrote a review';

  @override
  String get activityAddedToFavorites => 'Added to favorites';

  @override
  String get activityEmpty =>
      'Nothing here yet. Titles you add to your watchlist or favorites, and reviews you write, show up here.';

  @override
  String get activityNoMatches => 'Nothing matches your search.';

  @override
  String get activityLoadFailed => 'Couldn\'t load your activity.';

  @override
  String activityAddedOn(String date) {
    return 'Added on $date';
  }

  @override
  String activityWrittenOn(String date) {
    return 'Written on $date';
  }

  @override
  String get activityStatus => 'Status';

  @override
  String get reviewPublished => 'Published';

  @override
  String get activityReactions => 'Reactions';

  @override
  String get activityNoRating => 'Not rated';

  @override
  String get activityFavoriteNote => 'This title is on your favorites list.';

  @override
  String get openTitle => 'Open title';

  @override
  String get movieType => 'Movie';

  @override
  String get tvShowType => 'TV show';

  @override
  String similarReasonShares(String items) {
    return 'Shares $items';
  }

  @override
  String get favouriteGenres => 'Favourite genres';

  @override
  String get favouriteGenresHint =>
      'Pick the genres you like. Your \"For you\" recommendations take them into account.';

  @override
  String get favouriteGenresSaved => 'Favourite genres saved';

  @override
  String favouriteGenresLimit(int max) {
    return 'Pick at most $max genres.';
  }

  @override
  String get favouriteGenresLoadFailed => 'Couldn\'t load the genres.';

  @override
  String get favouriteGenresSaveFailed =>
      'Couldn\'t save your favourite genres.';

  @override
  String reasonPreferredGenre(String genre) {
    return 'Because you like $genre';
  }

  @override
  String get birthDate => 'Birth date';

  @override
  String birthDateValue(String value) {
    return 'Birth date: $value';
  }

  @override
  String get gender => 'Gender';

  @override
  String genderValue(String value) {
    return 'Gender: $value';
  }

  @override
  String get notSet => 'not set';

  @override
  String get preferNotToSay => 'Prefer not to say';

  @override
  String get clearBirthDate => 'Remove birth date';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderOther => 'Other';

  @override
  String profileSaveFailed(String error) {
    return 'Couldn\'t save your profile: $error';
  }

  @override
  String get gendersLoadFailed => 'Couldn\'t load the list of genders.';
}
