import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/media_screen.dart';
import 'package:trackster_mobile/models/recommendation.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/media_provider.dart';

class ForYouSection extends StatefulWidget {
  const ForYouSection({super.key});

  static const _posterWidth = 110.0;
  static const _posterHeight = 160.0;

  @override
  State<ForYouSection> createState() => _ForYouSectionState();
}

const _titleSize = 11.0;
const _reasonSize = 10.0;
const _lineHeight = 1.3;

class _ForYouSectionState extends State<ForYouSection> {
  List<Recommendation>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await context.read<MediaProvider>().getForYou();
      if (mounted) setState(() => _items = items);
    } catch (error) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = _items;
    // Poster, two lines of title and three of reason, grown with the text size
    final textScale = MediaQuery.textScalerOf(context);
    final height =
        ForYouSection._posterHeight +
        8 +
        textScale.scale(2 * _titleSize * _lineHeight) +
        textScale.scale(3 * _reasonSize * _lineHeight) +
        6;

    Widget body;
    if (_failed) {
      body = Text(
        l10n.forYouLoadFailed,
        style: const TextStyle(color: Colors.white70),
      );
    } else if (items == null) {
      body = SizedBox(
        height: ForYouSection._posterHeight,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    } else if (items.isEmpty) {
      body = Text(
        l10n.forYouEmpty,
        style: const TextStyle(color: Colors.white70),
      );
    } else {
      body = SizedBox(
        height: height,
        child: ListView.builder(
          key: const Key('for-you-list'),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          itemBuilder: (context, index) => _card(items[index]),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.forYou,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        body,
      ],
    );
  }

  Widget _card(Recommendation item) {
    final media = item.media;
    final poster = apiImageUrl(media.picture);
    final placeholder = Container(
      color: Colors.grey[800],
      child: const Icon(Icons.movie, color: Colors.white54),
    );

    return GestureDetector(
      onTap: media.media_id == null
          ? null
          : () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MediaScreen(mediaId: media.media_id!),
              ),
            ),
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: SizedBox(
          width: ForYouSection._posterWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: ForYouSection._posterWidth,
                  height: ForYouSection._posterHeight,
                  child: poster == null
                      ? placeholder
                      : Image.network(
                          poster,
                          headers: imageHeaders(poster),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => placeholder,
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                media.title ?? context.l10n.untitled,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: _titleSize,
                  height: _lineHeight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              // Why it's recommended
              Text(
                item.explain(context.l10n),
                key: ValueKey('for-you-reason-${media.media_id}'),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFFD0EC),
                  fontSize: _reasonSize,
                  height: _lineHeight,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
