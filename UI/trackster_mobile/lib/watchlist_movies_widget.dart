import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/models/movie_watchlist.dart';
import 'package:trackster_mobile/media_screen.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/providers/watchlist_movie_provider.dart';
import 'package:trackster_mobile/watchlist_actions.dart';

class WatchlistMovieWidget extends StatelessWidget {
  final String selectedTab;
  final Function(String) onTabChanged;
  final List<MovieWatchlist> movies;
  // Called after an item was moved or removed so the screen can refresh
  final VoidCallback onItemChanged;

  WatchlistMovieWidget({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.movies,
    required this.onItemChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filteredMovies = movies
        .where((movie) => movie.watch_state == selectedTab)
        .toList();

    return Column(
      children: [
        WatchStateChips(
          states: WatchlistMovieProvider.watchStates,
          selected: selectedTab,
          onChanged: onTabChanged,
        ),
        Expanded(
          child: filteredMovies.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.noMoviesInCategory,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredMovies.length,
                  itemBuilder: (context, index) {
                    return _buildMovieCard(context, filteredMovies[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMovieCard(BuildContext context, MovieWatchlist movie) {
    final media = movie.movie?.media;

    return MediaListTile(
      picture: media?.picture,
      title: media?.title ?? context.l10n.unknownTitle,
      details: [
        media?.release_date?.year.toString() ?? '',
        formatRuntime(movie.movie?.runtime),
      ],
      rating: media?.rating,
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
        onPressed: movie.watclist_movie_id == null
            ? null
            : () {
                final provider = context.read<WatchlistMovieProvider>();
                final id = movie.watclist_movie_id!;
                manageWatchlistItem(
                  context,
                  media: media,
                  states: WatchlistMovieProvider.watchStates,
                  currentState: movie.watch_state,
                  changeState: (state) => provider.changeState(id, state),
                  remove: () => provider.removeFromWatchlist(id),
                  onChanged: onItemChanged,
                );
              },
      ),
    );
  }
}
