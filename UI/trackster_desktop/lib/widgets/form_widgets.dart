import 'package:trackster_desktop/providers/base_provider.dart'
    show imageHeaders;
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/providers/admin_api.dart';

const formInputText = TextStyle(color: Colors.white, fontSize: 14);

InputDecoration formInput(String? hint) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(4),
    borderSide: BorderSide(color: color, width: 1.2),
  );
  return InputDecoration(
    isDense: true,
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white60, fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    enabledBorder: border(AppColors.fieldBorder),
    focusedBorder: border(Colors.white),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error),
    errorStyle: const TextStyle(color: AppColors.error),
  );
}

String formatDate(DateTime d) =>
    "${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}";

// Asks for the next page when its list is scrolled near the end, or doesn't fill its space yet
class LoadMoreOnScroll extends StatelessWidget {
  final VoidCallback onLoadMore;
  final Widget child;

  const LoadMoreOnScroll({
    super.key,
    required this.onLoadMore,
    required this.child,
  });

  bool _check(int depth, ScrollMetrics metrics) {
    if (depth == 0 && metrics.extentAfter < 400) onLoadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Metrics change when a page is added, so a short list keeps loading until it fills the space
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _check(n.depth, n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _check(n.depth, n.metrics),
        child: child,
      ),
    );
  }
}

class LoadingMoreBar extends StatelessWidget {
  final bool visible;

  const LoadingMoreBar({super.key, required this.visible});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 3,
    child: visible
        ? const LinearProgressIndicator(color: Colors.white, minHeight: 3)
        : null,
  );
}

class FormTitle extends StatelessWidget {
  final String text;

  const FormTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class FormHeader extends StatelessWidget {
  final String text;
  final bool enabled;

  const FormHeader(this.text, {super.key, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: FormTitle(text)),
        IconButton(
          key: const Key('form-close'),
          tooltip: "Close without saving",
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: enabled ? () => Navigator.maybePop(context) : null,
        ),
      ],
    );
  }
}

class DialogHeader extends StatelessWidget {
  final String text;
  final Color? color;

  const DialogHeader(this.text, {super.key, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
        const SizedBox(width: 8),
        IconButton(
          key: const Key('dialog-close'),
          tooltip: "Close",
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.close, color: color?.withValues(alpha: 0.8)),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

// The "+" next to a list field, for adding an entry the list doesn't have yet without leaving the form
class AddNewButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onPressed;

  const AddNewButton({super.key, required this.tooltip, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      icon: const Icon(Icons.add_circle_outline, color: Colors.white),
      onPressed: onPressed,
    );
  }
}

class FormLabel extends StatelessWidget {
  final String text;
  final double width;

  const FormLabel(this.text, {super.key, this.width = 120});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.label,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}

class FieldRow extends StatelessWidget {
  final String label;
  final Widget child;

  const FieldRow({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        // Keeps the label next to the field's first line when it shows an error
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormLabel(label),
          const SizedBox(width: 20),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class TwoColumns extends StatelessWidget {
  final Widget left;
  final Widget right;

  const TwoColumns({super.key, required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 48),
        Expanded(child: right),
      ],
    );
  }
}

class FormDivider extends StatelessWidget {
  const FormDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Divider(color: Colors.white70, thickness: 1.5),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorBanner({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.label.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(color: Colors.white)),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text(
                "Retry",
                style: TextStyle(color: AppColors.accent),
              ),
            ),
        ],
      ),
    );
  }
}

class DateFormField extends FormField<DateTime> {
  DateFormField({
    super.key,
    required String requiredMessage,
    required DateTime firstDate,
    required DateTime lastDate,
    super.onSaved,
    super.initialValue,
  }) : super(
         validator: (v) => v == null ? requiredMessage : null,
         builder: (field) => InkWell(
           onTap: () async {
             final now = DateTime.now();
             final initial =
                 field.value ?? (now.isAfter(lastDate) ? lastDate : now);
             final picked = await showDatePicker(
               context: field.context,
               initialDate: initial,
               firstDate: firstDate,
               lastDate: lastDate,
             );
             if (picked != null) field.didChange(picked);
           },
           child: InputDecorator(
             isEmpty: field.value == null,
             decoration: formInput("Pick a date").copyWith(
               errorText: field.errorText,
               suffixIcon: const Icon(
                 Icons.calendar_today,
                 color: Colors.white70,
                 size: 16,
               ),
               suffixIconConstraints: const BoxConstraints(minWidth: 32),
             ),
             child: Text(
               field.value == null ? "" : formatDate(field.value!),
               style: formInputText,
             ),
           ),
         ),
       );
}

class FormDropdown<T> extends StatelessWidget {
  final T? value;
  final String? hint;
  final List<T> items;
  final String Function(T) label;
  final String? requiredMessage;
  final ValueChanged<T?> onChanged;

