import 'package:trackster_mobile/models/constants.dart';

import 'dart:async';

import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/divider_widget.dart';
import 'package:trackster_mobile/models/recommendation.dart';
import 'package:trackster_mobile/models/media_person_role.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/favorites_provider.dart';
import 'package:trackster_mobile/providers/genre_media_provider.dart';
import 'package:trackster_mobile/providers/media_person_role.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/media_provider.dart';
import 'package:trackster_mobile/providers/movie_provider.dart';
import 'package:trackster_mobile/providers/review_provider.dart';
import 'package:trackster_mobile/providers/tvshow_provider.dart';
import 'package:trackster_mobile/review_card_widget.dart';
import 'package:trackster_mobile/review_screen.dart';
import 'package:trackster_mobile/models/add_result_enum.dart';
import 'package:trackster_mobile/providers/watchlist_movie_provider.dart';
import 'package:trackster_mobile/providers/watchlist_show_provider.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:url_launcher/url_launcher.dart';

import 'actor_profile_screen.dart';
import 'models/genre_media.dart';
import 'models/media.dart';
import 'models/movie.dart';
import 'models/tvshow.dart';
import 'models/watch_option.dart';

class MediaScreen extends StatefulWidget {
  final int mediaId;

  const MediaScreen({super.key, required this.mediaId});

  @override
  _MediaScreenState createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  static const _posterLeft = 16.0;
  static const _posterWidth = 80.0;
  static const _castCardWidth = 120.0;
  static const _castPhotoHeight = 160.0;
  static const _castNameSize = 14.0;
  static const _castRoleSize = 12.0;
  static const _castLineHeight = 1.3;

  static double _castCardHeight(BuildContext context) {
    final textLines = 2 * _castLineHeight * (_castNameSize + _castRoleSize);
    return _castPhotoHeight +
        8 +
        MediaQuery.textScalerOf(context).scale(textLines) +
        // The bottom gap, plus a little for fonts rounding their line heights up
        16;
  }

