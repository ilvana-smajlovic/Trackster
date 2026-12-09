import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/models/show_watchlist.dart';
import 'package:trackster_mobile/media_screen.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/providers/watchlist_show_provider.dart';
import 'package:trackster_mobile/watchlist_actions.dart';

class WatchlistTvShowWidget extends StatelessWidget {
  final String selectedTab;
  final Function(String) onTabChanged;
  final List<TVShowWatchlist> tvShows;
  // Called after an item was moved or removed so the screen can refresh
  final VoidCallback onItemChanged;

  WatchlistTvShowWidget({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.tvShows,
    required this.onItemChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filteredTvShows = tvShows
        .where((show) => show.watch_state == selectedTab)
        .toList();

    return Column(
      children: [
        WatchStateChips(
          states: WatchlistTvShowProvider.watchStates,
          selected: selectedTab,
          onChanged: onTabChanged,
        ),
        Expanded(
          child: filteredTvShows.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.noShowsInCategory,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredTvShows.length,
                  itemBuilder: (context, index) {
                    return _buildTvShowCard(context, filteredTvShows[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTvShowCard(BuildContext context, TVShowWatchlist show) {
    final media = show.tvshow?.media;

    return MediaListTile(
      picture: media?.picture,
      title: media?.title ?? context.l10n.unknownTitle,
      details: [
        media?.release_date?.year.toString() ?? '',
        formatRuntime(show.tvshow?.episode_runtime),
      ],
      rating: media?.rating,
      placeholderIcon: Icons.tv,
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
      trailing: IconButton(
        icon: const Icon(Icons.more_vert, color: Colors.white),
        tooltip: context.l10n.moveOrRemove,
        onPressed: show.watchlist_tvshow_id == null
            ? null
            : () {
                final provider = context.read<WatchlistTvShowProvider>();
                final id = show.watchlist_tvshow_id!;
                manageWatchlistItem(
                  context,
                  media: media,
                  states: WatchlistTvShowProvider.watchStates,
                  currentState: show.watch_state,
                  changeState: (state) => provider.changeState(id, state),
                  remove: () => provider.removeFromWatchlist(id),
                  onChanged: onItemChanged,
                );
              },
      ),
    );
  }
}
