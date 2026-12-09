import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/admin_review.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/reviews_provider.dart';
import 'package:trackster_desktop/screens/review_details_screen.dart';
import 'package:trackster_desktop/screens/users_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';
import 'package:trackster_desktop/widgets/review_widgets.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final provider = context.read<ReviewsProvider>();
      provider.query = "";
      provider.showStatus(ReviewStatus.pending);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReviewsProvider>();
    final reviews = provider.items;
    final heading = _heading(provider.statusId);

    return AdminShell(
      section: AdminSection.reviews,
      searchHint: "Search reviews",
      onSearch: provider.search,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FormTitle(
                  provider.isLoading && provider.items.isEmpty
                      ? heading
                      : "$heading (${provider.total})",
                ),
                const Spacer(),
                SegmentedButton<int>(
                  key: const Key('review-status'),
                  segments: const [
                    ButtonSegment(
                      value: ReviewStatus.pending,
                      label: Text("Pending"),
                    ),
                    ButtonSegment(
                      value: ReviewStatus.approved,
                      label: Text("Approved"),
                    ),
                    ButtonSegment(
                      value: ReviewStatus.rejected,
                      label: Text("Rejected"),
                    ),
                  ],
                  selected: {provider.statusId},
                  onSelectionChanged: (s) => provider.showStatus(s.first),
                  style: SegmentedButton.styleFrom(
                    foregroundColor: Colors.white,
                    selectedForegroundColor: Colors.black,
                    selectedBackgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: "Refresh",
                  onPressed: provider.isLoading ? null : provider.reload,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: _body(provider, reviews)),
          ],
        ),
      ),
    );
  }

  Widget _body(ReviewsProvider provider, List<AdminReview> reviews) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (provider.loadError != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: ErrorBanner(
          message: provider.loadError!,
          onRetry: provider.reload,
        ),
      );
    }
    if (reviews.isEmpty) {
      return Text(
        provider.query.isNotEmpty
            ? "No reviews found"
            : provider.statusId == ReviewStatus.pending
            ? "No reviews are waiting for approval"
            : "No ${_heading(provider.statusId).toLowerCase()} yet",
        style: const TextStyle(color: Colors.white70),
      );
    }

    return Column(
      children: [
        Expanded(
          child: LoadMoreOnScroll(
            onLoadMore: provider.loadMore,
            child: ListView.separated(
              itemCount: reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _ReviewTile(
                review: reviews[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewDetailsScreen(review: reviews[i]),
                  ),
                ),
              ),
            ),
          ),
        ),
        LoadingMoreBar(visible: provider.isLoading),
      ],
    );
  }
}

String _heading(int statusId) => switch (statusId) {
  ReviewStatus.approved => "Approved reviews",
  ReviewStatus.rejected => "Rejected reviews",
  _ => "Pending reviews",
};

class _ReviewTile extends StatelessWidget {
  final AdminReview review;
  final VoidCallback onTap;

  const _ReviewTile({required this.review, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final media = review.media;
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Poster(media: media, width: 50, height: 75),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            media?.release_date == null
                                ? (media?.title ?? "")
                                : "${media!.title ?? ''} (${media.release_date!.year})",
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (review.createdAt != null)
                          Text(
                            "Submitted ${formatJoined(review.createdAt!)}",
                            style: const TextStyle(
                              color: AppColors.label,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        ImageAvatar(
                          url: imageUrl(review.user?.picture),
                          fallback: review.user?.username ?? "",
                          radius: 10,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "By: ${review.user?.username ?? 'unknown'}",
                          style: const TextStyle(
                            color: AppColors.label,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 16),
                        RatingStars(rating: review.rating, size: 14),
                      ],
                    ),
                    if (!review.isPending) ...[
                      const SizedBox(height: 4),
                      Text(
                        decisionText(review),
                        style: const TextStyle(
                          color: AppColors.label,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      review.text.isEmpty ? "No written review" : review.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: review.text.isEmpty
                            ? Colors.white70
                            : Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

String decisionText(AdminReview review) {
  final verb = review.statusId == ReviewStatus.rejected
      ? "Rejected"
      : "Approved";
  final by = review.moderator == null ? "" : " by ${review.moderator}";
  final on = review.reviewedAt == null
      ? ""
      : " on ${formatDate(review.reviewedAt!)}";
  final why = (review.rejectionReason ?? "").isEmpty
      ? ""
      : ": ${review.rejectionReason}";
  return "$verb$by$on$why";
}
