import 'package:material_ui/material_ui.dart';
import 'package:trackster_mobile/l10n/l10n.dart';

class DialogTitle extends StatelessWidget {
  final String text;

  const DialogTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(text)),
        const SizedBox(width: 8),
        const DialogCloseButton(),
      ],
    );
  }
}

class DialogCloseButton extends StatelessWidget {
  final Color? color;

  const DialogCloseButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('dialog-close'),
      tooltip: context.l10n.close,
      visualDensity: VisualDensity.compact,
      icon: Icon(Icons.close, color: color),
      onPressed: () => Navigator.pop(context),
    );
  }
}
