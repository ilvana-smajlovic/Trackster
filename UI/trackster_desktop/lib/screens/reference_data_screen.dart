import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/reference_data_provider.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

String _plural(int n, String singular, String plural) =>
    n == 1 ? "1 $singular" : "$n $plural";

class ReferenceDataScreen extends StatefulWidget {
  const ReferenceDataScreen({super.key});

  @override
  State<ReferenceDataScreen> createState() => _ReferenceDataScreenState();
}

class _ReferenceDataScreenState extends State<ReferenceDataScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<ReferenceDataProvider>().start();
    });
  }

  Future<void> _edit(ReferenceDataProvider provider, [ReferenceItem? item]) {
    return showDialog(
      context: context,
      builder: (_) => ReferenceItemDialog(
        kind: provider.kind,
        item: item,
        onSave: (name, url) => provider.save(item, name, url),
      ),
    );
  }

  Future<void> _delete(
    ReferenceDataProvider provider,
    ReferenceItem item,
  ) async {
    final kind = provider.kind;
    final uses = provider.usesOf(item);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: DialogHeader(
          "Delete ${kind.singular} \"${item.name}\"?",
          color: null,
        ),
        content: Text(
          uses > 0
              ? "It will be taken off ${_plural(uses, "title", "titles")}."
              : "This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await provider.remove(item);
      messenger.showSnackBar(
        SnackBar(content: Text("Deleted \"${item.name}\"")),
      );
    } on SessionExpiredException {
      // Already back on the login screen
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text("$e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferenceDataProvider>();
    final kind = provider.kind;

    return AdminShell(
      section: AdminSection.referenceData,
      searchHint: "Search ${kind.title.toLowerCase()}",
      onSearch: provider.search,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const FormTitle("Reference data"),
                const Spacer(),
                ElevatedButton.icon(
                  key: const Key('reference-add'),
                  onPressed: () => _edit(provider),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text("Add ${kind.singular}"),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in ReferenceKind.all)
                  ChoiceChip(
                    key: Key('reference-${k.endpoint}'),
                    label: Text(k.title),
                    selected: k == kind,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.tile,
                    labelStyle: TextStyle(
                      color: k == kind ? AppColors.accentText : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      if (k != kind) provider.open(k);
                    },
                  ),
              ],
            ),
            if (kind.note != null) ...[
              const SizedBox(height: 10),
              Text(
                kind.note!,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            Expanded(child: _body(provider)),
          ],
        ),
      ),
    );
  }

  Widget _body(ReferenceDataProvider provider) {
    final kind = provider.kind;
    if (provider.loadError != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: ErrorBanner(
          message: provider.loadError!,
          onRetry: provider.load,
        ),
      );
    }
    if (provider.isLoading && provider.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (provider.items.isEmpty) {
      return Text(
        "No ${kind.title.toLowerCase()} found",
        style: const TextStyle(color: Colors.white70),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        children: [
          _Row(
            header: true,
            name: "Name",
            url: kind.hasUrl ? "Website" : null,
            used: "Used by",
          ),
          if (provider.isLoading)
            const LinearProgressIndicator(minHeight: 2, color: Colors.white),
          Expanded(
            child: ListView.separated(
              itemCount: provider.items.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: AppColors.cardDivider),
              itemBuilder: (_, i) {
                final item = provider.items[i];
                final uses = provider.usesOf(item);
                final builtIn = kind.isBuiltIn(item);
                // In-use entries can't be deleted, except tags; built-in ones never
                final canDelete =
                    !builtIn && (uses == 0 || kind.deleteDetaches);
                return _Row(
                  highlight: item.id == provider.recentId,
                  name: item.name,
                  url: kind.hasUrl ? item.url ?? "" : null,
                  used: uses == 0 ? "Not used" : "$uses ${kind.usedBy}",
                  actions: [
                    IconButton(
                      tooltip: builtIn
                          ? "Built in, so it can't be renamed: ${kind.builtInReason}"
                          : "Edit",
                      icon: Icon(
                        Icons.edit,
                        color: builtIn
                            ? AppColors.label.withValues(alpha: 0.35)
                            : AppColors.label,
                        size: 20,
                      ),
                      onPressed: builtIn ? null : () => _edit(provider, item),
                    ),
                    IconButton(
                      tooltip: builtIn
                          ? "Built in, so it can't be deleted: ${kind.builtInReason}"
                          : canDelete
                          ? "Delete"
                          : "Used by $uses ${kind.usedBy}, so it can't be deleted",
                      icon: Icon(
                        Icons.delete_outline,
                        color: canDelete
                            ? AppColors.label
                            : AppColors.label.withValues(alpha: 0.35),
                        size: 20,
                      ),
                      onPressed: canDelete
                          ? () => _delete(provider, item)
                          : null,
                    ),
                  ],
                );
              },
            ),
          ),
          Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              _plural(
                provider.items.length,
                kind.singular,
                kind.title.toLowerCase(),
              ),
              style: const TextStyle(color: AppColors.label, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String name;
  final String? url;
  final String used;
  final bool header;
  final bool highlight;
  final List<Widget> actions;

  const _Row({
    required this.name,
    required this.url,
    required this.used,
    this.header = false,
    this.highlight = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: AppColors.label,
      fontSize: 13,
      fontWeight: header ? FontWeight.bold : FontWeight.normal,
    );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: header ? 12 : 2),
      decoration: header
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.label, width: 1.2),
              ),
            )
          : highlight
          ? BoxDecoration(color: AppColors.accent.withValues(alpha: 0.45))
          : null,
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: header
                  ? style
                  : style.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (url != null)
            Expanded(
              flex: 4,
              child: Text(url!, overflow: TextOverflow.ellipsis, style: style),
            ),
          Expanded(flex: 2, child: Text(used, style: style)),
          SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actions,
            ),
          ),
        ],
      ),
    );
  }
}

