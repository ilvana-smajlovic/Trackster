import 'package:material_ui/material_ui.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/providers/base_provider.dart';

class RatingStars extends StatelessWidget {
  final int rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "$rating out of 10",
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 10; i++)
            Icon(
              i <= rating ? Icons.star : Icons.star_border,
              color: Colors.white,
              size: size,
            ),
        ],
      ),
    );
  }
}

class Poster extends StatelessWidget {
  final Media? media;
  final double width;
  final double height;

  const Poster({super.key, this.media, this.width = 60, this.height = 90});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl(media?.picture);
    final placeholder = SizedBox(
      width: width,
      height: height,
      child: const ColoredBox(
        color: AppColors.tile,
        child: Icon(Icons.movie, color: Colors.white54),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: url == null
          ? placeholder
          : Image.network(
              url,
              headers: imageHeaders(url),
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}