  const FormDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.label,
    required this.onChanged,
    this.hint = "Select",
    this.requiredMessage,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      // Rebuilt when the value is set from code, e.g. after adding a new entry
      key: ValueKey(value),
      initialValue: value,
      isDense: true,
      isExpanded: true,
      dropdownColor: AppColors.topBar,
      style: formInputText,
      iconEnabledColor: Colors.white,
      decoration: formInput(hint),
      items: items
          .map(
            (i) => DropdownMenuItem(
              value: i,
              child: Text(label(i), overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      validator: requiredMessage == null
          ? null
          : (v) => v == null ? requiredMessage : null,
      onChanged: onChanged,
    );
  }
}

// Round picture with the first letter when there's none
class ImageAvatar extends StatelessWidget {
  final String? url;
  final String fallback;
  final double radius;

  const ImageAvatar({
    super.key,
    required this.url,
    required this.fallback,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.muted,
      backgroundImage: url != null
          ? NetworkImage(url!, headers: imageHeaders(url))
          : null,
      onBackgroundImageError: url != null ? (_, _) {} : null,
      child: url == null
          ? Text(
              fallback.isEmpty ? "?" : fallback.characters.first,
              style: const TextStyle(color: Colors.white),
            )
          : null,
    );
  }
}

// Search-as-you-type over a list already loaded from the API
class SearchPicker<T extends Object> extends StatefulWidget {
  final T? selected;
  final String hint;
  final bool pill;
  final List<T> Function(String) search;
  final String Function(T) displayName;
  final Widget Function(T)? leading;
  final ValueChanged<T?> onChanged;

  const SearchPicker({
    super.key,
    required this.selected,
    required this.hint,
    required this.search,
    required this.displayName,
    required this.onChanged,
    this.leading,
    this.pill = false,
  });