  bool _isLoading = true;
  Media? _media;
  List<MediaPersonRole> _roles = [];
  List<MediaPersonRole> _actors = [];
  List<GenreMedia> _genres = [];
  List<Movie> _movies = [];
  List<TVShow> _shows = [];
  String _reviewSort = 'Top';
  // Loaded after the rest, so a slow source doesn't hold up the screen
  List<SimilarMedia>? _similar;
  List<WatchOption>? _watchOptions;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(() {
      setState(() {
        _showSearchResults =
            _searchFocusNode.hasFocus && _searchController.text.isNotEmpty;
      });
    });
    // After this build: loading tells the providers' listeners right away
    Future.microtask(() {
      if (!mounted) return;
      _fetchData();
      _fetchExtras();
    });
  }

  Future<void> _fetchExtras() async {
    final mediaProvider = context.read<MediaProvider>();

    mediaProvider
        .getWatchOptions(widget.mediaId)
        .then((options) {
          if (mounted) setState(() => _watchOptions = options);
        })
        .catchError((Object error) {
          debugPrint("Couldn't load watch options: $error");
          if (mounted) setState(() => _watchOptions = []);
        });

    mediaProvider
        .getRecommendations(widget.mediaId)
        .then((similar) {
          if (mounted) setState(() => _similar = similar);
        })
        .catchError((Object error) {
          debugPrint("Couldn't load recommendations: $error");
          if (mounted) setState(() => _similar = []);
        });
  }

  Future<void> _openLink(String? link) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final uri = link == null || link.isEmpty ? null : Uri.tryParse(link);
    if (uri == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotOpenLink)));
      return;
    }
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // No app on the phone can open it: told below, as when launchUrl returns false
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotOpenLink)));
  }

  static const _sectionTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  Widget _trailerButton() {
    final trailer = _media?.trailerUrl;
    final hasTrailer = trailer != null && trailer.isNotEmpty;

    return ElevatedButton.icon(
      key: const Key('trailer-button'),
      onPressed: () => hasTrailer
          ? _openLink(trailer)
          : ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(context.l10n.noTrailer))),
      icon: const Icon(Icons.play_circle_fill, size: 22),
      label: Text(context.l10n.watchTrailer),
      style: ElevatedButton.styleFrom(
        backgroundColor: hasTrailer ? const Color(0xFFF8CDE3) : Colors.white24,
        foregroundColor: const Color(0xFF2E2A4D),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  String? _watchTypeLabel(String type) {
    final l10n = context.l10n;
    switch (type) {
      case 'free':
        return l10n.watchTypeFree;
      case 'ads':
        return l10n.watchTypeAds;
      case 'rent':
        return l10n.watchTypeRent;
      case 'buy':
        return l10n.watchTypeBuy;
      default:
        return null; // Included in a subscription, the usual case
    }
  }

  Widget _watchOnSection() {
    final options = _watchOptions;

    Widget body;
    if (options == null) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
      );
    } else if (options.isEmpty) {
      body = Text(
        context.l10n.watchOnNone,
        style: const TextStyle(color: Colors.white70),
      );
    } else {
      body = Wrap(
        spacing: 8,
        runSpacing: 8,
        children: options.map(_watchOptionChip).toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.watchOn, style: _sectionTitleStyle),
        const SizedBox(height: 8),
        body,
      ],
    );
  }

  Widget _watchOptionChip(WatchOption option) {
    final typeLabel = _watchTypeLabel(option.type);
    final initial = Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      color: const Color(0xFF51376C),
      child: Text(
        option.serviceName.isEmpty ? '?' : option.serviceName[0].toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );

    return Material(
      color: const Color(0xFFC9B3E6),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _openLink(option.url),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: option.logo == null
                    ? initial
                    : Image.network(
                        option.logo!,
                        headers: imageHeaders(option.logo),
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => initial,
                      ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.serviceName,
                    style: const TextStyle(
                      color: Color(0xFF2E2A4D),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  if (typeLabel != null)
                    Text(
                      typeLabel,
                      style: const TextStyle(
                        color: Color(0xFF4E3F6E),
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moreLikeThisSection() {
    final similar = _similar;
    // The poster, then a line of title and two of reason, grown with the phone's text size
    final textScale = MediaQuery.textScalerOf(context);
    final rowHeight = 128 + textScale.scale(20) + textScale.scale(2 * 13);

    Widget body;
    if (similar == null) {
      body = SizedBox(
        height: rowHeight,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    } else if (similar.isEmpty) {
      body = Text(
        context.l10n.noSimilarTitles,
        style: const TextStyle(color: Colors.white70),
      );
    } else {
      body = SizedBox(
        height: rowHeight,
        child: ListView.builder(
          key: const Key('more-like-this-list'),
          scrollDirection: Axis.horizontal,
          itemCount: similar.length,
          itemBuilder: (context, index) {
            final media = similar[index].media;
            final placeholder = Container(
              height: 120,
              width: 80,
              color: Colors.grey[800],
              child: const Icon(Icons.movie, color: Colors.white54),
            );
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: InkWell(
                onTap: media.media_id == null
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MediaScreen(mediaId: media.media_id!),
                        ),
                      ),
                child: SizedBox(
                  width: 80,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: apiImageUrl(media.picture) == null
                            ? placeholder
                            : Image.network(
                                apiImageUrl(media.picture)!,
                                headers: imageHeaders(
                                  apiImageUrl(media.picture),
                                ),
                                height: 120,
                                width: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => placeholder,
                              ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        media.title ?? context.l10n.unknown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                      // Why it's similar
                      Text(
                        similar[index].explain(context.l10n),
                        key: ValueKey('similar-reason-${media.media_id}'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          height: 1.3,
                          color: Color(0xFFFFD0EC),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.moreLikeThis, style: _sectionTitleStyle),
        const SizedBox(height: 8),
        body,
      ],
    );
  }

  @override
  void dispose() {
    _searchDelay?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Timer? _searchDelay;

  void _onSearchChanged() {
    final query = _searchController.text;
    _searchDelay?.cancel();
    _searchDelay = Timer(const Duration(milliseconds: 300), () {
      context
          .read<MediaProvider>()
          .search(query)
          .catchError((error) => debugPrint("Error searching titles: $error"));
    });
    setState(() {
      _showSearchResults = query.isNotEmpty;
    });
  }

  Future<void> _fetchData() async {
    final mediaProvider = context.read<MediaProvider>();
    final movieProvider = context.read<MovieProvider>();
    final tvshowProvider = context.read<TvShowProvider>();
    final genreMediaProvider = context.read<GenreMediaProvider>();
    final mediaPersonProvider = context.read<MediaPersonRoleProvider>();
    final reviewProvider = context.read<ReviewProvider>();

    try {
      // None of these depends on another
      final mediaRequest = mediaProvider.getMediaById(widget.mediaId);
      final genresRequest = genreMediaProvider.getGenreMedia(widget.mediaId);
      final rolesRequest = mediaPersonProvider.getPersonRole(widget.mediaId);
      final moviesRequest = movieProvider.getForMedia(widget.mediaId);
      final showsRequest = tvshowProvider.getForMedia(widget.mediaId);
      final reviewsRequest = reviewProvider.getReviewsByMediaId(widget.mediaId);
      await Future.wait<Object?>([
        mediaRequest,
        genresRequest,
        rolesRequest,
        moviesRequest,
        showsRequest,
        reviewsRequest,
      ]);
      // Already finished; awaited again only to get each result's type
      final fetchedMedia = await mediaRequest;
      final fetchedGenres = await genresRequest;
      final fetchedMediaPersonRoles = await rolesRequest;
      final fetchedMovies = await moviesRequest;
      final fetchedShows = await showsRequest;
      _loadSavedState(fetchedMovies, fetchedShows);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _media = fetchedMedia;
          _genres = fetchedGenres;
          _movies = fetchedMovies;
          _shows = fetchedShows;
          // The cast is everyone credited in the Actor role
          _roles = fetchedMediaPersonRoles
              .where(
                (element) => element.crew_role?.role_name != CrewRoles.actor,
              )
              .toList();
          _actors = fetchedMediaPersonRoles
              .where(
                (element) => element.crew_role?.role_name == CrewRoles.actor,
              )
              .toList();
          _isLoading = false;
        });
      });
    } catch (error) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorText(context, error, context.l10n.failedToLoad('$error')),
          ),
        ),
      );
    }
  }

  bool get _isReleased {
    final release = _media?.release_date;
    return release == null || !release.isAfter(DateTime.now());
  }

  String get _releaseDateText =>
      MaterialLocalizations.of(context).formatMediumDate(_media!.release_date!);

  Future<void> _openReviewScreen() async {
    final reviewProvider = context.read<ReviewProvider>();

    if (!_isReleased) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.reviewAfterRelease(_releaseDateText)),
        ),
      );
      return;
    }
    if (reviewProvider.hasUserReviewed) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.alreadyReviewed)));
      return;
    }

    final submitted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewScreen(
          mediaId: _media!.media_id!,
          title: _media!.title ?? '',
          year: _media!.release_date?.year,
          posterUrl: _media!.picture,
        ),
      ),
    );

    // Reload so the new review shows up in the list
    if (submitted == true && mounted) {
      await reviewProvider.getReviewsByMediaId(widget.mediaId);
    }
  }

  Future<void> _reactToReview(int reviewId, bool isLike) async {
    try {
      await context.read<ReviewProvider>().react(reviewId, isLike);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorText(context, e, context.l10n.reactionFailed)),
        ),
      );
    }
  }

  // Deletes your own review, after asking; "Write a review" then shows again
  Future<void> _deleteReview(int reviewId) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteReviewTitle),
        content: Text(l10n.deleteReviewMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('confirm-delete-review'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      final provider = context.read<ReviewProvider>();
      await provider.deleteMyReview(reviewId);
      await provider.getReviewsByMediaId(widget.mediaId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.reviewDeleted)));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(errorText(context, e, l10n.reviewDeleteFailed))),
      );
    }
  }

  void _loadSavedState(List<Movie> movies, List<TVShow> shows) {
    void quietly(Future<Object?> loading) => loading
        .then<void>((_) {})
        .catchError(
          (Object error) => debugPrint("Couldn't load saved state: $error"),
        );

    quietly(context.read<FavoritesProvider>().getAllFavorites());
    if (movies.any((m) => m.media_id == widget.mediaId)) {
      quietly(context.read<WatchlistMovieProvider>().getAllWatchlistMovies());
    } else if (shows.any((s) => s.media_id == widget.mediaId)) {
      quietly(context.read<WatchlistTvShowProvider>().getAllWatchlistShows());
    }
  }

  bool _isFavorite(BuildContext context) =>
      _isFavoriteNow(context.watch<FavoritesProvider>());

  bool _isFavoriteNow(FavoritesProvider provider) =>
      provider.favorites.any((f) => f.media?.media_id == widget.mediaId);

  // Tapping a filled heart removes the favorite, with an undo in case it was tapped by mistake
  Future<void> _removeFavorite(FavoritesProvider provider) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final mediaId = widget.mediaId;
    try {
      await provider.removeFromFavorites(mediaId);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.removedFromFavorites),
          persist: false,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => provider.addToFavorites(mediaId),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(errorText(context, e, l10n.favoritesRemoveFailed)),
        ),
      );
    }
  }

  bool _isInWatchlist(BuildContext context) {
    final movieId = _movies
        .where((m) => m.media_id == widget.mediaId)
        .firstOrNull
        ?.movie_id;
    if (movieId != null) {
      return context.watch<WatchlistMovieProvider>().movies.any(
        (m) => m.movie_id == movieId,
      );
    }
    final showId = _shows
        .where((s) => s.media_id == widget.mediaId)
        .firstOrNull
        ?.tvshow_id;
    return showId != null &&
        context.watch<WatchlistTvShowProvider>().shows.any(
          (s) => s.tvshow_id == showId,
        );
  }

  Future<AddResult> addToWatchlist(int mediaId) async {
    try {
      // Movies go to the movie watchlist, shows to the TV show watchlist
      final movie = _movies.where((m) => m.media_id == mediaId).firstOrNull;
      if (movie?.movie_id != null) {
        final watchlistMovieProvider = context.read<WatchlistMovieProvider>();
        return await watchlistMovieProvider.addToWatchlist(movie!.movie_id!);
      }

      final show = _shows.where((s) => s.media_id == mediaId).firstOrNull;
      if (show?.tvshow_id != null) {
        final watchlistTvshowProvider = context.read<WatchlistTvShowProvider>();
        return await watchlistTvshowProvider.addToWatchlist(show!.tvshow_id!);
      }

      return AddResult.error;
    } catch (_) {
      return AddResult.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF81689D),
      drawer: Menu(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: context.l10n.search,
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              prefixIcon: Icon(
                Icons.search,
                color: Colors.white.withValues(alpha: 0.6),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _showSearchResults = false;
                        });
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Main content
          GestureDetector(
            onTap: () {
              _searchFocusNode.unfocus();
              setState(() {
                _showSearchResults = false;
              });
            },
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _media == null
                ? Center(child: Text(context.l10n.mediaNotFound))
                : Scrollbar(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Media Header
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // Cover Photo
                                Image.network(
                                  apiImageUrl(_media!.backdrop) ?? '',
                                  headers: imageHeaders(
                                    apiImageUrl(_media!.backdrop) ?? '',
                                  ),
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const Placeholder(fallbackHeight: 200),
                                ),
                                // Genres, starting right of the poster so it doesn't cover them
                                Positioned(
                                  bottom: 16,
                                  left: _posterLeft + _posterWidth + 12,
                                  right: 0,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: _genres.map((genre) {
                                        return Container(
                                          margin: const EdgeInsets.only(
                                            right: 8,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(
                                              alpha: 0.6,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            genre.genre?.genre_name ?? '',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),

                                Positioned(
                                  top: 140, // Adjust the overlap
                                  left: _posterLeft,
                                  child: Container(
                                    key: const Key('poster'),
                                    height: 120,
                                    width: _posterWidth,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: NetworkImage(
                                          apiImageUrl(_media!.picture) ?? '',
                                          headers: imageHeaders(
                                            apiImageUrl(_media!.picture) ?? '',
                                          ),
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            Padding(
                              padding: const EdgeInsets.only(left: 100.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // ⭐ Rating
                                  GestureDetector(
                                    onTap: _openReviewScreen,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                            size: 25,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${_media!.rating?.toStringAsFixed(1) ?? '0.0'}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  Row(
                                    children: [
                                      // Outlined until saved, filled after
                                      IconButton(
                                        key: const Key('favorite-button'),
                                        icon: _isFavorite(context)
                                            ? const Icon(
                                                Icons.favorite,
                                                color: Color(0xFFB71C1C),
                                              )
                                            : const Icon(
                                                Icons.favorite_border,
                                                color: Colors.white,
                                              ),
                                        onPressed: () async {
                                          final favoritesProvider = context
                                              .read<FavoritesProvider>();
                                          // A filled heart takes it off the favorites again
                                          if (_isFavoriteNow(
                                            favoritesProvider,
                                          )) {
                                            await _removeFavorite(
                                              favoritesProvider,
                                            );
                                            return;
                                          }
                                          final result = await favoritesProvider
                                              .addToFavorites(
                                                _media!.media_id!,
                                              );

                                          if (!mounted) return;

                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                result == AddResult.added
                                                    ? context
                                                          .l10n
                                                          .addedToFavorites
                                                    : result ==
                                                          AddResult
                                                              .alreadyExists
                                                    ? context
                                                          .l10n
                                                          .alreadyInFavorites
                                                    : context
                                                          .l10n
                                                          .favoritesFailed,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        key: const Key('watchlist-button'),
                                        icon: Icon(
                                          _isInWatchlist(context)
                                              ? Icons.bookmark
                                              : Icons.bookmark_border,
                                          color: Colors.white,
                                        ),
                                        onPressed: () async {
                                          final result = await addToWatchlist(
                                            _media!.media_id!,
                                          );

                                          if (!mounted) return;

                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                result == AddResult.added
                                                    ? context
                                                          .l10n
                                                          .addedToWatchlist
                                                    : result ==
                                                          AddResult
                                                              .alreadyExists
                                                    ? context
                                                          .l10n
                                                          .alreadyInWatchlist
                                                    : context
                                                          .l10n
                                                          .watchlistAddFailed,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Title and Description
                            Text(
                              '${_media!.title} (${_media!.release_date?.year ?? ''})',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _media!.description ?? context.l10n.noDescription,
                              style: const TextStyle(fontSize: 14),
                            ),
                            sectionDivider(),

                            // Directors and Creators Section
                            if (_roles.isNotEmpty)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly, // <-- this spaces them evenly
                                    children: _roles.map((role) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center, // center names above each other
                                        children: [
                                          Text(
                                            '${role.person?.name ?? ''} ${role.person?.last_name ?? ''}'
                                                .trim(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(
                                            height: 4,
                                          ), // small spacing
                                          Text(
                                            role.crew_role?.role_name ??
                                                context.l10n.unknownRole,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white70,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            sectionDivider(),

                            // Cast and Crew Section
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.castAndCrew,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 16,
                                  children: _actors.map((actor) {
                                    return GestureDetector(
                                      onTap: () {
                                        if (actor.person != null) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ActorProfileScreen(
                                                    person_id: actor.person_id!,
                                                  ),
                                            ),
                                          );
                                        }
                                      },
                                      child: Container(
                                        key: const Key('cast-card'),
                                        width: _castCardWidth,
                                        height: _castCardHeight(context),
                                        decoration: BoxDecoration(
                                          color: Colors.deepPurple.shade200,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            // Actor's Image
                                            ClipRRect(
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(8),
                                                topRight: Radius.circular(8),
                                              ),
                                              child: Image.network(
                                                apiImageUrl(
                                                      actor.person!.picture,
                                                    ) ??
                                                    '',
                                                headers: imageHeaders(
                                                  apiImageUrl(
                                                        actor.person!.picture,
                                                      ) ??
                                                      '',
                                                ),
                                                width: _castCardWidth,
                                                height: _castPhotoHeight,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => Container(
                                                      width: _castCardWidth,
                                                      height: _castPhotoHeight,
                                                      color: Colors.white24,
                                                      child: const Icon(
                                                        Icons.person,
                                                        size: 48,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            // Actor's Name
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8.0,
                                                  ),
                                              child: Text(
                                                '${actor.person?.name ?? ''} ${actor.person?.last_name ?? ''}'
                                                    .trim(),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: _castNameSize,
                                                  height: _castLineHeight,
                                                  color: Colors.white,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            // Actor's Role
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8.0,
                                                  ),
                                              child: Text(
                                                actor.character_name ??
                                                    context.l10n.unknown,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: _castRoleSize,
                                                  height: _castLineHeight,
                                                  color: Colors.white70,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                            sectionDivider(),

                            // Trailer and Watch on
                            const SizedBox(height: 16),
                            _trailerButton(),
                            const SizedBox(height: 16),
                            _watchOnSection(),
                            const SizedBox(height: 16),
                            sectionDivider(),

                            // More Like This Section
                            const SizedBox(height: 16),
                            _moreLikeThisSection(),
                            const SizedBox(height: 16),
                            sectionDivider(),

                            // Reviews Section
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    context.l10n.reviews,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                // ORDER DROPDOWN
                                Container(
                                  height: 30,
                                  padding: const EdgeInsets.only(
                                    left: 10,
                                    right: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFC9B3E6),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: DropdownButton<String>(
                                    value: _reviewSort,
                                    dropdownColor: const Color(0xFFC9B3E6),
                                    iconEnabledColor: const Color(0xFF4E3F6E),
                                    underline: const SizedBox(),
                                    style: const TextStyle(
                                      color: Color(0xFF4E3F6E),
                                      fontSize: 14,
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'Top',
                                        child: Text(context.l10n.sortTop),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Recent',
                                        child: Text(context.l10n.sortRecent),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      setState(() {
                                        _reviewSort = value!;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            Consumer<ReviewProvider>(
                              builder: (context, reviewProvider, child) {
                                if (reviewProvider.isLoading) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                List reviews = List.from(
                                  reviewProvider.reviews,
                                );

                                // SORTING LOGIC Popular: most liked (likes minus dislikes) first
                                final oldest = DateTime(0);
                                int newestFirst(a, b) =>
                                    (b.created_at ?? oldest).compareTo(
                                      a.created_at ?? oldest,
                                    );
                                int score(review) =>
                                    (review.like_count ?? 0) -
                                    (review.dislike_count ?? 0);
                                if (_reviewSort == 'Top') {
                                  reviews.sort((a, b) {
                                    final byScore = score(b)
                                        .compareTo(score(a));
                                    return byScore != 0
                                        ? byScore
                                        : newestFirst(a, b);
                                  });
                                } else {
                                  reviews.sort(newestFirst);
                                }
                                // Your own review first, so a review just written shows at the top straight away
                                final mine = reviews.indexWhere(
                                  (r) =>
                                      r.user?.username == AuthProvider.username,
                                );
                                if (mine > 0) {
                                  reviews.insert(0, reviews.removeAt(mine));
                                }

                                // Only offered if the user hasn't reviewed yet, and once the title is out
                                final writeReviewButton =
                                    reviewProvider.hasUserReviewed
                                    ? null
                                    : !_isReleased
                                    ? Padding(
                                        key: const Key('review-after-release'),
                                        padding: const EdgeInsets.only(
                                          top: 4,
                                          bottom: 8,
                                        ),
                                        child: Text(
                                          context.l10n.reviewAfterRelease(
                                            _releaseDateText,
                                          ),
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.only(
                                          top: 4,
                                          bottom: 8,
                                        ),
                                        child: ElevatedButton.icon(
                                          onPressed: _openReviewScreen,
                                          icon: const Icon(
                                            Icons.edit,
                                            size: 16,
                                          ),
                                          label: Text(context.l10n.writeReview),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFFF8CDE3,
                                            ),
                                            foregroundColor: const Color(
                                              0xFF2E2A4D,
                                            ),
                                            elevation: 0,
                                            minimumSize: const Size(0, 34),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      );

                                if (reviews.isEmpty) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: Text(
                                          context.l10n.noReviews,
                                          style: TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                      ?writeReviewButton,
                                    ],
                                  );
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ?writeReviewButton,
                                    // REVIEW LIST
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: reviews.length,
                                      itemBuilder: (context, index) {
                                        final review = reviews[index];
                                        final isOwnReview =
                                            review.user?.username ==
                                            AuthProvider.username;

                                        return ReviewCard(
                                          pending: review.isPending,
                                          rejectionReason: review.isRejected
                                              ? (review.rejection_reason ?? '')
                                              : null,
                                          comment: review.review_text ?? '',
                                          username:
                                              review.user?.username ??
                                              context.l10n.anonymous,
                                          userPicture:
                                              review.user?.profile_picture,
                                          rating: review.rating ?? 0,
                                          likeCount: review.like_count ?? 0,
                                          dislikeCount:
                                              review.dislike_count ?? 0,
                                          userReaction: review.user_reaction,
                                          onLike: isOwnReview
                                              ? null
                                              : () => _reactToReview(
                                                  review.review_id!,
                                                  true,
                                                ),
                                          onDislike: isOwnReview
                                              ? null
                                              : () => _reactToReview(
                                                  review.review_id!,
                                                  false,
                                                ),
                                          onDelete: isOwnReview
                                              ? () => _deleteReview(
                                                  review.review_id!,
                                                )
                                              : null,
                                        );
                                      },
                                    ),
                                    if (reviewProvider.hasMore)
                                      Center(
                                        child: TextButton(
                                          key: const Key('more-reviews'),
                                          onPressed:
                                              reviewProvider.isLoadingMore
                                              ? null
                                              : reviewProvider.loadMore,
                                          child: Text(
                                            context.l10n.showMoreReviews,
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
          if (_showSearchResults)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF51376C),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(maxHeight: 300),
                child: Consumer<MediaProvider>(
                  builder: (context, mediaProvider, child) {
                    if (mediaProvider.isSearching) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      );
                    }

                    final results = mediaProvider.searchResults;

                    if (results.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text(
                          context.l10n.noResults,
                          style: TextStyle(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final media = results[index];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              apiImageUrl(media.picture) ?? '',
                              headers: imageHeaders(
                                apiImageUrl(media.picture) ?? '',
                              ),
                              width: 40,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 40,
                                  height: 60,
                                  color: Colors.grey[800],
                                  child: const Icon(
                                    Icons.movie,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                );
                              },
                            ),
                          ),
                          title: Text(
                            media.title ?? context.l10n.unknown,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            media.release_date?.year.toString() ?? '',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          onTap: () {
                            _searchController.clear();
                            _searchFocusNode.unfocus();
                            setState(() {
                              _showSearchResults = false;
                            });
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    MediaScreen(mediaId: media.media_id!),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
