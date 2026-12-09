import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/admin_user.dart';
import 'package:trackster_desktop/providers/auth_provider.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/users_provider.dart';
import 'package:trackster_desktop/screens/users_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';
import 'package:trackster_desktop/widgets/genre_pie_chart.dart';

String ageGroup(DateTime? birthDate, {DateTime? today}) {
  if (birthDate == null) return "Not set";
  final now = today ?? DateTime.now();
  var age = now.year - birthDate.year;
  if (now.month < birthDate.month ||
      (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }
  if (age < 18) return "Under 18";
  if (age < 30) return "18-29";
  if (age < 45) return "30-44";
  if (age < 60) return "45-59";
  return "60+";
}

String watchTime(int minutes) {
  final hours = minutes ~/ 60;
  final days = minutes ~/ (60 * 24);
  return "$days ${days == 1 ? 'day' : 'days'} / $hours ${hours == 1 ? 'hour' : 'hours'}";
}

class UserDetailsScreen extends StatefulWidget {
  final AdminUser user;

  const UserDetailsScreen({super.key, required this.user});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  late AdminUser _user = widget.user;
  UserStats? _stats;
  String? _statsError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _statsError = null);
    try {
      final stats = await context.read<UsersProvider>().getStats(_user.id);
      if (mounted) setState(() => _stats = stats);
    } catch (e) {
      if (mounted) setState(() => _statsError = "Couldn't load stats: $e");
    }
  }

  Future<bool> _confirm(String title, String message, String action) =>
      confirmDialog(context, title: title, message: message, action: action);

  // The admin's own account can't be banned (they'd be locked out)
  bool get _isMe => _user.username == AuthProvider.username;

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(done)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendResetCode() async {
    final ok = await _confirm(
      "Send password reset code?",
      "${_user.username} will get an email with a code for choosing a new "
          "password in the app. It's valid for 15 minutes; their current "
          "password keeps working until they use it.",
      "Send",
    );
    if (!ok) return;
    await _run(
      () => context.read<UsersProvider>().sendResetCode(_user.id),
      "A reset code was sent to ${_user.email}",
    );
  }

  Future<void> _toggleBan() async {
    final ban = !_user.banned;
    final ok = await _confirm(
      ban ? "Ban ${_user.username}?" : "Unban ${_user.username}?",
      ban
          ? "They'll be logged out and won't be able to log in until unbanned."
          : "They'll be able to log in again.",
      ban ? "Ban" : "Unban",
    );
    if (!ok || !mounted) return;
    await _run(() async {
      final updated = await context.read<UsersProvider>().setBanned(_user, ban);
      if (mounted) setState(() => _user = updated);
    }, ban ? "${_user.username} was banned" : "${_user.username} was unbanned");
  }

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      section: AdminSection.users,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(),
                  const SizedBox(height: 18),
                  _detailsCard(),
                ],
              ),
            ),
            const SizedBox(width: 64),
            Expanded(child: _statsColumn()),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: ImageAvatar(
            url: imageUrl(_user.picture),
            fallback: _user.username,
            radius: 20,
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      _user.username,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_user.banned) ...[
                    const SizedBox(width: 8),
                    const StatusChip(banned: true),
                  ],
                ],
              ),
              if (_user.createdAt != null)
                Text(
                  "Joined ${formatJoined(_user.createdAt!)}",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailsCard() {
    Widget row(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.cardDivider)),
      ),
      child: child,
    );

    // Icon and name in a fixed-width left column, the value on the right
    Widget field(IconData icon, String label, String? value) {
      final missing = value == null || value.isEmpty;
      return row(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: AppColors.label),
            const SizedBox(width: 8),
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.label,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: Text(
                missing ? "Not set" : value,
                style: TextStyle(
                  color: missing ? Colors.white70 : AppColors.label,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // [disabledReason] set: shown greyed out, with the reason underneath
    Widget action(
      IconData icon,
      String text,
      VoidCallback onTap, {
      String? disabledReason,
    }) => InkWell(
      onTap: _busy || disabledReason != null ? null : onTap,
      child: row(
        Opacity(
          opacity: disabledReason != null ? 0.55 : 1,
          child: Row(
            children: [
              Icon(icon, size: 16, color: AppColors.label),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: const TextStyle(
                        color: AppColors.label,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (disabledReason != null)
                      Text(
                        disabledReason,
                        style: const TextStyle(
                          color: AppColors.label,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              if (disabledReason == null)
                const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );

    final bio = _user.bio?.trim() ?? "";

    return Container(
      color: AppColors.card,
      child: Column(
        children: [
          field(Icons.person_outline, "Username", _user.username),
          field(Icons.email_outlined, "Email", _user.email),
          field(Icons.chat_bubble_outline, "Status", bio.isEmpty ? null : bio),
          field(
            Icons.cake_outlined,
            "Born",
            _user.birthDate == null ? null : formatDate(_user.birthDate!),
          ),
          field(Icons.wc, "Gender", _user.gender),
          action(Icons.lock_reset, "Send password reset code", _sendResetCode),
          action(
            _user.banned ? Icons.lock_open : Icons.block,
            _user.banned ? "Unban user account" : "Ban user account",
            _toggleBan,
            disabledReason: _isMe && !_user.banned
                ? "This is your own account, so it can't be banned"
                : null,
          ),
        ],
      ),
    );
  }

  Widget _statsColumn() {
    const titleStyle = TextStyle(color: Colors.white70, fontSize: 16);
    const valueStyle = TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );

    Widget stat(String title, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: titleStyle),
          const SizedBox(height: 6),
          Text(value, style: valueStyle),
        ],
      ),
    );

    final stats = _stats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Stats",
          style: TextStyle(
            color: AppColors.label,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        if (_statsError != null)
          ErrorBanner(message: _statsError!, onRetry: _loadStats)
        else if (stats == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: Colors.white),
          )
        else ...[
          stat("Total time watching", watchTime(stats.totalMinutes)),
          stat(
            "Titles watched",
            "${stats.movieCount} movies, ${stats.tvShowCount} TV shows",
          ),
          stat("Age group", ageGroup(_user.birthDate)),
          stat("Number of reviews", "${stats.reviewCount}"),
          const Text("Top 5 Watched Genres", style: titleStyle),
          const SizedBox(height: 12),
          GenrePieChart(genres: stats.topGenres),
        ],
      ],
    );
  }
}