// Adds a new entry to [kind]'s list from another form, without leaving it
Future<Map<String, dynamic>?> addReferenceEntry(
  BuildContext context,
  ReferenceKind kind,
) {
  final provider = context.read<ReferenceDataProvider>();
  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) => ReferenceItemDialog(
      kind: kind,
      onSave: (name, url) => provider.insertInto(kind, name, url),
    ),
  );
}

class ReferenceItemDialog extends StatefulWidget {
  final ReferenceKind kind;
  final ReferenceItem? item;
  final Future<Map<String, dynamic>> Function(String name, String? url) onSave;

  const ReferenceItemDialog({
    super.key,
    required this.kind,
    required this.onSave,
    this.item,
  });

  @override
  State<ReferenceItemDialog> createState() => _ReferenceItemDialogState();
}

class _ReferenceItemDialogState extends State<ReferenceItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name ?? "");
  late final _url = TextEditingController(text: widget.item?.url ?? "");
  bool _saving = false;
  String? _error;

  ReferenceKind get _kind => widget.kind;

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? "";
    if (name.isEmpty) return "Name is required";
    if (name.length > _kind.maxLength) {
      return "Name can be at most ${_kind.maxLength} characters";
    }
    return null;
  }

  String? _validateUrl(String? value) {
    final url = value?.trim() ?? "";
    if (url.isEmpty) return "Website is required";
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !(uri.scheme == "http" || uri.scheme == "https") ||
        uri.host.isEmpty) {
      return "Must be a link starting with http:// or https://";
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final adding = widget.item == null;
    try {
      final saved = await widget.onSave(_name.text, _url.text);
      // Says what was saved, e.g. 'Genre "Drama" added'
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${_capitalized(_kind.singular)} "${_name.text.trim()}" ${adding ? "added" : "saved"}',
          ),
        ),
      );
      if (mounted) Navigator.pop(context, saved);
    } on SessionExpiredException {
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = "$e";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final adding = widget.item == null;
    return AlertDialog(
      title: DialogHeader(
        adding ? "Add ${_kind.singular}" : "Edit ${_kind.singular}",
        color: null,
      ),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const Key('reference-name'),
                controller: _name,
                autofocus: true,
                maxLength: _kind.maxLength,
                decoration: const InputDecoration(labelText: "Name"),
                validator: _validateName,
                onFieldSubmitted: (_) =>
                    _kind.hasUrl || _saving ? null : _save(),
              ),
              if (_kind.hasUrl)
                TextFormField(
                  key: const Key('reference-url'),
                  controller: _url,
                  decoration: const InputDecoration(
                    labelText: "Website",
                    hintText: "https://",
                  ),
                  validator: _validateUrl,
                  onFieldSubmitted: (_) => _saving ? null : _save(),
                ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  key: const Key('reference-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          key: const Key('reference-save'),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text("Save"),
        ),
      ],
    );
  }
}

String _capitalized(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
