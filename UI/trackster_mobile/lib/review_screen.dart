import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/review_provider.dart';

const _submitColor = Color(0xFFF8CDE3);
const _submitTextColor = Color(0xFF2E2A4D);

class ReviewScreen extends StatefulWidget {
  final int mediaId;
  final String title;
  final int? year;
  final String? posterUrl;

  const ReviewScreen({
    super.key,
    required this.mediaId,
    required this.title,
    this.year,
    this.posterUrl,
  });

  @override
  State<ReviewScreen> createState() => _LeaveReviewScreenState();
}

class _LeaveReviewScreenState extends State<ReviewScreen> {
  int _rating = 0;
  bool _isSubmitting = false;
  final TextEditingController _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);

    try {
      await context.read<ReviewProvider>().addReview(
        widget.mediaId,
        _rating,
        _reviewController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.reviewSubmitted)));

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      // e.g. "You have already reviewed this title" from the API
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorText(context, e, context.l10n.reviewFailed)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userPicture = profilePictureUrl(AuthProvider.user?.profile_picture);
    final hasUserPicture = userPicture != null;
    final posterPlaceholder = Container(
      width: 70,
      height: 100,
      color: Colors.grey[800],
      child: const Icon(Icons.movie, color: Colors.white),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF81689D),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white,
                      backgroundImage: hasUserPicture
                          ? NetworkImage(
                              userPicture,
                              headers: imageHeaders(userPicture),
                            )
                          : null,
                      child: hasUserPicture
                          ? null
                          : const Icon(
                              Icons.person,
                              size: 20,
                              color: Color(0xFF81689D),
                            ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Poster + title
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    apiImageUrl(widget.posterUrl) != null
                        ? Image.network(
                            apiImageUrl(widget.posterUrl)!,
                            headers: imageHeaders(
                              apiImageUrl(widget.posterUrl),
                            ),
                            width: 70,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                posterPlaceholder,
                          )
                        : posterPlaceholder,
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          Text(
                            widget.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (widget.year != null)
                            Text(
                              widget.year.toString(),
                              style: const TextStyle(color: Colors.white70),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Divider(
                  height: 1,
                  thickness: 1.5,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
                const SizedBox(height: 20),

                // Rating
                Text(
                  context.l10n.yourRating,
                  style: TextStyle(color: Colors.white, fontSize: 17),
                ),
                const SizedBox(height: 10),

                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white54),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(10, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _rating = index + 1;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Icon(
                              index < _rating ? Icons.star : Icons.star_border,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Text(
                      _rating == 0 ? context.l10n.selectRating : '$_rating/10',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Review input
                Text(
                  context.l10n.leaveReview,
                  style: TextStyle(color: Colors.white, fontSize: 17),
                ),
                const SizedBox(height: 12),

                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white54),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _reviewController,
                    minLines: 4,
                    maxLines: 6,
                    // The API refuses longer reviews
                    maxLength: 2000,
                    keyboardType: TextInputType.multiline,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: context.l10n.addComment,
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(12),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Submit button
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _submitColor,
                      foregroundColor: _submitTextColor,
                      disabledBackgroundColor: _submitColor.withValues(
                        alpha: 0.4,
                      ),
                      disabledForegroundColor: _submitTextColor.withValues(
                        alpha: 0.5,
                      ),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: (_rating == 0 || _isSubmitting) ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.l10n.submit),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
