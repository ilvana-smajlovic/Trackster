import 'package:material_ui/material_ui.dart';
import 'package:trackster_mobile/models/user.dart';
import 'package:trackster_mobile/profile_screen.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';

// The logged-in user's picture, or a placeholder if they don't have one
class CurrentUserAvatar extends StatelessWidget {
  final double radius;

  const CurrentUserAvatar({super.key, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<User?>(
      valueListenable: AuthProvider.userNotifier,
      builder: (context, user, child) {
        final picture = profilePictureUrl(user?.profile_picture);
        return CircleAvatar(
          radius: radius,
          backgroundColor: Colors.white,
          backgroundImage: picture != null
              ? NetworkImage(picture, headers: imageHeaders(picture))
              : null,
          child: picture != null
              ? null
              : Icon(
                  Icons.person,
                  size: radius * 1.2,
                  color: const Color(0xFF81689D),
                ),
        );
      },
    );
  }
}

class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
        },
        child: const CurrentUserAvatar(),
      ),
    );
  }
}
