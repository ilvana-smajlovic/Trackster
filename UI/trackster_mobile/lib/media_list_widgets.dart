import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

const kPageTitleColor = Color(0xFF2A3580);
const kChipSelectedColor = Color(0xFF4E3F6E);
const kChipColor = Color(0xFFD9C3EF);
final kListDividerColor = Colors.white.withValues(alpha: 0.7);

String formatRuntime(int? minutes) {
  if (minutes == null || minutes <= 0) return '';
  if (minutes < 60) return '$minutes min';
  return '${minutes ~/ 60}h ${minutes % 60} min';
}

class PageTitle extends StatelessWidget {
  final String text;

  const PageTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Text(
        text,
        style: const TextStyle(
          color: kPageTitleColor,
          fontSize: 26,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class MediaListTile extends StatelessWidget {
  static const posterWidth = 80.0;
  static const posterHeight = 120.0;

  final String? picture;
  final String title;
  final List<String> details;
  final double? rating;
  final Widget? footer;
  final IconData placeholderIcon;
  final VoidCallback? onTap;
  final Widget? trailing;

  const MediaListTile({
    super.key,
    required this.picture,
    required this.title,
    this.details = const [],
    this.rating,
    this.footer,
    this.placeholderIcon = Icons.movie,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final visibleDetails = details.where((d) => d.isNotEmpty).toList();
    final placeholder = Container(
      width: posterWidth,
      height: posterHeight,
      color: Colors.grey[800],
      child: Icon(placeholderIcon, color: Colors.white),
    );

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: kListDividerColor)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            apiImageUrl(picture) != null
                ? Image.network(
                    apiImageUrl(picture)!,
                    headers: imageHeaders(apiImageUrl(picture)),
                    width: posterWidth,
                    height: posterHeight,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => placeholder,
                  )
                : placeholder,
            const SizedBox(width: 18),
            Expanded(
              child: SizedBox(
                height: posterHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (visibleDetails.isNotEmpty)
                      Text(
                        visibleDetails.join('      '),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    if (rating != null && rating! > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.white70,
                            size: 17,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            rating!.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (footer != null) ...[const Spacer(), footer!],
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class WatchStateChips extends StatelessWidget {
  final List<String> states;
  final String selected;
  final ValueChanged<String> onChanged;

  const WatchStateChips({
    super.key,
    required this.states,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: kListDividerColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final state in states)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: GestureDetector(
                onTap: () => onChanged(state),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: state == selected ? kChipSelectedColor : kChipColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    watchStateLabel(context.l10n, state),
                    style: TextStyle(
                      color: state == selected
                          ? Colors.white
                          : kChipSelectedColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
