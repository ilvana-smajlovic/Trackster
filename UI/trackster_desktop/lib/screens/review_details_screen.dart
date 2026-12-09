import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/admin_review.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/reviews_provider.dart';
import 'package:trackster_desktop/screens/reviews_screen.dart'
    show decisionText;
import 'package:trackster_desktop/screens/users_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';
import 'package:trackster_desktop/widgets/review_widgets.dart';

const _rejectColor = Color(0xFF9E3A55);
const _approveColor = Color(0xFF6E8A6E);

class ReviewDetailsScreen extends StatefulWidget {
  final AdminReview review;

  const ReviewDetailsScreen({super.key, required this.review});

  @override
  State<ReviewDetailsScreen> createState() => _ReviewDetailsScreenState();
}

class _ReviewDetailsScreenState extends State<ReviewDetailsScreen> {
  bool _busy = false;

  AdminReview get _review => widget.review;

  Future<void> _decide(
    Future<void> Function(ReviewsProvider) action,
    String done,
  ) async {
    final provider = context.read<ReviewsProvider>();
    // Worked out first, as the action takes this review off the list
    final next = provider.nextAfter(_review);

    setState(() => _busy = true);
    try {
      await action(provider);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
    if (next == null) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ReviewDetailsScreen(review: next)),
      );
    }
  }

  Future<void> _approve() => _decide(
    (p) => p.approve(_review),
    "Review approved. ${_review.user?.username ?? 'The author'} was notified.",
  );

  Future<void> _reject() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );
    if (reason == null) return;
    await _decide(
      (p) => p.reject(_review, reason),
      "Review rejected. ${_review.user?.username ?? 'The author'} was told why.",
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      section: AdminSection.reviews,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 36, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 24,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: [_mediaCard(), _authorChip()],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Divider(color: Colors.white, thickness: 1.2),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionLabel("Rating"),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      decoration: _outlined,
                      child: RatingStars(rating: _review.rating),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${_review.rating}/10",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel("Review"),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 120),
                        padding: const EdgeInsets.all(8),
                        decoration: _outlined,
                        child: SelectableText(
                          _review.text.isEmpty
                              ? "Only a rating, no written review"
                              : _review.text,
                          style: TextStyle(
                            color: _review.text.isEmpty
                                ? Colors.white70
                                : Colors.white,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                      ),
                      if (_review.createdAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          "Submitted ${formatJoined(_review.createdAt!)}",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_review.isPending)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _button("Reject", _rejectColor, _reject),
                  const SizedBox(width: 14),
                  _button("Approve", _approveColor, _approve),
                ],
              )
            else
              Text(
                decisionText(_review),
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }

  static final _outlined = BoxDecoration(
    border: Border.all(color: AppColors.fieldBorder, width: 1.2),
    borderRadius: BorderRadius.circular(6),
  );

  Widget _mediaCard() {
    final media = _review.media;
    return Container(
      width: 190,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Poster(media: media, width: 60, height: 90),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  media?.title ?? "Unknown title",
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 8),
                if (media?.release_date != null)
                  Text(
                    "${media!.release_date!.year}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _authorChip() {
    final user = _review.user;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 24, 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ImageAvatar(
            url: imageUrl(user?.picture),
            fallback: user?.username ?? "",
            radius: 12,
          ),
          const SizedBox(width: 16),
          Text(
            "By: ${user?.username ?? 'unknown'}",
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _button(String label, Color color, VoidCallback onPressed) {
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        disabledBackgroundColor: color.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      onPressed: _busy ? null : onPressed,
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 15),
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.sidebar,
      title: const DialogHeader("Reject this review?"),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "The review stays hidden. The author is told why, and can delete it and write a new one.",
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 14),
            Form(
              key: _form,
              child: TextFormField(
                key: const Key('reject-reason'),
                controller: _reason,
                maxLines: 3,
                // The API's limit for a reason
                maxLength: 500,
                style: formInputText,
                decoration: formInput("Reason, e.g. contains spoilers"),
                validator: (value) => (value ?? "").trim().length < 3
                    ? "Enter the reason, at least 3 characters, e.g. contains spoilers"
                    : null,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.white)),
        ),
        TextButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(context, _reason.text.trim());
            }
          },
          child: const Text(
            "Reject",
            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
