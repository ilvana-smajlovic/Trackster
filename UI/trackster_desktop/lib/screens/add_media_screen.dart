import 'package:trackster_desktop/models/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/genre.dart';
import 'package:trackster_desktop/models/language.dart';
import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/models/person.dart';
import 'package:trackster_desktop/models/streaming_service.dart';
import 'package:trackster_desktop/providers/add_media_provider.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/media_provider.dart';
import 'package:trackster_desktop/providers/reference_data_provider.dart';
import 'package:trackster_desktop/screens/add_person_screen.dart';
import 'package:trackster_desktop/screens/reference_data_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

String _formatRating(double r) =>
    r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toString();

String _fullName(Person p) => "${p.name ?? ''} ${p.last_name ?? ''}".trim();

Widget _personAvatar(Person p) =>
    ImageAvatar(url: imageUrl(p.picture), fallback: p.name ?? "");

class AddMediaScreen extends StatefulWidget {
  final Media? media;

  const AddMediaScreen({super.key, this.media});

  @override
  State<AddMediaScreen> createState() => _AddMediaScreenState();
}

class _AddMediaScreenState extends State<AddMediaScreen> {
  final _formKey = GlobalKey<FormState>();
  MediaDraft _draft = MediaDraft();

  bool get _editing => widget.media != null;

  // While editing, the saved media is loaded after the lookup lists
  bool _loadingMedia = false;
  String? _loadMediaError;

  Person? _director;
  Person? _creator;

  final List<CastMember> _cast = [];

  bool _saving = false;
  String? _error;

  String? _state;
  List<String> _actions = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final provider = context.read<AddMediaProvider>();
    if (_editing) {
      setState(() => _loadingMedia = true);
    }
    await provider.loadOptions();
    if (!mounted) return;
    if (!_editing) {
      // New titles start on Released
      final released = provider.statuses
          .where((s) => s.status_name?.toLowerCase() == "released")
          .firstOrNull;
      if (_draft.statusId == null && released != null) {
        setState(() => _draft.statusId = released.media_status_id);
      }
      return;
    }

    setState(() => _loadMediaError = null);
    try {
      final results = await Future.wait<Object>([
        provider.loadDraft(widget.media!),
        provider.allowedActions(widget.media!.media_id!),
      ]);
      final draft = results[0] as MediaDraft;
      if (!mounted) return;
      _state = widget.media!.state_machine ?? MediaStates.active;
      _actions = results[1] as List<String>;

      // Director and Creator have their own fields; everyone else is cast
      final directorRole = provider.crewRoleNamed("Director");
      final creatorRole = provider.crewRoleNamed("Creator");
      final director = draft.castAndCrew
          .where((m) => m.role == directorRole)
          .firstOrNull;
      final creator = draft.castAndCrew
          .where((m) => m.role == creatorRole)
          .firstOrNull;

      setState(() {
        _draft = draft;
        _director = director?.person;
        _creator = creator?.person;
        _cast
          ..clear()
          ..addAll(
            draft.castAndCrew.where((m) => m != director && m != creator),
          );
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadMediaError = "Couldn't load the media: $e");
      }
    } finally {
      if (mounted) setState(() => _loadingMedia = false);
    }
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final provider = context.read<AddMediaProvider>();
    final directorRole = provider.crewRoleNamed("Director");
    final creatorRole = provider.crewRoleNamed("Creator");
    _draft.castAndCrew = [
      if (_director != null && directorRole != null)
        CastMember(_director!, directorRole),
      if (_creator != null && creatorRole != null)
        CastMember(_creator!, creatorRole),
      ..._cast,
    ];

