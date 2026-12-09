import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bs.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bs'),
    Locale('en'),
  ];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @watchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get watchlist;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @theaters.
  ///
  /// In en, this message translates to:
  /// **'Theaters'**
  String get theaters;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @followerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} follower} other{{count} followers}}'**
  String followerCount(int count);

  /// No description provided for @followingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} following'**
  String followingCount(int count);

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @invalidLogin.
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password.'**
  String get invalidLogin;

  /// No description provided for @cannotConnect.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server. Please try again.'**
  String get cannotConnect;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @serverErrorSuffix.
  ///
  /// In en, this message translates to:
  /// **'The server ran into a problem; please try again later.'**
  String get serverErrorSuffix;

  /// No description provided for @accountBanned.
  ///
  /// In en, this message translates to:
  /// **'This account has been banned.'**
  String get accountBanned;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noMedia.
  ///
  /// In en, this message translates to:
  /// **'No media items available.'**
  String get noMedia;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @trendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get trendingNow;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @noUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming titles announced yet.'**
  String get noUpcoming;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get forYou;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @actorProfile.
  ///
  /// In en, this message translates to:
  /// **'Actor Profile'**
  String get actorProfile;

  /// No description provided for @actorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Actor not found'**
  String get actorNotFound;

  /// No description provided for @born.
  ///
  /// In en, this message translates to:
  /// **'Born: {date}'**
  String born(Object date);

  /// No description provided for @biography.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get biography;

  /// No description provided for @noBiography.
  ///
  /// In en, this message translates to:
  /// **'No biography available.'**
  String get noBiography;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites added yet!'**
  String get noFavorites;

  /// No description provided for @alsoBy.
  ///
  /// In en, this message translates to:
  /// **'also by {names}'**
  String alsoBy(Object names);

  /// No description provided for @followListError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this list. Please try again.'**
  String get followListError;

  /// No description provided for @noFollowers.
  ///
  /// In en, this message translates to:
  /// **'No followers yet!'**
  String get noFollowers;

  /// No description provided for @notFollowingAnyone.
  ///
  /// In en, this message translates to:
  /// **'You\'re not following anyone yet!'**
  String get notFollowingAnyone;

  /// No description provided for @failedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data: {error}'**
  String failedToLoad(Object error);

  /// No description provided for @alreadyReviewed.
  ///
  /// In en, this message translates to:
  /// **'You have already reviewed this title.'**
  String get alreadyReviewed;

  /// No description provided for @reactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your reaction.'**
  String get reactionFailed;

  /// No description provided for @mediaNotFound.
  ///
  /// In en, this message translates to:
  /// **'Media details not found.'**
  String get mediaNotFound;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites!'**
  String get addedToFavorites;

  /// No description provided for @alreadyInFavorites.
  ///
  /// In en, this message translates to:
  /// **'Already in favorites!'**
  String get alreadyInFavorites;

  /// No description provided for @favoritesFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add to favorites.'**
  String get favoritesFailed;

  /// No description provided for @addedToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Added to watchlist!'**
  String get addedToWatchlist;

  /// No description provided for @alreadyInWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Already in watchlist!'**
  String get alreadyInWatchlist;

  /// No description provided for @watchlistAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add to watchlist.'**
  String get watchlistAddFailed;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get noDescription;

  /// No description provided for @unknownRole.
  ///
  /// In en, this message translates to:
  /// **'Unknown Role'**
  String get unknownRole;

  /// No description provided for @castAndCrew.
  ///
  /// In en, this message translates to:
  /// **'Cast and Crew'**
  String get castAndCrew;

  /// No description provided for @moreLikeThis.
  ///
  /// In en, this message translates to:
  /// **'More like this'**
  String get moreLikeThis;

  /// No description provided for @titlePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titlePlaceholder;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @sortTop.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get sortTop;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Most Recent'**
  String get sortRecent;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeReview;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first!'**
  String get noReviews;

  /// No description provided for @anonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymous;

  /// No description provided for @reviewBy.
  ///
  /// In en, this message translates to:
  /// **'By: {username}'**
  String reviewBy(Object username);

  /// No description provided for @reviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Review submitted. It will be public once an admin approves it.'**
  String get reviewSubmitted;

  /// No description provided for @reviewPending.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get reviewPending;

  /// No description provided for @reviewPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this until an admin approves it.'**
  String get reviewPendingNote;

  /// No description provided for @reviewRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get reviewRejected;

  /// No description provided for @reviewRejectedNote.
  ///
  /// In en, this message translates to:
  /// **'An admin rejected this review: {reason}. Only you can see it. Delete it to write a new one.'**
  String reviewRejectedNote(String reason);

  /// No description provided for @reviewAfterRelease.
  ///
  /// In en, this message translates to:
  /// **'You can review this once it\'s out, on {date}.'**
  String reviewAfterRelease(String date);

  /// No description provided for @showMoreReviews.
  ///
  /// In en, this message translates to:
  /// **'Show more reviews'**
  String get showMoreReviews;

  /// No description provided for @reviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit review'**
  String get reviewFailed;

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// No description provided for @selectRating.
  ///
  /// In en, this message translates to:
  /// **'Select a rating to submit'**
  String get selectRating;

  /// No description provided for @leaveReview.
  ///
  /// In en, this message translates to:
  /// **'Leave a review'**
  String get leaveReview;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add comment'**
  String get addComment;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @statsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your stats. Please try again.'**
  String get statsError;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Finish a movie or start a TV show to see your stats!'**
  String get statsEmpty;

  /// No description provided for @totalWatchTime.
  ///
  /// In en, this message translates to:
  /// **'Total time watching'**
  String get totalWatchTime;

  /// No description provided for @topGenre.
  ///
  /// In en, this message translates to:
  /// **'Top Genre'**
  String get topGenre;

  /// No description provided for @topGenres.
  ///
  /// In en, this message translates to:
  /// **'Top {count} Genres'**
  String topGenres(int count);

  /// No description provided for @typeOfMedia.
  ///
  /// In en, this message translates to:
  /// **'Type of Media'**
  String get typeOfMedia;

  /// No description provided for @movies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get movies;

  /// No description provided for @tvShows.
  ///
  /// In en, this message translates to:
  /// **'TV Shows'**
  String get tvShows;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} hour} other{{count} hours}}'**
  String hours(int count);

  /// No description provided for @yourWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist'**
  String get yourWatchlist;

  /// No description provided for @watchlistItem.
  ///
  /// In en, this message translates to:
  /// **'Watchlist item'**
  String get watchlistItem;

  /// No description provided for @removedFromWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Removed from watchlist'**
  String get removedFromWatchlist;

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {state}'**
  String movedTo(Object state);

  /// No description provided for @watchlistUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your watchlist.'**
  String get watchlistUpdateFailed;

  /// No description provided for @moveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get moveTo;

  /// No description provided for @currentState.
  ///
  /// In en, this message translates to:
  /// **'current'**
  String get currentState;

  /// No description provided for @removeFromWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from watchlist'**
  String get removeFromWatchlist;

  /// No description provided for @removeFromWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from your watchlist?'**
  String removeFromWatchlistTitle(String title);

  /// No description provided for @removeFromWatchlistMessage.
  ///
  /// In en, this message translates to:
  /// **'Its watch status is lost. You can add it again later.'**
  String get removeFromWatchlistMessage;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noMoviesInCategory.
  ///
  /// In en, this message translates to:
  /// **'No movies in this category!'**
  String get noMoviesInCategory;

  /// No description provided for @noShowsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No TV shows in this category!'**
  String get noShowsInCategory;

  /// No description provided for @unknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Unknown Title'**
  String get unknownTitle;

  /// No description provided for @moveOrRemove.
  ///
  /// In en, this message translates to:
  /// **'Move or remove'**
  String get moveOrRemove;

  /// No description provided for @statePlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get statePlanning;

  /// No description provided for @stateWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get stateWatching;

  /// No description provided for @stateFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get stateFinished;

  /// No description provided for @scanACode.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get scanACode;

  /// No description provided for @scanInstructions.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at another user\'s code to follow them'**
  String get scanInstructions;

  /// No description provided for @nowFollowing.
  ///
  /// In en, this message translates to:
  /// **'You\'re now following {name}!'**
  String nowFollowing(Object name);

  /// No description provided for @unfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollow;

  /// No description provided for @unfollowTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfollow {name}?'**
  String unfollowTitle(Object name);

  /// No description provided for @unfollowMessage.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be told. To follow them again, scan their code.'**
  String get unfollowMessage;

  /// No description provided for @unfollowed.
  ///
  /// In en, this message translates to:
  /// **'You no longer follow {name}.'**
  String unfollowed(Object name);

  /// No description provided for @unfollowFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unfollow them. Try again.'**
  String get unfollowFailed;

  /// No description provided for @alreadyFollow.
  ///
  /// In en, this message translates to:
  /// **'You already follow {name}.'**
  String alreadyFollow(Object name);

  /// No description provided for @ownCode.
  ///
  /// In en, this message translates to:
  /// **'This is your own code.'**
  String get ownCode;

  /// No description provided for @notTracksterCode.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a Trackster code.'**
  String get notTracksterCode;

  /// No description provided for @followFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t follow this user. Please try again.'**
  String get followFailed;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @allowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in your phone settings to scan codes.'**
  String get allowCamera;

  /// No description provided for @cameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the camera.'**
  String get cameraFailed;

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String joined(Object date);

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// No description provided for @usernameValue.
  ///
  /// In en, this message translates to:
  /// **'Username: {value}'**
  String usernameValue(Object value);

  /// No description provided for @emailValue.
  ///
  /// In en, this message translates to:
  /// **'Email: {value}'**
  String emailValue(Object value);

  /// No description provided for @addStatus.
  ///
  /// In en, this message translates to:
  /// **'Add status'**
  String get addStatus;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changeProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'Change profile picture'**
  String get changeProfilePicture;

  /// No description provided for @changeUsername.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get changeUsername;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @changeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get changeStatus;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRule;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get repeatPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @pictureChanged.
  ///
  /// In en, this message translates to:
  /// **'Profile picture changed'**
  String get pictureChanged;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Shows notifications on this phone. Choose which ones below.'**
  String get notificationsHint;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access was not allowed.'**
  String get locationDenied;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on your phone.'**
  String get locationServiceOff;

  /// No description provided for @machineTranslated.
  ///
  /// In en, this message translates to:
  /// **'Machine-translated'**
  String get machineTranslated;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications were not allowed.'**
  String get notificationsDenied;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @errorUsernameFormat.
  ///
  /// In en, this message translates to:
  /// **'Username must be 3-30 letters, numbers, dots, dashes or underscores.'**
  String get errorUsernameFormat;

  /// No description provided for @errorUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get errorUsernameTaken;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address in the format name@example.com.'**
  String get errorEmailInvalid;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use.'**
  String get errorEmailTaken;

  /// No description provided for @errorStatusLong.
  ///
  /// In en, this message translates to:
  /// **'Status can be at most 150 characters.'**
  String get errorStatusLong;

  /// No description provided for @errorCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get errorCurrentPassword;

  /// No description provided for @errorCurrentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get errorCurrentPasswordRequired;

  /// No description provided for @errorUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username.'**
  String get errorUsernameRequired;

  /// No description provided for @errorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get errorPasswordRequired;

  /// No description provided for @fieldSaved.
  ///
  /// In en, this message translates to:
  /// **'{field} saved.'**
  String fieldSaved(String field);

  /// No description provided for @errorPasswordMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get errorPasswordMatch;

  /// No description provided for @errorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get errorPasswordShort;

  /// No description provided for @errorPictureLarge.
  ///
  /// In en, this message translates to:
  /// **'Picture is too large (5 MB at most).'**
  String get errorPictureLarge;

  /// No description provided for @errorPictureType.
  ///
  /// In en, this message translates to:
  /// **'Picture must be a JPEG or PNG.'**
  String get errorPictureType;

  /// No description provided for @errorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your changes. Please try again.'**
  String get errorSaveFailed;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @theatersLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see theaters near you.'**
  String get theatersLocationHint;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your location. Check that location is on.'**
  String get locationUnavailable;

  /// No description provided for @noTheatersFound.
  ///
  /// In en, this message translates to:
  /// **'No theaters found.'**
  String get noTheatersFound;

  /// No description provided for @theaterSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search for theaters. Please try again.'**
  String get theaterSearchFailed;

  /// No description provided for @news.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get news;

  /// No description provided for @noNews.
  ///
  /// In en, this message translates to:
  /// **'No news yet.'**
  String get noNews;

  /// No description provided for @newsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the news. Please try again.'**
  String get newsLoadFailed;

  /// No description provided for @readFullArticle.
  ///
  /// In en, this message translates to:
  /// **'Read full article'**
  String get readFullArticle;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get linkOpenFailed;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @push.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get push;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications. Please try again.'**
  String get notificationsLoadFailed;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @notificationSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your notification settings.'**
  String get notificationSettingsFailed;

  /// No description provided for @phoneNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off on this phone, so the ones you turn on below only show in the app\'s Notifications screen.'**
  String get phoneNotificationsOff;

  /// No description provided for @notificationTypesHint.
  ///
  /// In en, this message translates to:
  /// **'Push notifications also show in the app\'s Notifications screen.'**
  String get notificationTypesHint;

  /// No description provided for @alwaysEmailed.
  ///
  /// In en, this message translates to:
  /// **'Always emailed'**
  String get alwaysEmailed;

  /// No description provided for @notifTypeNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get notifTypeNews;

  /// No description provided for @notifTypeNewsHint.
  ///
  /// In en, this message translates to:
  /// **'A summary of new articles, at most every few hours'**
  String get notifTypeNewsHint;

  /// No description provided for @notifTypeNewFollower.
  ///
  /// In en, this message translates to:
  /// **'New followers'**
  String get notifTypeNewFollower;

  /// No description provided for @notifTypeNewFollowerHint.
  ///
  /// In en, this message translates to:
  /// **'When someone starts following you'**
  String get notifTypeNewFollowerHint;

  /// No description provided for @notifTypeReviewLiked.
  ///
  /// In en, this message translates to:
  /// **'Likes on your reviews'**
  String get notifTypeReviewLiked;

  /// No description provided for @notifTypeReviewLikedHint.
  ///
  /// In en, this message translates to:
  /// **'When someone likes one of your reviews'**
  String get notifTypeReviewLikedHint;

  /// No description provided for @notifTypeReviewApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved reviews'**
  String get notifTypeReviewApproved;

  /// No description provided for @notifTypeReviewApprovedHint.
  ///
  /// In en, this message translates to:
  /// **'When your review is approved and becomes public'**
  String get notifTypeReviewApprovedHint;

  /// No description provided for @notifTypeReviewRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected reviews'**
  String get notifTypeReviewRejected;

  /// No description provided for @notifTypeReviewRejectedHint.
  ///
  /// In en, this message translates to:
  /// **'When your review is removed for not following the guidelines'**
  String get notifTypeReviewRejectedHint;

  /// No description provided for @notifTypeWatchlistRelease.
  ///
  /// In en, this message translates to:
  /// **'Watchlist releases'**
  String get notifTypeWatchlistRelease;

  /// No description provided for @notifTypeWatchlistReleaseHint.
  ///
  /// In en, this message translates to:
  /// **'When something on your watchlist comes out'**
  String get notifTypeWatchlistReleaseHint;

  /// No description provided for @notifTypePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changes'**
  String get notifTypePasswordChanged;

  /// No description provided for @notifTypePasswordChangedHint.
  ///
  /// In en, this message translates to:
  /// **'Always emailed, to keep your account safe'**
  String get notifTypePasswordChangedHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email and we\'ll email you a 6-digit code for choosing a new password.'**
  String get forgotPasswordHint;

  /// No description provided for @usernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get usernameOrEmail;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @resetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If that account exists, a code is on its way to its email.'**
  String get resetCodeSent;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetPasswordTitle;

  /// No description provided for @resetCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we emailed to {account} and choose a new password. The code is valid for 15 minutes.'**
  String resetCodeHint(String account);

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get resetCode;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get setNewPassword;

  /// No description provided for @sendNewCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get sendNewCode;

  /// No description provided for @haveResetCode.
  ///
  /// In en, this message translates to:
  /// **'I already have a code'**
  String get haveResetCode;

  /// No description provided for @errorResetCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from the email.'**
  String get errorResetCodeFormat;

  /// No description provided for @errorResetCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired.'**
  String get errorResetCodeInvalid;

  /// No description provided for @errorResetCodeTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Send a new one.'**
  String get errorResetCodeTooManyTries;

  /// No description provided for @passwordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Log in with your new password.'**
  String get passwordResetDone;

  /// No description provided for @errorUsernameOrEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email.'**
  String get errorUsernameOrEmailRequired;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @noAccountSignUp.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get noAccountSignUp;

  /// No description provided for @haveAccountLogIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccountLogIn;

  /// No description provided for @repeatPasswordSignUp.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPasswordSignUp;

  /// No description provided for @orSeparator.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orSeparator;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @googleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t available right now.'**
  String get googleNotConfigured;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get googleSignInFailed;

  /// No description provided for @signUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the account. Please try again.'**
  String get signUpFailed;

  /// No description provided for @watchTrailer.
  ///
  /// In en, this message translates to:
  /// **'Watch trailer'**
  String get watchTrailer;

  /// No description provided for @noTrailer.
  ///
  /// In en, this message translates to:
  /// **'No trailer available.'**
  String get noTrailer;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get couldNotOpenLink;

  /// No description provided for @watchOn.
  ///
  /// In en, this message translates to:
  /// **'Watch on'**
  String get watchOn;

  /// No description provided for @watchOnNone.
  ///
  /// In en, this message translates to:
  /// **'Not available to stream yet.'**
  String get watchOnNone;

  /// No description provided for @watchTypeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get watchTypeFree;

  /// No description provided for @watchTypeAds.
  ///
  /// In en, this message translates to:
  /// **'With ads'**
  String get watchTypeAds;

  /// No description provided for @watchTypeRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get watchTypeRent;

  /// No description provided for @watchTypeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get watchTypeBuy;

  /// No description provided for @noSimilarTitles.
  ///
  /// In en, this message translates to:
  /// **'No similar titles yet.'**
  String get noSimilarTitles;

  /// No description provided for @reasonBecauseFavorited.
  ///
  /// In en, this message translates to:
  /// **'Because you added {title} to your favorites'**
  String reasonBecauseFavorited(String title);

  /// No description provided for @reasonBecauseWatched.
  ///
  /// In en, this message translates to:
  /// **'Because you watched {title}'**
  String reasonBecauseWatched(String title);

  /// No description provided for @reasonBecauseRated.
  ///
  /// In en, this message translates to:
  /// **'Because you rated {title} {rating}/10'**
  String reasonBecauseRated(String title, int rating);

  /// No description provided for @reasonBecauseWatchlisted.
  ///
  /// In en, this message translates to:
  /// **'Because {title} is on your watchlist'**
  String reasonBecauseWatchlisted(String title);

  /// No description provided for @reasonSimilarUsers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{A user with taste like yours enjoyed this} other{{count} users with taste like yours enjoyed this}}'**
  String reasonSimilarUsers(int count);

  /// No description provided for @reasonTopGenre.
  ///
  /// In en, this message translates to:
  /// **'Because you mostly watch {genre}'**
  String reasonTopGenre(String genre);

  /// No description provided for @reasonPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular with Trackster users'**
  String get reasonPopular;

  /// No description provided for @forYouEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to recommend yet.'**
  String get forYouEmpty;

  /// No description provided for @forYouLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your recommendations.'**
  String get forYouLoadFailed;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsRead;

  /// No description provided for @markAsUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get markAsUnread;

  /// No description provided for @statusRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get statusRead;

  /// No description provided for @statusUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get statusUnread;

  /// No description provided for @notificationActions.
  ///
  /// In en, this message translates to:
  /// **'Notification options'**
  String get notificationActions;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to log in again to use Trackster on this phone.'**
  String get signOutMessage;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// No description provided for @favoritesRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove it from your favorites.'**
  String get favoritesRemoveFailed;

  /// No description provided for @favoriteActions.
  ///
  /// In en, this message translates to:
  /// **'Favorite options'**
  String get favoriteActions;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @deleteReview.
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get deleteReview;

  /// No description provided for @deleteReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your review?'**
  String get deleteReviewTitle;

  /// No description provided for @deleteReviewMessage.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for good. You can write a new one afterwards.'**
  String get deleteReviewMessage;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @reviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Review deleted'**
  String get reviewDeleted;

  /// No description provided for @reviewDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your review.'**
  String get reviewDeleteFailed;

  /// No description provided for @reviewActions.
  ///
  /// In en, this message translates to:
  /// **'Review options'**
  String get reviewActions;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'My activity'**
  String get activity;

  /// No description provided for @activityAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get activityAll;

  /// No description provided for @activitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by title'**
  String get activitySearchHint;

  /// No description provided for @activityAddedToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Added to watchlist'**
  String get activityAddedToWatchlist;

  /// No description provided for @activityWroteReview.
  ///
  /// In en, this message translates to:
  /// **'Wrote a review'**
  String get activityWroteReview;

  /// No description provided for @activityAddedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get activityAddedToFavorites;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Titles you add to your watchlist or favorites, and reviews you write, show up here.'**
  String get activityEmpty;

  /// No description provided for @activityNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search.'**
  String get activityNoMatches;

  /// No description provided for @activityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your activity.'**
  String get activityLoadFailed;

  /// No description provided for @activityAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added on {date}'**
  String activityAddedOn(String date);

  /// No description provided for @activityWrittenOn.
  ///
  /// In en, this message translates to:
  /// **'Written on {date}'**
  String activityWrittenOn(String date);

  /// No description provided for @activityStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get activityStatus;

  /// No description provided for @reviewPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get reviewPublished;

  /// No description provided for @activityReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get activityReactions;

  /// No description provided for @activityNoRating.
  ///
  /// In en, this message translates to:
  /// **'Not rated'**
  String get activityNoRating;

  /// No description provided for @activityFavoriteNote.
  ///
  /// In en, this message translates to:
  /// **'This title is on your favorites list.'**
  String get activityFavoriteNote;

  /// No description provided for @openTitle.
  ///
  /// In en, this message translates to:
  /// **'Open title'**
  String get openTitle;

  /// No description provided for @movieType.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get movieType;

  /// No description provided for @tvShowType.
  ///
  /// In en, this message translates to:
  /// **'TV show'**
  String get tvShowType;

  /// No description provided for @similarReasonShares.
  ///
  /// In en, this message translates to:
  /// **'Shares {items}'**
  String similarReasonShares(String items);

  /// No description provided for @favouriteGenres.
  ///
  /// In en, this message translates to:
  /// **'Favourite genres'**
  String get favouriteGenres;

  /// No description provided for @favouriteGenresHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the genres you like. Your \"For you\" recommendations take them into account.'**
  String get favouriteGenresHint;

  /// No description provided for @favouriteGenresSaved.
  ///
  /// In en, this message translates to:
  /// **'Favourite genres saved'**
  String get favouriteGenresSaved;

  /// No description provided for @favouriteGenresLimit.
  ///
  /// In en, this message translates to:
  /// **'Pick at most {max} genres.'**
  String favouriteGenresLimit(int max);

  /// No description provided for @favouriteGenresLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the genres.'**
  String get favouriteGenresLoadFailed;

  /// No description provided for @favouriteGenresSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your favourite genres.'**
  String get favouriteGenresSaveFailed;

  /// No description provided for @reasonPreferredGenre.
  ///
  /// In en, this message translates to:
  /// **'Because you like {genre}'**
  String reasonPreferredGenre(String genre);

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get birthDate;

  /// No description provided for @birthDateValue.
  ///
  /// In en, this message translates to:
  /// **'Birth date: {value}'**
  String birthDateValue(String value);

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @genderValue.
  ///
  /// In en, this message translates to:
  /// **'Gender: {value}'**
  String genderValue(String value);

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get notSet;

  /// No description provided for @preferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get preferNotToSay;

  /// No description provided for @clearBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Remove birth date'**
  String get clearBirthDate;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your profile: {error}'**
  String profileSaveFailed(String error);

  /// No description provided for @gendersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the list of genders.'**
  String get gendersLoadFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bs', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bs':
      return AppLocalizationsBs();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
