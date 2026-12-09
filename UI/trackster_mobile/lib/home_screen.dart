import 'dart:async';

import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/media_provider.dart';
import 'package:trackster_mobile/models/media.dart';

import 'for_you_section.dart';
import 'media_screen.dart';
import 'menu.dart';
import 'news_screen.dart';
import 'profile_avatar_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    // Only the titles the sections show
    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      context.read<MediaProvider>().loadHomeSections().catchError(
        (error) => debugPrint("Error loading the home screen: $error"),
      );
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Color(0xFF81689D),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
        actions: const [ProfileAvatarButton()],
      ),
      drawer: Menu(),
      body: GestureDetector(
        onTap: () {
          _searchFocusNode.unfocus();
          setState(() {
            _showSearchResults = false;
          });
        },
        child: Stack(
          children: [
            // Main content
            Container(
              color: Color(0xFF81689D),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    SizedBox(height: 20),
                    // Search Bar
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Color(0xFF51376C),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          icon: Icon(Icons.search, color: Colors.white),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    color: Colors.white54,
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
                          hintText: context.l10n.search,
                          hintStyle: TextStyle(color: Colors.white54),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    // Media Section (Multiple Sections)
                    Consumer<MediaProvider>(
                      builder: (context, mediaProvider, child) {
                        if (mediaProvider.isLoading) {
                          return Center(child: CircularProgressIndicator());
                        }

                        List<MediaItem> items(List<Media> titles) => titles
                            .map(
                              (media) => MediaItem(
                                id: media.media_id!.toInt(),
                                title: media.title ?? context.l10n.untitled,
                                imageUrl: media.picture ?? '',
                              ),
                            )
                            .toList();

                        return Expanded(
                          child: ListView(
                            children: [
                              // The titles users have done the most with
                              Section(
                                title: context.l10n.trendingNow,
                                items: items(mediaProvider.trending),
                                emptyText: context.l10n.noMedia,
                              ),
                              SizedBox(height: 20),
                              // Released after today, soonest first
                              Section(
                                title: context.l10n.comingSoon,
                                items: items(mediaProvider.upcoming),
                                emptyText: context.l10n.noUpcoming,
                              ),
                              SizedBox(height: 20),
                              // For You: collaborative filtering, with reasons
                              const ForYouSection(),
                              SizedBox(height: 20),
                              // News Section
                              const NewsSection(),
                              SizedBox(height: 20),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Search results dropdown
            if (_showSearchResults)
              Positioned(
                top: 20,
                left: 16,
                right: 16,
                child: Container(
                  margin: const EdgeInsets.only(top: 60),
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
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: Consumer<MediaProvider>(
                    builder: (context, mediaProvider, child) {
                      if (mediaProvider.isSearching) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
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
                          final pictureUrl = apiImageUrl(media.picture);
                          final placeholder = Container(
                            width: 40,
                            height: 60,
                            color: Colors.grey[800],
                            child: const Icon(
                              Icons.movie,
                              color: Colors.white,
                              size: 20,
                            ),
                          );
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              // No picture: the placeholder, not a request
                              // for an empty link
                              child: pictureUrl == null
                                  ? placeholder
                                  : Image.network(
                                      pictureUrl,
                                      headers: imageHeaders(pictureUrl),
                                      width: 40,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) => placeholder,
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
                              Navigator.push(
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
      ),
    );
  }
}

class Section extends StatelessWidget {
  final String title;
  final List<MediaItem> items;
  // Shown instead of the row when there's nothing in it
  final String emptyText;

  Section({
    super.key,
    required this.title,
    required this.items,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 12),
        if (items.isEmpty)
          Text(emptyText, style: const TextStyle(color: Colors.white70))
        else
          Container(
            // Poster, gap and up to two lines of title at the user's text size
            height:
                _posterHeight +
                _titleGap +
                2 *
                    MediaQuery.textScalerOf(context).scale(_titleSize) *
                    _titleLineHeight +
                4,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                return items[index].buildWidget(context);
              },
            ),
          ),
      ],
    );
  }
}

const double _posterHeight = 150;
const double _titleGap = 6;
const double _titleSize = 11;
const double _titleLineHeight = 1.3;

class MediaItem {
  final int id;
  final String title;
  final String imageUrl;

  MediaItem({required this.id, required this.title, required this.imageUrl});

  Widget buildWidget(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to MediaScreen with only the mediaId
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (BuildContext context) => MediaScreen(mediaId: id),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(right: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 100,
              height: _posterHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(
                    apiImageUrl(imageUrl) ?? '',
                    headers: imageHeaders(apiImageUrl(imageUrl) ?? ''),
                  ),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            SizedBox(height: _titleGap),
            Container(
              width: 100,
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: _titleSize,
                  height: _titleLineHeight,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.left,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