    setState(() => _saving = true);
    try {
      final media = _editing
          ? await provider.updateMedia(_draft)
          : await provider.createMedia(_draft);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "\"${media.title}\" was ${_editing ? 'saved' : 'added'}",
          ),
        ),
      );
      // Back to Home, which lists this title first
      Navigator.pop(context, media);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changeState(String action) async {
    final media = widget.media!;
    final title = media.title ?? "this title";
    if (action == MediaActions.hide) {
      final ok = await confirmDialog(
        context,
        title: "Hide \"$title\"?",
        message:
            "Users won't see it until it's moved back to drafts and "
            "published again. Nothing about it is deleted.",
        action: "Hide",
      );
      if (!ok || !mounted) return;
    }

    final provider = context.read<AddMediaProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await provider.changeState(media.media_id!, action);
      final actions = await provider.allowedActions(media.media_id!);
      if (!mounted) return;
      media.state_machine = saved.state_machine;
      setState(() {
        _state = saved.state_machine;
        _actions = actions;
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (action) {
            MediaActions.activate => "\"$title\" was published",
            MediaActions.hide => "\"$title\" was hidden",
            _ => "\"$title\" was moved back to drafts",
          }),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = "Couldn't change its status: $e");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _stateBar() {
    final (label, note) = switch (_state) {
      MediaStates.draft => (
        "Draft",
        "Users don't see it until it's published.",
      ),
      MediaStates.hidden => (
        "Hidden",
        "Taken out of the catalogue. Move it back to drafts to publish it again.",
      ),
      _ => ("Published", "Users can see it."),
    };
    Widget button(String action, String text, IconData icon) => Padding(
      padding: const EdgeInsets.only(left: 8),
      child: OutlinedButton.icon(
        key: Key('state-$action'),
        onPressed: _saving ? null : () => _changeState(action),
        icon: Icon(icon, size: 16),
        label: Text(text),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white54),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          const Icon(Icons.flag_outlined, color: Colors.white70, size: 18),
          const SizedBox(width: 8),
          Text(
            "Status: $label",
            key: const Key('media-state'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              note,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          if (_actions.contains(MediaActions.activate))
            button(MediaActions.activate, "Publish", Icons.public),
          if (_actions.contains(MediaActions.hide))
            button(MediaActions.hide, "Hide", Icons.visibility_off_outlined),
          if (_actions.contains(MediaActions.edit))
            button(MediaActions.edit, "Move back to drafts", Icons.edit_note),
        ],
      ),
    );
  }

  // Soft delete, after asking
  Future<void> _delete() async {
    final media = widget.media!;
    final title = media.title ?? "this title";
    final ok = await confirmDialog(
      context,
      title: "Delete \"$title\"?",
      message:
          "Users won't see it any more, and it's taken off their "
          "favorites and watchlists. Its reviews, cast, genres and tags are "
          "kept, so it can be restored from Home.",
      action: "Delete",
    );
    if (!ok || !mounted) return;

    final provider = context.read<AddMediaProvider>();
    // Home's list, reloaded after an undo so the title stops looking deleted
    final mediaList = context.read<MediaProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await provider.deleteMedia(media);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text("\"$title\" was deleted"),
          persist: false,
          action: SnackBarAction(
            label: "Undo",
            onPressed: () async {
              try {
                await provider.restoreMedia(media);
                await mediaList.reload();
                messenger.showSnackBar(
                  SnackBar(content: Text("\"$title\" was restored")),
                );
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text("Couldn't restore it: $e")),
                );
              }
            },
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = "Couldn't delete it: $e");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddMediaProvider>();

    return AdminShell(
      section: AdminSection.home,
      child: provider.isLoadingOptions || _loadingMedia
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _loadMediaError != null
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topLeft,
                child: ErrorBanner(message: _loadMediaError!, onRetry: _load),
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
                      _editing ? "Edit media" : "Add new media",
                      enabled: !_saving,
                    ),
                    if (_editing && _state != null) ...[
                      const SizedBox(height: 12),
                      _stateBar(),
                    ],
                    if (!_editing) ...[
                      const SizedBox(height: 8),
                      const Text(
                        "New titles are saved as drafts: publish one from its edit screen when it's ready.",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                    if (provider.optionsError != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(
                        message: provider.optionsError!,
                        onRetry: provider.loadOptions,
                      ),
                    ],
                    const SizedBox(height: 20),
                    TwoColumns(
                      left: _detailsColumn(provider),
                      right: _assetsColumn(provider),
                    ),
                    const FormDivider(),
                    TwoColumns(
                      left: _castColumn(provider),
                      right: _typeColumn(),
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

  // A person who isn't in the list yet is added in a dialog, without leaving this form
  Future<void> _newPerson(void Function(Person) use) async {
    final person = await showDialog<Person>(
      context: context,
      builder: (_) => const QuickAddPersonDialog(),
    );
    if (person == null || !mounted) return;
    setState(() {
      context.read<AddMediaProvider>().people.add(person);
      use(person);
    });
  }

  Widget _withNewPerson(Widget picker, void Function(Person) use) => Row(
    children: [
      Expanded(child: picker),
      const SizedBox(width: 6),
      AddNewButton(
        tooltip: "Add a new person",
        onPressed: () => _newPerson(use),
      ),
    ],
  );

  Widget _withAddNew(
    Widget dropdown,
    ReferenceKind kind,
    void Function(Map<String, dynamic>) use,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: dropdown),
      const SizedBox(width: 6),
      AddNewButton(
        tooltip: "Add a new ${kind.singular}",
        onPressed: () async {
          final saved = await addReferenceEntry(context, kind);
          if (saved != null && mounted) setState(() => use(saved));
        },
      ),
    ],
  );

  Widget _detailsColumn(AddMediaProvider provider) {
    return Column(
      children: [
        FieldRow(
          label: "Title",
          child: TextFormField(
            initialValue: _draft.title,
            style: formInputText,
            decoration: formInput("Title"),
            maxLength: 200,
            validator: (v) =>
                v == null || v.trim().isEmpty ? "Title is required" : null,
            onSaved: (v) => _draft.title = v!.trim(),
          ),
        ),
        FieldRow(
          label: "Release date",
          child: DateFormField(
            initialValue: _draft.releaseDate,
            requiredMessage: "Release date is required",
            firstDate: DateTime(1880),
            lastDate: DateTime(DateTime.now().year + 10),
            onSaved: (v) => _draft.releaseDate = v,
          ),
        ),
        FieldRow(
          label: "Director",
          child: _withNewPerson(
            SearchPicker<Person>(
              selected: _director,
              hint: "Search people",
              search: provider.searchPeople,
              displayName: _fullName,
              leading: _personAvatar,
              onChanged: (p) => setState(() => _director = p),
            ),
            (p) => _director = p,
          ),
        ),
        FieldRow(
          label: "Creator",
          child: _withNewPerson(
            SearchPicker<Person>(
              selected: _creator,
              hint: "Search people",
              search: provider.searchPeople,
              displayName: _fullName,
              leading: _personAvatar,
              onChanged: (p) => setState(() => _creator = p),
            ),
            (p) => _creator = p,
          ),
        ),
        FieldRow(
          label: "Status",
          // The title statuses reference list (Reference data screen)
          child: FormDropdown<int>(
            value: _draft.statusId,
            items: [
              for (final s in provider.statuses) s.media_status_id!,
              // Until the list loads, keeps the saved one selectable
              if (_draft.statusId != null &&
                  !provider.statuses.any(
                    (s) => s.media_status_id == _draft.statusId,
                  ))
                _draft.statusId!,
            ],
            label: (id) =>
                provider.statuses
                    .where((s) => s.media_status_id == id)
                    .firstOrNull
                    ?.status_name ??
                "",
            requiredMessage: "Status is required",
            onChanged: (v) => setState(() => _draft.statusId = v),
          ),
        ),
        FieldRow(
          label: "Rating",
          child: TextFormField(
            initialValue: _editing ? _formatRating(_draft.rating) : null,
            style: formInputText,
            decoration: formInput("0 - 10"),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final rating = double.tryParse(v.trim());
              return rating == null || rating < 0 || rating > 10
                  ? "Enter a number from 0 to 10"
                  : null;
            },
            onSaved: (v) => _draft.rating = v == null || v.trim().isEmpty
                ? 0
                : double.parse(v.trim()),
          ),
        ),
      ],
    );
  }

  Widget _assetsColumn(AddMediaProvider provider) {
    return Column(
      children: [
        FieldRow(
          label: "Genre",
          child: _GenrePicker(
            all: provider.genres,
            selected: _draft.genres,
            onChanged: () => setState(() {}),
            onAddNew: () async {
              final saved = await addReferenceEntry(
                context,
                ReferenceKind.genres,
              );
              if (saved == null) return;
              final genre = Genre.fromJson(saved);
              setState(() {
                provider.genres.add(genre);
                _draft.genres.add(genre);
              });
            },
          ),
        ),
        FieldRow(
          label: "Trailer",
          child: TextFormField(
            initialValue: _draft.trailerUrl,
            style: formInputText,
            decoration: formInput("Add url"),
            maxLength: 500,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final uri = Uri.tryParse(v.trim());
              return uri == null ||
                      !uri.isAbsolute ||
                      !uri.scheme.startsWith("http")
                  ? "Enter a full link, starting with http"
                  : null;
            },
            onSaved: (v) => _draft.trailerUrl = v?.trim() ?? "",
          ),
        ),
        FieldRow(
          label: "Poster",
          child: ImagePickerField(
            image: _draft.poster,
            existingUrl: imageUrl(_draft.existingPoster),
            onRemoveExisting: () =>
                setState(() => _draft.existingPoster = null),
            onChanged: (img) => setState(() => _draft.poster = img),
          ),
        ),
        FieldRow(
          label: "Backdrop",
          child: ImagePickerField(
            image: _draft.backdrop,
            existingUrl: imageUrl(_draft.existingBackdrop),
            onRemoveExisting: () =>
                setState(() => _draft.existingBackdrop = null),
            onChanged: (img) => setState(() => _draft.backdrop = img),
          ),
        ),
        FieldRow(
          label: "Language",
          child: _withAddNew(
            FormDropdown<Language>(
              value: _draft.language,
              items: provider.languages,
              label: (l) => l.language_name ?? "",
              requiredMessage: "Language is required",
              onChanged: (v) => setState(() => _draft.language = v),
            ),
            ReferenceKind.languages,
            (saved) {
              final language = Language.fromJson(saved);
              provider.languages.add(language);
              _draft.language = language;
            },
          ),
        ),
        FieldRow(
          label: "Streaming on",
          child: _withAddNew(
            FormDropdown<StreamingService>(
              value: _draft.streamingService,
              items: provider.streamingServices,
              label: (s) => s.service_name ?? "",
              requiredMessage: "Streaming service is required",
              onChanged: (v) => setState(() => _draft.streamingService = v),
            ),
            ReferenceKind.streamingServices,
            (saved) {
              final service = StreamingService.fromJson(saved);
              provider.streamingServices.add(service);
              _draft.streamingService = service;
            },
          ),
        ),
      ],
    );
  }

  Widget _castColumn(AddMediaProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldRow(
          label: "Description",
          child: TextFormField(
            initialValue: _draft.description,
            style: formInputText,
            minLines: 3,
            maxLines: 6,
            decoration: formInput("Add description"),
            maxLength: 4000,
            validator: (v) => v == null || v.trim().isEmpty
                ? "Description is required"
                : null,
            onSaved: (v) => _draft.description = v!.trim(),
          ),
        ),
        const SizedBox(height: 8),
        const FormLabel("Cast and Crew", width: 160),
        const SizedBox(height: 10),
        if (provider.crewRoles.isEmpty)
          const NoCrewRolesNote()
        else
          Row(
            children: [
              SizedBox(
                width: 260,
                child: SearchPicker<Person>(
                  selected: null,
                  hint: "Search people",
                  pill: true,
                  search: (q) => provider
                      .searchPeople(q)
                      .where((p) => !_cast.any((m) => m.person == p))
                      .toList(),
                  displayName: _fullName,
                  leading: _personAvatar,
                  onChanged: (p) {
                    final actor =
                        provider.crewRoleNamed("Actor") ??
                        provider.crewRoles.first;
                    if (p != null) {
                      setState(() => _cast.add(CastMember(p, actor)));
                    }
                  },
                ),
              ),
              const SizedBox(width: 6),
              AddNewButton(
                tooltip: "Add a new person to the cast",
                onPressed: () => _newPerson((p) {
                  final actor =
                      provider.crewRoleNamed("Actor") ??
                      provider.crewRoles.first;
                  _cast.add(CastMember(p, actor));
                }),
              ),
            ],
          ),
        const SizedBox(height: 10),
        for (final member in _cast)
          RoleRow(
            key: ObjectKey(member),
            leading: _personAvatar(member.person),
            title: _fullName(member.person),
            role: member.role,
            roles: provider.crewRoles,
            characterName: member.characterName,
            onRoleChanged: (r) => setState(() => member.role = r),
            onCharacterChanged: (v) => member.characterName = v,
            onRemove: () => setState(() => _cast.remove(member)),
          ),
      ],
    );
  }

  Widget _typeColumn() {
    String? positiveInt(String? v) {
      if (v == null || v.trim().isEmpty) return null;
      final n = int.tryParse(v.trim());
      return n == null || n <= 0 ? "Enter a whole number above 0" : null;
    }

    int? parse(String? v) =>
        v == null || v.trim().isEmpty ? null : int.parse(v.trim());

    Widget numberRow(
      String label,
      String key,
      String hint,
      int? value,
      void Function(int?) save,
    ) => FieldRow(
      label: label,
      child: TextFormField(
        key: ValueKey(key),
        initialValue: value?.toString(),
        style: formInputText,
        decoration: formInput(hint),
        validator: positiveInt,
        onSaved: (v) => save(parse(v)),
      ),
    );

    return Column(
      children: [
        FieldRow(
          label: "Type",
          // A saved movie can't become a TV show, or the other way round
          child: _draft.typeRowId != null
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _draft.type == MediaType.movie ? "Movie" : "TV show",
                    style: formInputText,
                  ),
                )
              : FormDropdown<MediaType>(
                  value: _draft.type,
                  items: MediaType.values,
                  label: (t) => t == MediaType.movie ? "Movie" : "TV show",
                  requiredMessage: "Type is required",
                  onChanged: (v) => setState(() => _draft.type = v),
                ),
        ),
        if (_draft.type == MediaType.movie)
          numberRow(
            "Runtime",
            "runtime",
            "Minutes",
            _draft.runtime,
            (v) => _draft.runtime = v,
          ),
        if (_draft.type == MediaType.tvShow) ...[
          numberRow(
            "Seasons",
            "seasons",
            "Number of seasons",
            _draft.seasonCount,
            (v) => _draft.seasonCount = v,
          ),
          numberRow(
            "Episodes",
            "episodes",
            "Number of episodes",
            _draft.episodeCount,
            (v) => _draft.episodeCount = v,
          ),
          numberRow(
            "Ep. runtime",
            "episodeRuntime",
            "Minutes",
            _draft.episodeRuntime,
            (v) => _draft.episodeRuntime = v,
          ),
        ],
        FieldRow(
          label: "Tags",
          child: _TagInput(
            selected: _draft.tags,
            suggest: (q) =>
                context.read<AddMediaProvider>().suggestTags(q, _draft.tags),
            onChanged: () => setState(() {}),
          ),
        ),
      ],
    );
  }
}

