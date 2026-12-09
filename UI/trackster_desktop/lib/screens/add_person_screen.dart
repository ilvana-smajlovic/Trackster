import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/gender.dart';
import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/models/person.dart';
import 'package:trackster_desktop/providers/add_person_provider.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/reference_data_provider.dart';
import 'package:trackster_desktop/screens/reference_data_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

String _mediaName(Media m) => m.release_date == null
    ? (m.title ?? "")
    : "${m.title ?? ''} (${m.release_date!.year})";

Widget _posterThumb(Media m) {
  final url = imageUrl(m.picture);
  const placeholder = SizedBox(
    width: 24,
    height: 36,
    child: ColoredBox(
      color: AppColors.tile,
      child: Icon(Icons.movie, color: Colors.white54, size: 14),
    ),
  );
  return ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: url == null
        ? placeholder
        : Image.network(
            url,
            headers: imageHeaders(url),
            width: 24,
            height: 36,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => placeholder,
          ),
  );
}

class AddPersonScreen extends StatefulWidget {
  final Person? person;

  const AddPersonScreen({super.key, this.person});

  @override
  State<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends State<AddPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  PersonDraft _draft = PersonDraft();

  bool get _editing => widget.person != null;

  bool _loadingPerson = false;
  String? _loadError;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final provider = context.read<AddPersonProvider>();
    if (_editing) setState(() => _loadingPerson = true);
    await provider.loadOptions();
    if (!_editing || !mounted) return;

    setState(() => _loadError = null);
    try {
      final draft = await provider.loadDraft(widget.person!);
      if (mounted) setState(() => _draft = draft);
    } catch (e) {
      if (mounted) setState(() => _loadError = "Couldn't load the person: $e");
    } finally {
      if (mounted) setState(() => _loadingPerson = false);
    }
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _saving = true);
    try {
      final provider = context.read<AddPersonProvider>();
      final person = _editing
          ? await provider.updatePerson(_draft)
          : await provider.createPerson(_draft);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${person.name} ${person.last_name} was ${_editing ? 'saved' : 'added'}",
          ),
        ),
      );
      // Back to the list, which shows this person first
      Navigator.pop(context, person);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // Soft delete, after asking: they drop out of every cast list, and can be restored from People
  Future<void> _delete() async {
    final person = widget.person!;
    final name = AddPersonProvider.fullName(person);
    final ok = await confirmDialog(
      context,
      title: "Delete $name?",
      message:
          "They'll be taken out of the cast and crew of every title. "
          "Their roles are kept, so they can be restored from People.",
      action: "Delete",
    );
    if (!ok || !mounted) return;

    final provider = context.read<AddPersonProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await provider.deletePerson(person);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text("$name was deleted"),
          persist: false,
          action: SnackBarAction(
            label: "Undo",
            onPressed: () async {
              try {
                await provider.restorePerson(person);
                // People was reloaded when this screen closed, so again now
                await provider.reload();
                messenger.showSnackBar(
                  SnackBar(content: Text("$name was restored")),
                );
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text("Couldn't restore them: $e")),
                );
              }
            },
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = "Couldn't delete them: $e");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddPersonProvider>();

    return AdminShell(
      section: _editing ? AdminSection.people : AdminSection.home,
      child: provider.isLoadingOptions || _loadingPerson
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _loadError != null
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topLeft,
                child: ErrorBanner(message: _loadError!, onRetry: _load),
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 32, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FormHeader(
                      _editing ? "Edit person" : "Add new person",
                      enabled: !_saving,
                    ),
                    if (provider.optionsError != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(
                        message: provider.optionsError!,
                        onRetry: provider.loadOptions,
                      ),
                    ],
                    const SizedBox(height: 20),
                    TwoColumns(left: _detailsColumn(), right: _photoColumn()),
                    const FormDivider(),
                    TwoColumns(
                      left: _biographyColumn(),
                      right: _creditsColumn(provider),
                    ),
                    const SizedBox(height: 24),
                    if (_error != null) ...[
                      ErrorBanner(message: _error!),
                      const SizedBox(height: 12),
                    ],
                    FormActions(
                      saving: _saving,
                      onSave: _save,
                      saveLabel: _editing ? "Save" : "Upload",
                      onDelete: _editing ? _delete : null,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _detailsColumn() {
    final genders = context.watch<AddPersonProvider>().genders;
    return Column(
      children: [
        FieldRow(
          label: "First name",
          child: TextFormField(
            initialValue: _draft.name,
            style: formInputText,
            decoration: formInput("First name"),
            maxLength: 100,
            validator: (v) =>
                v == null || v.trim().isEmpty ? "First name is required" : null,
            onSaved: (v) => _draft.name = v!.trim(),
          ),
        ),
        FieldRow(
          label: "Last name",
          child: TextFormField(
            initialValue: _draft.lastName,
            style: formInputText,
            decoration: formInput("Last name"),
            maxLength: 100,
            validator: (v) =>
                v == null || v.trim().isEmpty ? "Last name is required" : null,
            onSaved: (v) => _draft.lastName = v!.trim(),
          ),
        ),
        FieldRow(
          label: "Birthday",
          child: DateFormField(
            initialValue: _draft.birthday,
            requiredMessage: "Birthday is required",
            firstDate: DateTime(1850),
            lastDate: DateTime.now(),
            onSaved: (v) => _draft.birthday = v,
          ),
        ),
        FieldRow(
          label: "Gender",
          child: GenderField(
            genders: genders,
            value: _draft.genderId,
            onChanged: (v) => setState(() => _draft.genderId = v),
          ),
        ),
      ],
    );
  }

  Widget _photoColumn() {
    return FieldRow(
      label: "Photo",
      child: ImagePickerField(
        image: _draft.photo,
        existingUrl: imageUrl(_draft.existingPicture),
        onRemoveExisting: () => setState(() => _draft.existingPicture = null),
        previewWidth: 90,
        previewHeight: 120,
        onChanged: (img) => setState(() => _draft.photo = img),
      ),
    );
  }

  Widget _biographyColumn() {
    return FieldRow(
      label: "Biography",
      child: TextFormField(
        initialValue: _draft.biography,
        style: formInputText,
        minLines: 5,
        maxLines: 10,
        decoration: formInput("Add biography"),
        maxLength: 4000,
        validator: (v) =>
            v == null || v.trim().isEmpty ? "Biography is required" : null,
        onSaved: (v) => _draft.biography = v!.trim(),
      ),
    );
  }

  Widget _creditsColumn(AddPersonProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FormLabel("Known for", width: 160),
        const SizedBox(height: 10),
        if (provider.crewRoles.isEmpty)
          const NoCrewRolesNote()
        else
          SizedBox(
            width: 260,
            child: SearchPicker<Media>(
              selected: null,
              hint: "Search media",
              pill: true,
              search: (q) => provider
                  .searchMedia(q)
                  .where((m) => !_draft.credits.any((c) => c.media == m))
                  .toList(),
              displayName: _mediaName,
              leading: _posterThumb,
              onChanged: (m) {
                final actor =
                    provider.crewRoleNamed("Actor") ?? provider.crewRoles.first;
                if (m != null) {
                  setState(() => _draft.credits.add(Credit(m, actor)));
                }
              },
            ),
          ),
        const SizedBox(height: 10),
        for (final credit in _draft.credits)
          RoleRow(
            key: ObjectKey(credit),
            leading: _posterThumb(credit.media),
            title: _mediaName(credit.media),
            role: credit.role,
            roles: provider.crewRoles,
            characterName: credit.characterName,
            onRoleChanged: (r) => setState(() => credit.role = r),
            onCharacterChanged: (v) => credit.characterName = v,
            onRemove: () => setState(() => _draft.credits.remove(credit)),
          ),
      ],
    );
  }
}

