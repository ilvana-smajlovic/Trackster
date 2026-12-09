// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bosnian (`bs`).
class AppLocalizationsBs extends AppLocalizations {
  AppLocalizationsBs([String locale = 'bs']) : super(locale);

  @override
  String get home => 'Početna';

  @override
  String get favorites => 'Omiljeno';

  @override
  String get watchlist => 'Lista za gledanje';

  @override
  String get stats => 'Statistika';

  @override
  String get theaters => 'Kina';

  @override
  String get notifications => 'Obavijesti';

  @override
  String get settings => 'Postavke';

  @override
  String get followers => 'Pratioci';

  @override
  String get following => 'Pratim';

  @override
  String followerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pratilaca',
      few: '$count pratioca',
      one: '$count pratilac',
    );
    return '$_temp0';
  }

  @override
  String followingCount(int count) {
    return 'Pratim: $count';
  }

  @override
  String get login => 'Prijava';

  @override
  String get username => 'Korisničko ime';

  @override
  String get password => 'Lozinka';

  @override
  String get invalidLogin => 'Pogrešno korisničko ime ili lozinka.';

  @override
  String get cannotConnect =>
      'Povezivanje sa serverom nije uspjelo. Pokušaj ponovo.';

  @override
  String get sessionExpired => 'Tvoja sesija je istekla. Prijavi se ponovo.';

  @override
  String get serverErrorSuffix =>
      'Server je naišao na problem; pokušaj ponovo kasnije.';

  @override
  String get accountBanned => 'Ovaj račun je blokiran.';

  @override
  String get search => 'Pretraga';

  @override
  String get noMedia => 'Nema dostupnih naslova.';

  @override
  String get untitled => 'Bez naslova';

  @override
  String get trendingNow => 'Trenutno popularno';

  @override
  String get comingSoon => 'Uskoro';

  @override
  String get noUpcoming => 'Još nema najavljenih naslova.';

  @override
  String get forYou => 'Za tebe';

  @override
  String get noResults => 'Nema rezultata';

  @override
  String get unknown => 'Nepoznato';

  @override
  String get actorProfile => 'Profil glumca';

  @override
  String get actorNotFound => 'Glumac nije pronađen';

  @override
  String born(Object date) {
    return 'Datum rođenja: $date';
  }

  @override
  String get biography => 'Biografija';

  @override
  String get noBiography => 'Biografija nije dostupna.';

  @override
  String get noFavorites => 'Još nema omiljenih naslova!';

  @override
  String alsoBy(Object names) {
    return 'također: $names';
  }

  @override
  String get followListError =>
      'Učitavanje liste nije uspjelo. Pokušaj ponovo.';

  @override
  String get noFollowers => 'Još nema pratilaca!';

  @override
  String get notFollowingAnyone => 'Još nikoga ne pratiš!';

  @override
  String failedToLoad(Object error) {
    return 'Učitavanje podataka nije uspjelo: $error';
  }

  @override
  String get alreadyReviewed => 'Već si ocijenio/la ovaj naslov.';

  @override
  String get reactionFailed => 'Reakcija nije sačuvana.';

  @override
  String get mediaNotFound => 'Detalji naslova nisu pronađeni.';

  @override
  String get addedToFavorites => 'Dodano u omiljeno!';

  @override
  String get alreadyInFavorites => 'Već je u omiljenom!';

  @override
  String get favoritesFailed => 'Dodavanje u omiljeno nije uspjelo.';

  @override
  String get addedToWatchlist => 'Dodano na listu za gledanje!';

  @override
  String get alreadyInWatchlist => 'Već je na listi za gledanje!';

  @override
  String get watchlistAddFailed =>
      'Dodavanje na listu za gledanje nije uspjelo.';

  @override
  String get noDescription => 'Opis nije dostupan.';

  @override
  String get unknownRole => 'Nepoznata uloga';

  @override
  String get castAndCrew => 'Glumci i ekipa';

  @override
  String get moreLikeThis => 'Slični naslovi';

  @override
  String get titlePlaceholder => 'Naslov';

  @override
  String get reviews => 'Recenzije';

  @override
  String get sortTop => 'Popularno';

  @override
  String get sortRecent => 'Najnovije';

  @override
  String get writeReview => 'Napiši recenziju';

  @override
  String get noReviews => 'Još nema recenzija. Budi prvi/a!';

  @override
  String get anonymous => 'Anonimno';

  @override
  String reviewBy(Object username) {
    return 'Autor: $username';
  }

  @override
  String get reviewSubmitted =>
      'Recenzija je poslana. Bit će javna kada je administrator odobri.';

  @override
  String get reviewPending => 'Na pregledu';

  @override
  String get reviewPendingNote =>
      'Samo ti vidiš ovu recenziju dok je admin ne odobri.';

  @override
  String get reviewRejected => 'Odbijeno';

  @override
  String reviewRejectedNote(String reason) {
    return 'Admin je odbio ovu recenziju: $reason. Samo je ti vidiš. Obriši je da napišeš novu.';
  }

  @override
  String reviewAfterRelease(String date) {
    return 'Ovaj naslov možeš ocijeniti kad izađe, $date.';
  }

  @override
  String get showMoreReviews => 'Prikaži još recenzija';

  @override
  String get reviewFailed => 'Slanje recenzije nije uspjelo';

  @override
  String get yourRating => 'Tvoja ocjena';

  @override
  String get selectRating => 'Odaberi ocjenu za slanje';

  @override
  String get leaveReview => 'Ostavi recenziju';

  @override
  String get addComment => 'Dodaj komentar';

  @override
  String get submit => 'Pošalji';

  @override
  String get statsError =>
      'Učitavanje statistike nije uspjelo. Pokušaj ponovo.';

  @override
  String get statsEmpty =>
      'Završi film ili počni gledati seriju da vidiš svoju statistiku!';

  @override
  String get totalWatchTime => 'Ukupno vrijeme gledanja';

  @override
  String get topGenre => 'Najgledaniji žanr';

  @override
  String topGenres(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Top $count žanrova',
      few: 'Top $count žanra',
      one: 'Top $count žanr',
    );
    return '$_temp0';
  }

  @override
  String get typeOfMedia => 'Vrsta sadržaja';

  @override
  String get movies => 'Filmovi';

  @override
  String get tvShows => 'Serije';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dana',
      one: '$count dan',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sati',
      few: '$count sata',
      one: '$count sat',
    );
    return '$_temp0';
  }

  @override
  String get yourWatchlist => 'Tvoja lista za gledanje';

  @override
  String get watchlistItem => 'Stavka liste';

  @override
  String get removedFromWatchlist => 'Uklonjeno s liste za gledanje';

  @override
  String movedTo(Object state) {
    return 'Premješteno: $state';
  }

  @override
  String get watchlistUpdateFailed => 'Ažuriranje liste nije uspjelo.';

  @override
  String get moveTo => 'Premjesti u';

  @override
  String get currentState => 'trenutno';

  @override
  String get removeFromWatchlist => 'Ukloni s liste za gledanje';

  @override
  String removeFromWatchlistTitle(String title) {
    return 'Ukloniti \"$title\" s liste za gledanje?';
  }

  @override
  String get removeFromWatchlistMessage =>
      'Status gledanja se gubi. Možeš ga ponovo dodati kasnije.';

  @override
  String get remove => 'Ukloni';

  @override
  String get noMoviesInCategory => 'Nema filmova u ovoj kategoriji!';

  @override
  String get noShowsInCategory => 'Nema serija u ovoj kategoriji!';

  @override
  String get unknownTitle => 'Nepoznat naslov';

  @override
  String get moveOrRemove => 'Premjesti ili ukloni';

  @override
  String get statePlanning => 'Planirano';

  @override
  String get stateWatching => 'Gledam';

  @override
  String get stateFinished => 'Završeno';

  @override
  String get scanACode => 'Skeniraj kod';

  @override
  String get scanInstructions =>
      'Usmjeri kameru na kod drugog korisnika da ga pratiš';

  @override
  String nowFollowing(Object name) {
    return 'Sada pratiš korisnika $name!';
  }

  @override
  String get unfollow => 'Prestani pratiti';

  @override
  String unfollowTitle(Object name) {
    return 'Prestati pratiti korisnika $name?';
  }

  @override
  String get unfollowMessage =>
      'Korisnik neće biti obaviješten. Da ga ponovo pratiš, skeniraj njegov kod.';

  @override
  String unfollowed(Object name) {
    return 'Više ne pratiš korisnika $name.';
  }

  @override
  String get unfollowFailed => 'Praćenje nije prekinuto. Pokušaj ponovo.';

  @override
  String alreadyFollow(Object name) {
    return 'Već pratiš korisnika $name.';
  }

  @override
  String get ownCode => 'Ovo je tvoj kod.';

  @override
  String get notTracksterCode => 'Ovo nije Trackster kod.';

  @override
  String get followFailed => 'Praćenje korisnika nije uspjelo. Pokušaj ponovo.';

  @override
  String get ok => 'U redu';

  @override
  String get allowCamera =>
      'Dozvoli pristup kameri u postavkama telefona da možeš skenirati kodove.';

  @override
  String get cameraFailed => 'Pokretanje kamere nije uspjelo.';

  @override
  String joined(Object date) {
    return 'Pridružen/a: $date';
  }

  @override
  String get userNotFound => 'Korisnik nije pronađen';

  @override
  String usernameValue(Object value) {
    return 'Korisničko ime: $value';
  }

  @override
  String emailValue(Object value) {
    return 'Email: $value';
  }

  @override
  String get addStatus => 'Dodaj status';

  @override
  String get location => 'Lokacija';

  @override
  String get language => 'Jezik';

  @override
  String get changePassword => 'Promijeni lozinku';

  @override
  String get changeProfilePicture => 'Promijeni profilnu sliku';

  @override
  String get changeUsername => 'Promijeni korisničko ime';

  @override
  String get changeEmail => 'Promijeni email';

  @override
  String get changeStatus => 'Promijeni status';

  @override
  String get email => 'Email';

  @override
  String get status => 'Status';

  @override
  String get save => 'Sačuvaj';

  @override
  String get cancel => 'Otkaži';

  @override
  String get close => 'Zatvori';

  @override
  String get currentPassword => 'Trenutna lozinka';

  @override
  String get newPassword => 'Nova lozinka';

  @override
  String get passwordRule => 'Najmanje 8 znakova';

  @override
  String get repeatPassword => 'Ponovi novu lozinku';

  @override
  String get passwordChanged => 'Lozinka je promijenjena';

  @override
  String get pictureChanged => 'Profilna slika je promijenjena';

  @override
  String get allowNotifications => 'Dozvoli obavijesti';

  @override
  String get notificationsHint =>
      'Prikazuje obavijesti na ovom telefonu. Ispod biraš koje.';

  @override
  String get locationDenied => 'Pristup lokaciji nije dozvoljen.';

  @override
  String get locationServiceOff => 'Lokacija je isključena na telefonu.';

  @override
  String get machineTranslated => 'Mašinski prevedeno';

  @override
  String get notificationsDenied => 'Obavijesti nisu dozvoljene.';

  @override
  String get openSettings => 'Otvori postavke';

  @override
  String get errorUsernameFormat =>
      'Korisničko ime mora imati 3-30 slova, brojeva, tačaka, crtica ili donjih crta.';

  @override
  String get errorUsernameTaken => 'Ovo korisničko ime je već zauzeto.';

  @override
  String get errorEmailInvalid =>
      'Unesi email adresu u obliku ime@primjer.com.';

  @override
  String get errorEmailTaken => 'Ovaj email se već koristi.';

  @override
  String get errorStatusLong => 'Status može imati najviše 150 znakova.';

  @override
  String get errorCurrentPassword => 'Trenutna lozinka nije tačna.';

  @override
  String get errorCurrentPasswordRequired => 'Unesi trenutnu lozinku.';

  @override
  String get errorUsernameRequired => 'Unesi korisničko ime.';

  @override
  String get errorPasswordRequired => 'Unesi lozinku.';

  @override
  String fieldSaved(String field) {
    return 'Sačuvano: $field.';
  }

  @override
  String get errorPasswordMatch => 'Lozinke se ne podudaraju.';

  @override
  String get errorPasswordShort => 'Lozinka mora imati najmanje 8 znakova.';

  @override
  String get errorPictureLarge => 'Slika je prevelika (najviše 5 MB).';

  @override
  String get errorPictureType => 'Slika mora biti JPEG ili PNG.';

  @override
  String get errorSaveFailed => 'Čuvanje izmjena nije uspjelo. Pokušaj ponovo.';

  @override
  String get turnOn => 'Uključi';

  @override
  String get myLocation => 'Moja lokacija';

  @override
  String get theatersLocationHint =>
      'Uključi lokaciju da vidiš kina u blizini.';

  @override
  String get locationUnavailable =>
      'Lokacija nije pronađena. Provjeri je li lokacija uključena.';

  @override
  String get noTheatersFound => 'Nema pronađenih kina.';

  @override
  String get theaterSearchFailed =>
      'Pretraga kina nije uspjela. Pokušaj ponovo.';

  @override
  String get news => 'Vijesti';

  @override
  String get noNews => 'Još nema vijesti.';

  @override
  String get newsLoadFailed =>
      'Učitavanje vijesti nije uspjelo. Pokušaj ponovo.';

  @override
  String get readFullArticle => 'Pročitaj cijeli članak';

  @override
  String get linkOpenFailed => 'Link se ne može otvoriti.';

  @override
  String get open => 'Otvori';

  @override
  String get tryAgain => 'Pokušaj ponovo';

  @override
  String get push => 'Push';

  @override
  String get noNotifications => 'Još nema obavijesti.';

  @override
  String get notificationsLoadFailed =>
      'Učitavanje obavijesti nije uspjelo. Pokušaj ponovo.';

  @override
  String get markAllRead => 'Označi sve kao pročitano';

  @override
  String get notificationSettingsFailed =>
      'Učitavanje postavki obavijesti nije uspjelo.';

  @override
  String get phoneNotificationsOff =>
      'Obavijesti su isključene na ovom telefonu, pa se one koje uključiš ispod prikazuju samo na ekranu Obavijesti u aplikaciji.';

  @override
  String get notificationTypesHint =>
      'Push obavijesti se prikazuju i na ekranu Obavijesti u aplikaciji.';

  @override
  String get alwaysEmailed => 'Uvijek se šalje';

  @override
  String get notifTypeNews => 'Vijesti';

  @override
  String get notifTypeNewsHint =>
      'Pregled novih članaka, najviše svakih nekoliko sati';

  @override
  String get notifTypeNewFollower => 'Novi pratioci';

  @override
  String get notifTypeNewFollowerHint => 'Kada te neko počne pratiti';

  @override
  String get notifTypeReviewLiked => 'Lajkovi na recenzijama';

  @override
  String get notifTypeReviewLikedHint => 'Kada se nekome svidi tvoja recenzija';

  @override
  String get notifTypeReviewApproved => 'Odobrene recenzije';

  @override
  String get notifTypeReviewApprovedHint =>
      'Kada je tvoja recenzija odobrena i postane javna';

  @override
  String get notifTypeReviewRejected => 'Odbijene recenzije';

  @override
  String get notifTypeReviewRejectedHint =>
      'Kada je tvoja recenzija uklonjena jer krši pravila';

  @override
  String get notifTypeWatchlistRelease => 'Izlasci s liste za gledanje';

  @override
  String get notifTypeWatchlistReleaseHint =>
      'Kada nešto s tvoje liste za gledanje izađe';

  @override
  String get notifTypePasswordChanged => 'Promjene lozinke';

  @override
  String get notifTypePasswordChangedHint =>
      'Uvijek se šalje emailom, radi sigurnosti računa';

  @override
  String get forgotPassword => 'Zaboravljena lozinka?';

  @override
  String get forgotPasswordHint =>
      'Unesi korisničko ime ili email i poslat ćemo ti 6-cifreni kod za izbor nove lozinke.';

  @override
  String get usernameOrEmail => 'Korisničko ime ili email';

  @override
  String get send => 'Pošalji';

  @override
  String get resetCodeSent =>
      'Ako taj račun postoji, kod je poslan na njegov email.';

  @override
  String get resetPasswordTitle => 'Nova lozinka';

  @override
  String resetCodeHint(String account) {
    return 'Unesi 6-cifreni kod koji smo poslali za $account i izaberi novu lozinku. Kod važi 15 minuta.';
  }

  @override
  String get resetCode => 'Kod iz emaila';

  @override
  String get setNewPassword => 'Postavi novu lozinku';

  @override
  String get sendNewCode => 'Pošalji novi kod';

  @override
  String get haveResetCode => 'Već imam kod';

  @override
  String get errorResetCodeFormat => 'Unesi 6-cifreni kod iz emaila.';

  @override
  String get errorResetCodeInvalid => 'Kod nije tačan ili je istekao.';

  @override
  String get errorResetCodeTooManyTries =>
      'Previše pogrešnih kodova. Pošalji novi.';

  @override
  String get passwordResetDone =>
      'Lozinka je promijenjena. Prijavi se novom lozinkom.';

  @override
  String get errorUsernameOrEmailRequired => 'Unesi korisničko ime ili email.';

  @override
  String get next => 'Dalje';

  @override
  String get signUp => 'Registracija';

  @override
  String get createAccount => 'Kreiraj račun';

  @override
  String get noAccountSignUp => 'Nemaš račun? Registruj se';

  @override
  String get haveAccountLogIn => 'Već imaš račun? Prijavi se';

  @override
  String get repeatPasswordSignUp => 'Ponovi lozinku';

  @override
  String get orSeparator => 'ili';

  @override
  String get continueWithGoogle => 'Nastavi s Google računom';

  @override
  String get googleNotConfigured =>
      'Prijava putem Googlea trenutno nije dostupna.';

  @override
  String get googleSignInFailed =>
      'Prijava putem Googlea nije uspjela. Pokušaj ponovo.';

  @override
  String get signUpFailed => 'Kreiranje računa nije uspjelo. Pokušaj ponovo.';

  @override
  String get watchTrailer => 'Pogledaj trailer';

  @override
  String get noTrailer => 'Trailer nije dostupan.';

  @override
  String get couldNotOpenLink => 'Link se ne može otvoriti.';

  @override
  String get watchOn => 'Gledaj na';

  @override
  String get watchOnNone => 'Još nije dostupno za gledanje.';

  @override
  String get watchTypeFree => 'Besplatno';

  @override
  String get watchTypeAds => 'Uz reklame';

  @override
  String get watchTypeRent => 'Iznajmi';

  @override
  String get watchTypeBuy => 'Kupi';

  @override
  String get noSimilarTitles => 'Još nema sličnih naslova.';

  @override
  String reasonBecauseFavorited(String title) {
    return 'Jer je $title među tvojim omiljenim';
  }

  @override
  String reasonBecauseWatched(String title) {
    return 'Jer si gledao/la $title';
  }

  @override
  String reasonBecauseRated(String title, int rating) {
    return 'Jer si ocijenio/la $title sa $rating/10';
  }

  @override
  String reasonBecauseWatchlisted(String title) {
    return 'Jer ti je $title na listi za gledanje';
  }

  @override
  String reasonSimilarUsers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Svidjelo se korisnicima sličnog ukusa: $count',
      one: 'Svidjelo se $count korisniku sličnog ukusa',
    );
    return '$_temp0';
  }

  @override
  String reasonTopGenre(String genre) {
    return 'Jer najviše gledaš žanr $genre';
  }

  @override
  String get reasonPopular => 'Popularno među korisnicima Trackstera';

  @override
  String get forYouEmpty => 'Još nema preporuka.';

  @override
  String get forYouLoadFailed => 'Preporuke se ne mogu učitati.';

  @override
  String get markAsRead => 'Označi kao pročitano';

  @override
  String get markAsUnread => 'Označi kao nepročitano';

  @override
  String get statusRead => 'Pročitano';

  @override
  String get statusUnread => 'Nepročitano';

  @override
  String get notificationActions => 'Opcije obavijesti';

  @override
  String get signOut => 'Odjava';

  @override
  String get signOutTitle => 'Odjaviti se?';

  @override
  String get signOutMessage =>
      'Morat ćeš se ponovo prijaviti da koristiš Trackster na ovom telefonu.';

  @override
  String get removeFromFavorites => 'Ukloni iz omiljenog';

  @override
  String get removedFromFavorites => 'Uklonjeno iz omiljenog';

  @override
  String get favoritesRemoveFailed => 'Nije uklonjeno iz omiljenog.';

  @override
  String get favoriteActions => 'Opcije omiljenog';

  @override
  String get undo => 'Poništi';

  @override
  String get deleteReview => 'Obriši recenziju';

  @override
  String get deleteReviewTitle => 'Obrisati tvoju recenziju?';

  @override
  String get deleteReviewMessage =>
      'Bit će trajno uklonjena. Poslije možeš napisati novu.';

  @override
  String get delete => 'Obriši';

  @override
  String get reviewDeleted => 'Recenzija je obrisana';

  @override
  String get reviewDeleteFailed => 'Recenzija nije obrisana.';

  @override
  String get reviewActions => 'Opcije recenzije';

  @override
  String get activity => 'Moja aktivnost';

  @override
  String get activityAll => 'Sve';

  @override
  String get activitySearchHint => 'Pretraga po naslovu';

  @override
  String get activityAddedToWatchlist => 'Dodano na listu za gledanje';

  @override
  String get activityWroteReview => 'Napisana recenzija';

  @override
  String get activityAddedToFavorites => 'Dodano u omiljeno';

  @override
  String get activityEmpty =>
      'Ovdje još nema ničega. Naslovi koje dodaš na listu za gledanje ili u omiljeno, i recenzije koje napišeš, pojavit će se ovdje.';

  @override
  String get activityNoMatches => 'Ništa ne odgovara pretrazi.';

  @override
  String get activityLoadFailed => 'Nije moguće učitati tvoju aktivnost.';

  @override
  String activityAddedOn(String date) {
    return 'Dodano $date';
  }

  @override
  String activityWrittenOn(String date) {
    return 'Napisano $date';
  }

  @override
  String get activityStatus => 'Status';

  @override
  String get reviewPublished => 'Objavljeno';

  @override
  String get activityReactions => 'Reakcije';

  @override
  String get activityNoRating => 'Bez ocjene';

  @override
  String get activityFavoriteNote =>
      'Ovaj naslov je na tvojoj listi omiljenih.';

  @override
  String get openTitle => 'Otvori naslov';

  @override
  String get movieType => 'Film';

  @override
  String get tvShowType => 'Serija';

  @override
  String similarReasonShares(String items) {
    return 'Zajedničko: $items';
  }

  @override
  String get favouriteGenres => 'Omiljeni žanrovi';

  @override
  String get favouriteGenresHint =>
      'Izaberi žanrove koje voliš. Preporuke \"Za tebe\" ih uzimaju u obzir.';

  @override
  String get favouriteGenresSaved => 'Omiljeni žanrovi su sačuvani';

  @override
  String favouriteGenresLimit(int max) {
    return 'Izaberi najviše $max žanrova.';
  }

  @override
  String get favouriteGenresLoadFailed => 'Nije moguće učitati žanrove.';

  @override
  String get favouriteGenresSaveFailed =>
      'Nije moguće sačuvati omiljene žanrove.';

  @override
  String reasonPreferredGenre(String genre) {
    return 'Jer voliš žanr $genre';
  }

  @override
  String get birthDate => 'Datum rođenja';

  @override
  String birthDateValue(String value) {
    return 'Datum rođenja: $value';
  }

  @override
  String get gender => 'Spol';

  @override
  String genderValue(String value) {
    return 'Spol: $value';
  }

  @override
  String get notSet => 'nije postavljeno';

  @override
  String get preferNotToSay => 'Ne želim reći';

  @override
  String get clearBirthDate => 'Ukloni datum rođenja';

  @override
  String get genderFemale => 'Žensko';

  @override
  String get genderMale => 'Muško';

  @override
  String get genderOther => 'Drugo';

  @override
  String profileSaveFailed(String error) {
    return 'Profil nije sačuvan: $error';
  }

  @override
  String get gendersLoadFailed => 'Lista spolova nije učitana.';
}
