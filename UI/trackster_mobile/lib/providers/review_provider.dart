import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/review.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

// A title's reviews, a page at a time; the user's own review comes first
class ReviewProvider extends BaseProvider<Review> {
  List<Review> reviews = [];
  int total = 0;
  int _page = 0;
  int? _mediaId;
  bool _isLoading = false;
  bool _isLoadingMore = false;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => reviews.length < total;

  ReviewProvider() : super("Review");

  @override
  Review fromJson(data) => Review.fromJson(data);

  // Whether the logged-in user already has a review (it's always on the first page)
  bool get hasUserReviewed =>
      reviews.any((r) => r.user?.username == AuthProvider.username);

  Future<void> addReview(int mediaId, int rating, String reviewText) async {
    await insert("Review/Insert", {
      'media_id': mediaId,
      'rating': rating,
      'review_text': reviewText,
    });
  }

  Future<void> deleteMyReview(int reviewId) async {
    final response = await http.delete(
      Uri.parse("${baseUrl}Review/DeleteMine/$reviewId"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    reviews.removeWhere((r) => r.review_id == reviewId);
    total = total > 0 ? total - 1 : 0;
    notifyListeners();
  }

  Future<void> react(int reviewId, bool isLike) async {
    final updated = await insert("Review/React", {
      'review_id': reviewId,
      'is_like': isLike,
    });

    final index = reviews.indexWhere((r) => r.review_id == reviewId);
    if (index != -1) {
      reviews[index] = updated;
      notifyListeners();
    }
  }

  // The first page of a title's reviews; errors show as an empty list
  Future<void> getReviewsByMediaId(int mediaId) async {
    _mediaId = mediaId;
    _page = 0;
    _isLoading = true;
    notifyListeners();
    try {
      final page = await getPage("Review/GetByMediaId/$mediaId");
      reviews = page.result;
      total = page.count;
    } catch (_) {
      reviews = [];
      total = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    final mediaId = _mediaId;
    if (mediaId == null || _isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final page = await getPage(
        "Review/GetByMediaId/$mediaId",
        page: _page + 1,
      );
      _page++;
      reviews = [...reviews, ...page.result];
      total = page.count;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
