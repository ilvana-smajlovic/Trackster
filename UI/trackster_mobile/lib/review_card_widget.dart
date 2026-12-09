import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trackster_mobile/providers/base_provider.dart'
    show imageHeaders, profilePictureUrl;

// Amber, so a review still waiting for an admin stands out from approved ones
const _pendingColor = Color(0xFFF2C14E);
const _rejectedColor = Color(0xFFE57373);

class ReviewCard extends StatelessWidget {
  final String comment;
  final String username;
  final String? userPicture;
  final int rating;
  final int likeCount;
  final int dislikeCount;
  final bool? userReaction;
  final VoidCallback? onLike;
  final VoidCallback? onDislike;
  // Your own review that an admin hasn't approved yet; only you can see it
  final bool pending;
  final String? rejectionReason;
  final VoidCallback? onDelete;

  const ReviewCard({
    this.onDelete,
    this.pending = false,
    this.rejectionReason,
    super.key,
    required this.comment,
    required this.username,
    this.userPicture,
    required this.rating,
    this.likeCount = 0,
    this.dislikeCount = 0,
    this.userReaction,
    this.onLike,
    this.onDislike,
  });

  Widget _reactionButton({
    required IconData icon,
    required IconData activeIcon,
    required bool active,
    required int count,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            Icon(
              active ? activeIcon : icon,
              size: 18,
              color: onTap == null ? Colors.white54 : Colors.white,
            ),
            if (count > 0) ...[
              const SizedBox(width: 3),
              Text(
                '$count',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool get _rejected => rejectionReason != null;
  bool get _flagged => pending || _rejected;

  @override
  Widget build(BuildContext context) {
    final badgeColor = _rejected ? _rejectedColor : _pendingColor;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: _flagged ? Border.all(color: badgeColor) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TOP ROW: pending badge, rating
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_flagged) ...[
                Container(
                  key: Key(
                    _rejected
                        ? 'review-rejected-badge'
                        : 'review-pending-badge',
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _rejected ? Icons.block : Icons.hourglass_top,
                        size: 12,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _rejected
                            ? context.l10n.reviewRejected
                            : context.l10n.reviewPending,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
              Text(
                '$rating/10',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(Icons.star, color: Colors.white, size: 16),
              if (onDelete != null)
                SizedBox(
                  width: 32,
                  height: 24,
                  child: PopupMenuButton<String>(
                    key: const Key('review-menu'),
                    padding: EdgeInsets.zero,
                    tooltip: context.l10n.reviewActions,
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 20,
                    ),
                    onSelected: (_) => onDelete!(),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline, size: 20),
                            const SizedBox(width: 12),
                            Text(context.l10n.deleteReview),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          if (comment.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              comment,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],

          if (_flagged) ...[
            const SizedBox(height: 6),
            Text(
              _rejected
                  ? context.l10n.reviewRejectedNote(rejectionReason!)
                  : context.l10n.reviewPendingNote,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],

          const SizedBox(height: 12),

          // BOTTOM ROW: user + actions
          Row(
            children: [
              _AuthorAvatar(username: username, picture: userPicture),
              const SizedBox(width: 6),
              // Long usernames are cut short rather than pushing the like buttons off the card
              Expanded(
                child: Text(
                  context.l10n.reviewBy(username),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
              const SizedBox(width: 6),
              _reactionButton(
                icon: Icons.thumb_up_alt_outlined,
                activeIcon: Icons.thumb_up_alt,
                active: userReaction == true,
                count: likeCount,
                onTap: onLike,
              ),
              const SizedBox(width: 6),
              _reactionButton(
                icon: Icons.thumb_down_alt_outlined,
                activeIcon: Icons.thumb_down_alt,
                active: userReaction == false,
                count: dislikeCount,
                onTap: onDislike,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  final String username;
  final String? picture;

  const _AuthorAvatar({required this.username, this.picture});

  static const _size = 22.0;

  @override
  Widget build(BuildContext context) {
    final url = profilePictureUrl(picture);
    final initial = Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      color: Colors.white24,
      child: Text(
        username.isEmpty ? '?' : username[0].toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
    return ClipOval(
      child: url == null
          ? initial
          : Image.network(
              url,
              headers: imageHeaders(url),
              width: _size,
              height: _size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => initial,
            ),
    );
  }
}