class GenderField extends StatelessWidget {
  final List<Gender> genders;
  final int? value;
  final ValueChanged<int?> onChanged;

  const GenderField({
    super.key,
    required this.genders,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: FormDropdown<int>(
            value: value,
            items: [
              for (final g in genders) g.gender_id!,
              // Until the list loads, keeps the saved one selectable
              if (value != null && !genders.any((g) => g.gender_id == value))
                value!,
            ],
            label: (id) =>
                genders
                    .where((g) => g.gender_id == id)
                    .firstOrNull
                    ?.gender_name ??
                "",
            requiredMessage: "Gender is required",
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 6),
        AddNewButton(
          tooltip: "Add a new gender",
          onPressed: () async {
            final saved = await addReferenceEntry(
              context,
              ReferenceKind.genders,
            );
            if (saved == null) return;
            final gender = Gender.fromJson(saved);
            genders.add(gender);
            onChanged(gender.gender_id);
          },
        ),
      ],
    );
  }
}

class QuickAddPersonDialog extends StatefulWidget {
  const QuickAddPersonDialog({super.key});

  @override
  State<QuickAddPersonDialog> createState() => _QuickAddPersonDialogState();
}

class _QuickAddPersonDialogState extends State<QuickAddPersonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _draft = PersonDraft();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AddPersonProvider>();
    // The gender list comes with the person form's other lists
    if (provider.genders.isEmpty) Future.microtask(provider.loadOptions);
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _saving = true);
    try {
      final person = await context.read<AddPersonProvider>().createPerson(
        _draft,
      );
      if (mounted) Navigator.pop(context, person);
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
    final provider = context.watch<AddPersonProvider>();
    return AlertDialog(
      backgroundColor: AppColors.sidebar,
      title: const DialogHeader("Add new person"),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FieldRow(
                  label: "First name",
                  child: TextFormField(
                    key: const Key('quick-person-name'),
                    autofocus: true,
                    style: formInputText,
                    decoration: formInput("First name"),
                    maxLength: 100,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? "First name is required"
                        : null,
                    onSaved: (v) => _draft.name = v!.trim(),
                  ),
                ),
                FieldRow(
                  label: "Last name",
                  child: TextFormField(
                    key: const Key('quick-person-last-name'),
                    style: formInputText,
                    decoration: formInput("Last name"),
                    maxLength: 100,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? "Last name is required"
                        : null,
                    onSaved: (v) => _draft.lastName = v!.trim(),
                  ),
                ),
                FieldRow(
                  label: "Birthday",
                  child: DateFormField(
                    requiredMessage: "Birthday is required",
                    firstDate: DateTime(1850),
                    lastDate: DateTime.now(),
                    onSaved: (v) => _draft.birthday = v,
                  ),
                ),
                FieldRow(
                  label: "Gender",
                  child: GenderField(
                    genders: provider.genders,
                    value: _draft.genderId,
                    onChanged: (v) => setState(() => _draft.genderId = v),
                  ),
                ),
                FieldRow(
                  label: "Photo",
                  child: ImagePickerField(
                    image: _draft.photo,
                    onChanged: (img) => setState(() => _draft.photo = img),
                  ),
                ),
                FieldRow(
                  label: "Biography",
                  child: TextFormField(
                    style: formInputText,
                    minLines: 3,
                    maxLines: 5,
                    decoration: formInput("Add biography"),
                    maxLength: 4000,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? "Biography is required"
                        : null,
                    onSaved: (v) => _draft.biography = v!.trim(),
                  ),
                ),
                if (_error != null) ErrorBanner(message: _error!),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.white)),
        ),
        TextButton(
          key: const Key('quick-person-save'),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                )
              : const Text(
                  "Add",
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
