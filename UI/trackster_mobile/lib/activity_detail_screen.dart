import 'package:material_ui/material_ui.dart';
import 'package:trackster_mobile/activity_screen.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/media_screen.dart';
import 'package:trackster_mobile/providers/activity_provider.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class ActivityDetailScreen extends StatefulWidget {
  final ActivityItem item;
  final ActivityProvider provider;

  const ActivityDetailScreen({
    super.key,
    required this.item,
    required this.provider,
  });

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  late ActivityItem _item = widget.item;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fresh = await widget.provider.getMineById(
        _item.kind,
        _item.recordId,
      );
      if (mounted) setState(() => _item = fresh);
    } catch (e) {
      // A removed record says so; anything else keeps showing the list's copy
      if (mounted) {
        setState(
          () => _error = errorText(context, e, context.l10n.activityLoadFailed),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openTitle() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MediaScreen(mediaId: _item.mediaId)),
    );
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = _item;
    final poster = apiImageUrl(item.picture);

    return Scaffold(
      backgroundColor: const Color(0xFF81689D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(activityHeadline(l10n, item)),
        bottom: _isLoading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: Colors.white,
                ),
              )
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: poster == null
                      ? _placeholder(item)
                      : Image.network(
                          poster,
                          headers: imageHeaders(poster),
                          width: 110,
                          height: 165,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _placeholder(item),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        key: const Key('activity-detail-title'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        [
                          item.isMovie ? l10n.movieType : l10n.tvShowType,
                          if (item.releaseYear > 0) '${item.releaseYear}',
                        ].join('  ·  '),
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(
                            activityIcon(item),
                            color: kPageTitleColor,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              activityHeadline(l10n, item),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.kind == ActivityItem.review
                            ? l10n.activityWrittenOn(
                                activityDateFormat.format(item.date),
                              )
                            : l10n.activityAddedOn(
                                activityDateFormat.format(item.date),
                              ),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                key: const Key('activity-detail-error'),
                style: const TextStyle(color: Color(0xFFFFCDD2)),
              ),
            ],
            const SizedBox(height: 20),
            _details(l10n, item),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              key: const Key('activity-open-title'),
              onPressed: _openTitle,
              icon: const Icon(Icons.open_in_new),
              label: Text(l10n.openTitle),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF81689D),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ActivityItem item) => Container(
    width: 110,
    height: 165,
    color: Colors.grey[800],
    child: Icon(item.isMovie ? Icons.movie : Icons.tv, color: Colors.white),
  );

  Widget _details(AppLocalizations l10n, ActivityItem item) {
    final rows = <Widget>[];
    switch (item.kind) {
      case ActivityItem.watchlist:
        rows.addAll([
          _row(
            l10n.activityStatus,
            item.watchState == null
                ? '-'
                : watchStateLabel(l10n, item.watchState!),
          ),
          _row(
            l10n.yourRating,
            item.rating == null ? l10n.activityNoRating : '${item.rating}/10',
          ),
        ]);
      case ActivityItem.review:
        rows.addAll([
          _row(l10n.activityStatus, switch (item.reviewStatus) {
            'approved' => l10n.reviewPublished,
            'rejected' => l10n.reviewRejected,
            _ => l10n.reviewPending,
          }, highlight: item.reviewStatus != 'approved'),
          _row(
            l10n.yourRating,
            item.rating == null ? l10n.activityNoRating : '${item.rating}/10',
          ),
          _row(
            l10n.activityReactions,
            null,
            value: Row(
              children: [
                const Icon(Icons.thumb_up, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${item.likeCount}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.thumb_down, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${item.dislikeCount}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          if (item.reviewText != null && item.reviewText!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                item.reviewText!,
                key: const Key('activity-review-text'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          if (item.reviewStatus != 'approved')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                item.reviewStatus == 'rejected'
                    ? l10n.reviewRejectedNote(item.rejectionReason ?? '')
                    : l10n.reviewPendingNote,
                style: const TextStyle(
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ]);
      default:
        rows.add(
          Text(
            l10n.activityFavoriteNote,
            style: const TextStyle(color: Colors.white),
          ),
        );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF51376C),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      ),
    );
  }

  Widget _row(
    String label,
    String? text, {
    Widget? value,
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.white70)),
          ),
          Expanded(
            child:
                value ??
                Text(
                  text ?? '',
                  style: TextStyle(
                    color: highlight ? const Color(0xFFF2C14E) : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
