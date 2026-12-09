import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/constants.dart';
import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/providers/add_media_provider.dart';
import 'package:trackster_desktop/providers/add_person_provider.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/media_provider.dart';
import 'package:trackster_desktop/screens/add_media_screen.dart';
import 'package:trackster_desktop/screens/add_person_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _trendingScroll = ScrollController();

  bool _canScrollBack = false;

  @override
  void initState() {
    super.initState();
    _trendingScroll.addListener(_onTrendingScroll);
    Future.microtask(() {
      _loadMedia();
      _checkPrerequisites();
    });
  }

  void _checkPrerequisites() {
    context.read<AddMediaProvider>().loadOptions();
    context.read<AddPersonProvider>().loadOptions();
  }

  // A saved title comes back from its form and is listed first
  void _afterForm(Object? result) {
    if (result == null) return;
    if (_trendingScroll.hasClients) _trendingScroll.jumpTo(0);
    final provider = context.read<MediaProvider>();
    if (result is Media) {
      provider.showFirst(result);
    } else {
      provider.reload();
    }
  }

  @override
  void dispose() {
    _trendingScroll.dispose();
    super.dispose();
  }

  void _onTrendingScroll() {
    final canScrollBack = _trendingScroll.offset > 0;
    if (canScrollBack != _canScrollBack) {
      setState(() => _canScrollBack = canScrollBack);
    }
  }

  Future<void> _openEditMedia(Media media) async {
    if (media.isDeleted) {
      await _restore(media);
      return;
    }
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(builder: (_) => AddMediaScreen(media: media)),
    );
    _afterForm(result);
  }

  // A deleted title can't be edited until it's restored
  Future<void> _restore(Media media) async {
    final title = media.title ?? "this title";
    final choice = await deletedRecordDialog(
      context,
      title: "\"$title\" is deleted",
      message:
          "Restoring it shows it to users again, with its reviews, cast, "
          "genres and tags, and puts it back on their favorites and "
          "watchlists.\n\nDeleting it for good also removes all of those.",
    );
    if (choice == null || !mounted) return;
    if (choice == DeletedChoice.purge) {
      await _purge(media);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AddMediaProvider>().restoreMedia(media);
      messenger.showSnackBar(
        SnackBar(content: Text("\"$title\" was restored")),
      );
      _loadMedia();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text("Couldn't restore it: $e")),
      );
    }
  }

  Future<void> _purge(Media media) async {
    final title = media.title ?? "this title";
    final ok = await confirmDialog(
      context,
      title: "Delete \"$title\" for good?",
      message:
          "Its reviews and their likes, users' watchlist entries, "
          "favorites and watch history, its cast, genres and tags are deleted "
          "too. This can't be undone.",
      action: "Delete for good",
    );
    if (!ok || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AddMediaProvider>().purgeMedia(media);
      messenger.showSnackBar(
        SnackBar(content: Text("\"$title\" was deleted for good")),
      );
      _loadMedia();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text("Couldn't delete it: $e")));
    }
  }

  void _scrollTrendingBack() {
    _trendingScroll.animateTo(
      (_trendingScroll.offset - 450).clamp(0.0, double.infinity),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  Future<void> _loadMedia() async {
    setState(() => _canScrollBack = false);
    if (_trendingScroll.hasClients) _trendingScroll.jumpTo(0);
    await context.read<MediaProvider>().reload();
  }

  Future<void> _openAddMedia() async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(builder: (_) => const AddMediaScreen()),
    );
    _afterForm(result);
    _checkPrerequisites();
  }

  void _scrollTrending() {
    final target = (_trendingScroll.offset + 450).clamp(
      0.0,
      _trendingScroll.position.maxScrollExtent,
    );
    // Back to the start once the end is reached and every title is loaded
    final atEnd =
        _trendingScroll.offset >= _trendingScroll.position.maxScrollExtent;
    if (atEnd && context.read<MediaProvider>().hasMore) return;
    _trendingScroll.animateTo(
      atEnd ? 0 : target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaProvider = context.read<MediaProvider>();

    return AdminShell(
      section: AdminSection.home,
      onSearch: mediaProvider.search,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle("Add new"),
            const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final mediaReason = context
                    .watch<AddMediaProvider>()
                    .cantAddReason;
                final personReason = context
                    .watch<AddPersonProvider>()
                    .cantAddReason;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _AddTile(
                          label: "Media",
                          disabledReason: mediaReason,
                          onTap: _openAddMedia,
                        ),
                        const SizedBox(width: 12),
                        _AddTile(
                          label: "Person",
                          disabledReason: personReason,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddPersonScreen(),
                              ),
                            );
                            _checkPrerequisites();
                          },
                        ),
                      ],
                    ),
                    for (final reason in [mediaReason, personReason])
                      if (reason != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: Colors.white70,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                reason,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                );
              },
            ),
            const SizedBox(height: 36),
            const _SectionTitle("Trending now"),
            const SizedBox(height: 14),
            Consumer<MediaProvider>(
              builder: (context, provider, _) => _trending(provider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trending(MediaProvider provider) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    if (provider.loadError != null) {
      return Row(
        children: [
          Text(
            provider.loadError!,
            style: const TextStyle(color: Colors.white),
          ),
          TextButton(
            onPressed: _loadMedia,
            child: const Text(
              "Retry",
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      );
    }

    // Highest rated first (the API sorts), with the title just added or edited first
    final items = provider.shown;

    if (items.isEmpty) {
      return const Text(
        "No media found",
        style: TextStyle(color: Colors.white70),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_canScrollBack) ...[
                _ScrollArrow(
                  icon: Icons.chevron_left,
                  tooltip: "Scroll back",
                  onTap: _scrollTrendingBack,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: LoadMoreOnScroll(
                  onLoadMore: provider.loadMore,
                  child: ListView.separated(
                    controller: _trendingScroll,
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _PosterCard(
                      media: items[i],
                      onTap: () => _openEditMedia(items[i]),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _ScrollArrow(
                icon: Icons.chevron_right,
                tooltip: "Scroll forward",
                onTap: _scrollTrending,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        LoadingMoreBar(visible: provider.isLoading),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final String? disabledReason;

  const _AddTile({
    required this.label,
    required this.onTap,
    this.disabledReason,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = disabledReason == null;
    return Tooltip(
      message: disabledReason ?? "Add a new ${label.toLowerCase()}",
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Material(
          color: AppColors.tile,
          borderRadius: BorderRadius.circular(3),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              width: 80,
              height: 110,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 36),
                  const SizedBox(height: 12),
                  Text(
                    label,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollArrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _ScrollArrow({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 116,
            child: Icon(icon, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _PosterCard extends StatelessWidget {
  final Media media;
  final VoidCallback onTap;

  const _PosterCard({required this.media, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl(media.picture);
    const placeholder = SizedBox(
      width: 80,
      height: 120,
      child: ColoredBox(
        color: AppColors.tile,
        child: Icon(Icons.movie, color: Colors.white54),
      ),
    );

    final deleted = media.isDeleted;
    Widget poster = ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: url == null
          ? placeholder
          : Image.network(
              url,
              headers: imageHeaders(url),
              width: 80,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
    if (deleted) {
      // Greyed out and dimmed, so deleted titles stand apart
      poster = Opacity(
        opacity: 0.45,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.33, 0.33, 0.33, 0, 0, //
            0.33, 0.33, 0.33, 0, 0, //
            0.33, 0.33, 0.33, 0, 0, //
            0, 0, 0, 1, 0,
          ]),
          child: poster,
        ),
      );
    }

    return Tooltip(
      message: deleted
          ? "${media.title ?? 'Media'} is deleted; click to restore"
          : "Edit ${media.title ?? 'media'}",
      waitDuration: const Duration(milliseconds: 600),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            key: ValueKey("poster-${media.media_id}"),
            width: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                poster,
                const SizedBox(height: 6),
                Text(
                  media.title ?? "",
                  maxLines: deleted ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: deleted ? Colors.white54 : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (deleted) ...[
                  const SizedBox(height: 3),
                  const DeletedLabel(),
                ] else if (media.state_machine == MediaStates.draft ||
                    media.state_machine == MediaStates.hidden) ...[
                  const SizedBox(height: 3),
                  // Users don't see drafts or hidden titles
                  Text(
                    media.state_machine == MediaStates.draft
                        ? "Draft"
                        : "Hidden",
                    key: ValueKey("state-label-${media.media_id}"),
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
