import 'package:trackster_desktop/models/admin_review.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/paged_listing.dart';

class ReviewsProvider extends BaseProvider<AdminReview>
    with AdminApi<AdminReview>, PagedListing<AdminReview> {
  ReviewsProvider() : super("Review");

  int statusId = ReviewStatus.pending;

  @override
  AdminReview fromJson(data) => AdminReview.fromJson(data);

  // Pending ones oldest first, the others newest first; the search matches title, author or text
  @override
  Future<PageOf<AdminReview>> fetchPage(int page, String query) {
    final search = Uri.encodeQueryComponent(query);
    return getPage(
      statusId == ReviewStatus.pending
          ? "Review/GetPending?search=$search"
          : "Review/GetList?review_status_id=$statusId&search=$search",
      AdminReview.fromJson,
      page: page,
    );
  }

  @override
  bool isSame(AdminReview a, AdminReview b) => a.id == b.id;

  void showStatus(int status) {
    statusId = status;
    reload();
  }

  Future<void> approve(AdminReview review) async {
    await send("PUT", "Review/ApproveReview?review_id=${review.id}");
    _remove(review);
  }

  Future<void> reject(AdminReview review, String reason) async {
    await postJson("Review/RejectReview", {
      'review_id': review.id,
      'reason': reason.trim(),
    });
    _remove(review);
  }

  AdminReview? nextAfter(AdminReview review) {
    final index = items.indexWhere((r) => r.id == review.id);
    final rest = [
      ...items.skip(index + 1),
      ...items.take(index < 0 ? 0 : index),
    ].where((r) => r.id != review.id && r.isPending);
    return rest.isEmpty ? null : rest.first;
  }

  // Off the pending list; scrolling on loads the ones after it
  void _remove(AdminReview review) {
    items = items.where((r) => r.id != review.id).toList();
    total = total > 0 ? total - 1 : 0;
    notifyListeners();
  }
}