  @override
  State<SearchPicker<T>> createState() => _SearchPickerState<T>();
}

class _SearchPickerState<T extends Object> extends State<SearchPicker<T>> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selected != null) {
      return InputDecorator(
        decoration: formInput(null).copyWith(
          suffixIcon: IconButton(
            tooltip: "Remove",
            icon: const Icon(Icons.close, color: Colors.white70, size: 16),
            onPressed: () => widget.onChanged(null),
          ),
          suffixIconConstraints: const BoxConstraints(minWidth: 32),
        ),
        child: Text(widget.displayName(widget.selected!), style: formInputText),
      );
    }

    return RawAutocomplete<T>(
      textEditingController: _controller,
      focusNode: _focusNode,
      optionsBuilder: (value) => widget.search(value.text),
      displayStringForOption: widget.displayName,
      onSelected: (item) {
        _controller.clear();
        widget.onChanged(item);
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmit) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          style: widget.pill
              ? const TextStyle(color: AppColors.accentText, fontSize: 13)
              : formInputText,
          onSubmitted: (_) => onSubmit(),
          decoration: widget.pill
              ? InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFD9B8E0),
                  hintText: widget.hint,
                  hintStyle: const TextStyle(
                    color: AppColors.accentText,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.accentText,
                    size: 18,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                )
              : formInput(widget.hint).copyWith(
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white60,
                    size: 18,
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 32),
                ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            color: AppColors.sidebar,
            borderRadius: BorderRadius.circular(6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260, maxWidth: 320),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: options
                    .map(
                      (item) => ListTile(
                        dense: true,
                        leading: widget.leading?.call(item),
                        title: Text(
                          widget.displayName(item),
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () => onSelected(item),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class NoCrewRolesNote extends StatelessWidget {
  const NoCrewRolesNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.info_outline, color: Colors.white70, size: 16),
        SizedBox(width: 6),
        Flexible(
          child: Text(
            "Add a crew role (e.g. Actor) in Reference data before adding "
            "cast and crew.",
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class RoleRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final CrewRole role;
  final List<CrewRole> roles;
  final String characterName;
  final ValueChanged<CrewRole> onRoleChanged;
  final ValueChanged<String> onCharacterChanged;
  final VoidCallback onRemove;

  const RoleRow({
    super.key,
    required this.leading,
    required this.title,
    required this.role,
    required this.roles,
    required this.characterName,
    required this.onRoleChanged,
    required this.onCharacterChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 10),
          SizedBox(
            width: 150,
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(
            width: 130,
            child: FormDropdown<CrewRole>(
              value: role,
              hint: null,
              items: roles,
              label: (r) => r.name,
              onChanged: (r) => onRoleChanged(r!),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: role.isActor
                ? TextFormField(
                    initialValue: characterName,
                    style: formInputText,
                    decoration: formInput("Character"),
                    onChanged: onCharacterChanged,
                  )
                : const SizedBox.shrink(),
          ),
          IconButton(
            tooltip: "Remove",
            icon: const Icon(Icons.close, color: Colors.white70, size: 18),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class ImagePickerField extends StatelessWidget {
  final PickedImage? image;
  final ValueChanged<PickedImage?> onChanged;
  final String? existingUrl;
  final VoidCallback? onRemoveExisting;
  final double previewWidth;
  final double previewHeight;

  const ImagePickerField({
    super.key,
    required this.image,
    required this.onChanged,
    this.existingUrl,
    this.onRemoveExisting,
    this.previewWidth = 40,
    this.previewHeight = 56,
  });

  Future<void> _pick(BuildContext context) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;

    final name = file.name.toLowerCase();
    if (!(name.endsWith(".jpg") ||
        name.endsWith(".jpeg") ||
        name.endsWith(".png"))) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pick a JPEG or PNG image")),
        );
      }
      return;
    }
    onChanged(PickedImage(await file.readAsBytes(), file.name));
  }

  @override
  Widget build(BuildContext context) {
    if (image != null) {
      return Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Image.memory(
              image!.bytes,
              width: previewWidth,
              height: previewHeight,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              image!.fileName,
              overflow: TextOverflow.ellipsis,
              style: formInputText,
            ),
          ),
          IconButton(
            tooltip: "Change",
            icon: const Icon(Icons.swap_horiz, color: Colors.white70, size: 18),
            onPressed: () => _pick(context),
          ),
          IconButton(
            tooltip: "Remove",
            icon: const Icon(Icons.close, color: Colors.white70, size: 18),
            onPressed: () => onChanged(null),
          ),
        ],
      );
    }

    if (existingUrl != null) {
      return Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Image.network(
              existingUrl!,
              headers: imageHeaders(existingUrl),
              width: previewWidth,
              height: previewHeight,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => SizedBox(
                width: previewWidth,
                height: previewHeight,
                child: const ColoredBox(
                  color: AppColors.tile,
                  child: Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "Current image",
              overflow: TextOverflow.ellipsis,
              style: formInputText,
            ),
          ),
          IconButton(
            tooltip: "Change",
            icon: const Icon(Icons.swap_horiz, color: Colors.white70, size: 18),
            onPressed: () => _pick(context),
          ),
          if (onRemoveExisting != null)
            IconButton(
              tooltip: "Remove",
              icon: const Icon(Icons.close, color: Colors.white70, size: 18),
              onPressed: onRemoveExisting,
            ),
        ],
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => _pick(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.tile,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "upload image",
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(width: 8),
              Icon(Icons.image, color: Colors.white70, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

const deleteColor = Color(0xFF8E1B3A);

// Asks before something like a delete; true when confirmed
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.sidebar,
      title: DialogHeader(title),
      content: SizedBox(
        width: 380,
        child: Text(message, style: const TextStyle(color: Colors.white70)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel", style: TextStyle(color: Colors.white)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            action,
            style: const TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
  return result == true;
}

enum DeletedChoice { restore, purge }

// What to do with a soft-deleted title or person: bring it back, or remove it
// for good (which then asks again, see confirmDialog). Null when cancelled.
Future<DeletedChoice?> deletedRecordDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<DeletedChoice>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.sidebar,
      title: DialogHeader(title),
      content: SizedBox(
        width: 380,
        child: Text(message, style: const TextStyle(color: Colors.white70)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.white)),
        ),
        TextButton(
          key: const Key('deleted-purge'),
          onPressed: () => Navigator.pop(context, DeletedChoice.purge),
          child: const Text(
            "Delete for good",
            style: TextStyle(color: Color(0xFFE57373)),
          ),
        ),
        TextButton(
          key: const Key('deleted-restore'),
          onPressed: () => Navigator.pop(context, DeletedChoice.restore),
          child: const Text(
            "Restore",
            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}

class DeletedLabel extends StatelessWidget {
  const DeletedLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        "deleted",
        style: TextStyle(
          color: Colors.white70,
          fontSize: 11,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

class FormActions extends StatelessWidget {
  final bool saving;
  final VoidCallback onSave;
  final String saveLabel;
  final VoidCallback? onDelete;

  const FormActions({
    super.key,
    required this.saving,
    required this.onSave,
    this.saveLabel = "Upload",
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    ButtonStyle style(Color background, Color foreground) =>
        TextButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (onDelete != null) ...[
          TextButton.icon(
            key: const Key('delete-button'),
            style: style(deleteColor, Colors.white),
            onPressed: saving ? null : onDelete,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text(
              "Delete",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Spacer(),
        ],
        TextButton(
          style: style(AppColors.muted, AppColors.label),
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text(
            "Cancel",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 16),
        TextButton(
          style: style(AppColors.accent, AppColors.accentText),
          onPressed: saving ? null : onSave,
          child: saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accentText,
                  ),
                )
              : Text(
                  saveLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
