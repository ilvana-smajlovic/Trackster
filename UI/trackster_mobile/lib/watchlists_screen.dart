import 'package:trackster_mobile/models/constants.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/models/movie_watchlist.dart';
import 'package:trackster_mobile/models/show_watchlist.dart';
import 'package:trackster_mobile/providers/watchlist_movie_provider.dart';
import 'package:trackster_mobile/providers/watchlist_show_provider.dart';
import 'package:trackster_mobile/watchlist_movies_widget.dart';
import 'package:trackster_mobile/watchlist_show_widget.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/media_list_widgets.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  _WatchlistScreenState createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  String selectedTab = WatchStates.planning;
  List<MovieWatchlist> _movies = [];
  List<TVShowWatchlist> _shows = [];
  bool isLoading = true;

  Future<void> _fetchData() async {
    try {
      final watchlistMovieProvider = context.read<WatchlistMovieProvider>();
      final fetchedMovies = await watchlistMovieProvider
          .getAllWatchlistMovies();

      final watchlistShowProvider = context.read<WatchlistTvShowProvider>();
      final fetchedShows = await watchlistShowProvider.getAllWatchlistShows();

      setState(() {
        _movies = fetchedMovies;
        _shows = fetchedShows;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint('Error fetching data: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange); // Add listener
    // After this build, as loading notifies the providers' listeners
    Future.microtask(() {
      if (mounted) _fetchData();
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange); // Remove listener
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        selectedTab =
            WatchStates.planning; // Reset to Planning when switching tabs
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageTitle(context.l10n.yourWatchlist),
                // Tab Bar with a divider between the two tabs
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: kListDividerColor),
                      bottom: BorderSide(color: kListDividerColor),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TabBar(
                        controller: _tabController,
                        indicatorColor: Colors.white,
                        indicatorWeight: 2,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white60,
                        labelStyle: const TextStyle(fontSize: 16),
                        tabs: [
                          Tab(text: context.l10n.movies),
                          Tab(text: context.l10n.tvShows),
                        ],
                      ),
                      IgnorePointer(
                        child: Container(
                          width: 1,
                          height: 32,
                          color: kListDividerColor,
                        ),
                      ),
                    ],
                  ),
                ),
                // Tab Views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      WatchlistMovieWidget(
                        selectedTab: selectedTab,
                        onTabChanged: _onTabChanged,
                        movies: _movies,
                        onItemChanged: _onItemChanged,
                      ),
                      WatchlistTvShowWidget(
                        selectedTab: selectedTab,
                        onTabChanged: _onTabChanged,
                        tvShows: _shows,
                        onItemChanged: _onItemChanged,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // The providers already applied the move/remove, so just re-read their lists
  void _onItemChanged() {
    setState(() {
      _movies = List.of(context.read<WatchlistMovieProvider>().movies);
      _shows = List.of(context.read<WatchlistTvShowProvider>().shows);
    });
  }

  void _onTabChanged(String newTab) {
    setState(() {
      selectedTab = newTab;
    });
  }
}
