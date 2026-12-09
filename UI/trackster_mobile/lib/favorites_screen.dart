import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/models/user_favorites.dart';
import 'package:trackster_mobile/providers/favorites_provider.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/media_screen.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/media_list_widgets.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<UserFavorite> _favorites = [];
  Map<int, List<String>> _otherUsersByMedia = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // After this build, as loading notifies the providers' listeners
    Future.microtask(() {
      if (mounted) _fetchData();
    });
  }

  Future<void> _fetchData() async {
    final favoritesProvider = context.read<FavoritesProvider>();

    try {
      // Independent, so both are fetched at once
      final favoritesRequest = favoritesProvider.getAllFavorites();
      final otherUsersRequest = favoritesProvider.getOtherUsersByMedia();
      await Future.wait<Object?>([favoritesRequest, otherUsersRequest]);
      final fetchedFavorites = await favoritesRequest;
      final otherUsers = await otherUsersRequest;
      if (!mounted) return;
      setState(() {
        _favorites = fetchedFavorites;
        _otherUsersByMedia = otherUsers;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint("Error fetching favorites: $error");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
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
        actions: const [ProfileAvatarButton()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(context.l10n.favorites),
          Divider(height: 1, thickness: 1.5, color: kListDividerColor),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : _favorites.isEmpty
                ? Center(
                    child: Text(
                      context.l10n.noFavorites,
                      style: TextStyle(fontSize: 18, color: Colors.white70),
                    ),
                  )
                : ListView.builder(
                    itemCount: _favorites.length,
                    itemBuilder: (context, index) {
                      return _buildFavoriteTile(_favorites[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteTile(UserFavorite favorite) {
    final media = favorite.media;
    final otherUsers = _otherUsersByMedia[media?.media_id] ?? [];

    return MediaListTile(
      picture: media?.picture,
      title: media?.title ?? context.l10n.unknown,
      details: [media?.release_date?.year.toString() ?? ''],
      footer: otherUsers.isEmpty
          ? null
          : Row(
              children: [
                const Icon(Icons.favorite, color: kPageTitleColor, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.alsoBy(otherUsers.join(', ')),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ],
            ),
      trailing: media?.media_id == null
          ? null
          : PopupMenuButton<String>(
              key: ValueKey('favorite-menu-${media!.media_id}'),
              tooltip: context.l10n.favoriteActions,
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (_) => _remove(favorite),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'remove',
                  child: Row(
                    children: [
                      const Icon(Icons.heart_broken_outlined, size: 20),
                      const SizedBox(width: 12),
                      Text(context.l10n.removeFromFavorites),
                    ],
                  ),
                ),
              ],
            ),
      onTap: media?.media_id == null
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MediaScreen(mediaId: media!.media_id!),
                ),
              );
            },
    );
  }

  Future<void> _remove(UserFavorite favorite) async {
    final mediaId = favorite.media!.media_id!;
    final provider = context.read<FavoritesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final index = _favorites.indexOf(favorite);

    setState(() => _favorites.remove(favorite));
    try {
      await provider.removeFromFavorites(mediaId);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.removedFromFavorites),
          persist: false,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              await provider.addToFavorites(mediaId);
              if (mounted) {
                setState(
                  () => _favorites.insert(
                    index.clamp(0, _favorites.length),
                    favorite,
                  ),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _favorites.insert(index.clamp(0, _favorites.length), favorite),
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(errorText(context, e, l10n.favoritesRemoveFailed)),
        ),
      );
    }
  }
}