class _TagInput extends StatefulWidget {
  final List<String> selected;
  final List<String> Function(String query) suggest;
  final VoidCallback onChanged;

  const _TagInput({
    required this.selected,
    required this.suggest,
    required this.onChanged,
  });

  @override
  State<_TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<_TagInput> {
  String? _error;
  TextEditingController? _controller;

  void _add(String text) {
    final tag = normalizeTag(text);
    String? error;
    if (tag.isEmpty) {
      error = null;
    } else if (tag.length > maxTagLength) {
      error = "Tags can be at most $maxTagLength characters";
    } else if (widget.selected.contains(tag)) {
      error = null; // Already there
    } else if (widget.selected.length >= maxTagsPerMedia) {
      error = "A title can have at most $maxTagsPerMedia tags";
    } else {
      widget.selected.add(tag);
      widget.onChanged();
    }

    setState(() => _error = error);
    // Keep what was typed if it couldn't be added, so it can be fixed
    if (error == null) _controller?.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.selected.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tag in widget.selected)
                Container(
                  key: ValueKey("tag-$tag"),
                  padding: const EdgeInsets.only(left: 10, right: 4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.fieldBorder,
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(tag, style: formInputText),
                      InkWell(
                        onTap: () {
                          widget.selected.remove(tag);
                          widget.onChanged();
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(
                            Icons.close,
                            color: Colors.white70,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        RawAutocomplete<String>(
          optionsBuilder: (value) => widget.suggest(value.text),
          onSelected: _add,
          fieldViewBuilder: (context, controller, focusNode, onSubmit) {
            _controller = controller;
            return TextField(
              controller: controller,
              focusNode: focusNode,
              style: formInputText,
              decoration: formInput("Add tags").copyWith(errorText: _error),
              onChanged: (text) {
                if (_error != null) setState(() => _error = null);
                // A comma ends a tag, so several can be typed in one go
                if (text.contains(',')) {
                  final parts = text.split(',');
                  for (final part in parts.take(parts.length - 1)) {
                    _add(part);
                  }
                  if (_error == null) {
                    controller.text = parts.last;
                    controller.selection = TextSelection.collapsed(
                      offset: controller.text.length,
                    );
                  }
                }
              },
              onSubmitted: (text) {
                _add(text);
                focusNode.requestFocus();
              },
            );
          },
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: Alignment.topLeft,
            child: Material(
              color: AppColors.topBar,
              elevation: 4,
              borderRadius: BorderRadius.circular(4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 240,
                  maxWidth: 260,
                ),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final option in options)
                      InkWell(
                        onTap: () => onSelected(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          child: Text(
                            option,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GenrePicker extends StatelessWidget {
  final List<Genre> all;
  final List<Genre> selected;
  final VoidCallback onChanged;
  // Adds a genre that isn't in the list yet
  final VoidCallback onAddNew;

  const _GenrePicker({
    required this.all,
    required this.selected,
    required this.onChanged,
    required this.onAddNew,
  });

  static final _newGenre = Genre(genre_id: -1);

  @override
  Widget build(BuildContext context) {
    final remaining = all.where((g) => !selected.contains(g)).toList();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final genre in selected)
          Container(
            padding: const EdgeInsets.only(left: 10, right: 4),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.fieldBorder, width: 1.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(genre.genre_name ?? "", style: formInputText),
                InkWell(
                  onTap: () {
                    selected.remove(genre);
                    onChanged();
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(5),
                    child: Icon(Icons.close, color: Colors.white70, size: 14),
                  ),
                ),
              ],
            ),
          ),
        PopupMenuButton<Genre>(
          tooltip: "Add genre",
          color: AppColors.topBar,
          onSelected: (g) {
            if (identical(g, _newGenre)) {
              onAddNew();
              return;
            }
            selected.add(g);
            onChanged();
          },
          itemBuilder: (_) => [
            ...remaining.map(
              (g) => PopupMenuItem(
                value: g,
                child: Text(
                  g.genre_name ?? "",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            if (remaining.isNotEmpty) const PopupMenuDivider(),
            PopupMenuItem(
              value: _newGenre,
              child: const Row(
                children: [
                  Icon(Icons.add, color: AppColors.accent, size: 18),
                  SizedBox(width: 8),
                  Text(
                    "New genre...",
                    style: TextStyle(color: AppColors.accent),
                  ),
                ],
              ),
            ),
          ],
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.fieldBorder, width: 1.5),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 16),
          ),
        ),
      ],
    );
  }
}
