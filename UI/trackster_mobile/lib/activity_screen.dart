import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:trackster_mobile/activity_detail_screen.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/providers/activity_provider.dart';
import 'package:trackster_mobile/providers/api_errors.dart';

final activityDateFormat = DateFormat('dd-MM-yyyy');

String activityHeadline(AppLocalizations l10n, ActivityItem item) {
  switch (item.kind) {
    case ActivityItem.review:
      return l10n.activityWroteReview;
    case ActivityItem.favorite:
      return l10n.activityAddedToFavorites;
    default:
      return l10n.activityAddedToWatchlist;
  }
}

IconData activityIcon(ActivityItem item) {
  switch (item.kind) {
    case ActivityItem.review:
      return Icons.rate_review;
    case ActivityItem.favorite:
      return Icons.favorite;
    default:
      return Icons.bookmark;
  }
}

// The user's history: titles put on the watchlist, reviews written and favorites, newest first
class ActivityScreen extends StatefulWidget {
  final ActivityProvider? provider;

  const ActivityScreen({super.key, this.provider});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scroll = ScrollController();
  late final ActivityProvider _provider = widget.provider ?? ActivityProvider();

  String? _kind;
  String _search = '';
  Timer? _debounce;

  List<ActivityItem> _items = [];
  int _total = 0;
  int _page = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  Object? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await _provider.getMine(kind: _kind, search: _search);
      if (!mounted || request != _request) return;
      setState(() {
        _items = page.items;
        _total = page.total;
        _page = 0;
      });
    } catch (e) {
      if (mounted && request == _request) setState(() => _error = e);
    } finally {
      if (mounted && request == _request) setState(() => _isLoading = false);
    }
  }

  Future<void> _onScroll() async {
    if (_isLoading || _isLoadingMore || _items.length >= _total) return;
    if (_scroll.position.extentAfter > 300) return;

    final request = _request;
    setState(() => _isLoadingMore = true);
    try {
      final page = await _provider.getMine(
        kind: _kind,
        search: _search,
        page: _page + 1,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _items = [..._items, ...page.items];
        _total = page.total;
        _page++;
      });
    } catch (e) {
      debugPrint("Couldn't load more activity: $e");
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  void _setKind(String? kind) {
    if (kind == _kind) return;
    _kind = kind;
    _load();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _search = text;
      _load();
    });
  }

  Future<void> _open(ActivityItem item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActivityDetailScreen(item: item, provider: _provider),
      ),
    );
    // A watch state or review may have changed there
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF81689D),
      drawer: Menu(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => _scaffoldKey.currentState!.openDrawer(),
        ),
        actions: const [ProfileAvatarButton()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(l10n.activity),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              key: const Key('activity-search'),
              onChanged: _onSearch,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: l10n.activitySearchHint,
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                isDense: true,
                filled: true,
                fillColor: const Color(0xFF51376C),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                _chip(l10n.activityAll, null),
                _chip(l10n.watchlist, ActivityItem.watchlist),
                _chip(l10n.reviews, ActivityItem.review),
                _chip(l10n.favorites, ActivityItem.favorite),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1.5, color: kListDividerColor),
          Expanded(child: _body(l10n)),
        ],
      ),
    );
  }

  Widget _chip(String label, String? kind) {
    final selected = _kind == kind;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        key: Key('activity-kind-${kind ?? 'all'}'),
        label: Text(label),
        selected: selected,
        selectedColor: kChipSelectedColor,
        backgroundColor: kChipColor,
        labelStyle: TextStyle(
          color: selected ? Colors.white : kChipSelectedColor,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        onSelected: (_) => _setKind(kind),
      ),
    );
  }

  Widget _message(String text, {VoidCallback? onRetry}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.white70),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(
                  context.l10n.tryAgain,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_isLoading && _items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_error != null) {
      return _message(
        errorText(context, _error!, l10n.activityLoadFailed),
        onRetry: _load,
      );
    }
    if (_items.isEmpty) {
      final filtered = _kind != null || _search.trim().isNotEmpty;
      return _message(filtered ? l10n.activityNoMatches : l10n.activityEmpty);
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _items.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
          return _tile(l10n, _items[index]);
        },
      ),
    );
  }

  Widget _tile(AppLocalizations l10n, ActivityItem item) {
    final status = switch (item.kind) {
      ActivityItem.watchlist when item.watchState != null => watchStateLabel(
        l10n,
        item.watchState!,
      ),
      ActivityItem.review => switch (item.reviewStatus) {
        'approved' => l10n.reviewPublished,
        'rejected' => l10n.reviewRejected,
        _ => l10n.reviewPending,
      },
      _ => null,
    };

    return MediaListTile(
      key: Key('activity-${item.kind}-${item.recordId}'),
      picture: item.picture,
      title: item.title,
      placeholderIcon: item.isMovie ? Icons.movie : Icons.tv,
      details: [
        item.isMovie ? l10n.movieType : l10n.tvShowType,
        if (item.releaseYear > 0) '${item.releaseYear}',
      ],
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(activityIcon(item), color: kPageTitleColor, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  activityHeadline(l10n, item),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [activityDateFormat.format(item.date), ?status].join('  ·  '),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white70),
      onTap: () => _open(item),
    );
  }
}
