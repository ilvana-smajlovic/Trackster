import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/person.dart';
import 'package:trackster_desktop/providers/add_person_provider.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/screens/add_person_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final provider = context.read<AddPersonProvider>();
      provider.reload();
      // For the genders a new person needs (see cantAddReason)
      provider.loadOptions();
    });
  }

  // A saved person comes back from the form; true means they were deleted
  void _afterForm(Object? result) {
    if (result == null || !mounted) return;
    final provider = context.read<AddPersonProvider>();
    if (result is Person) {
      provider.showFirst(result);
    } else {
      provider.reload();
    }
  }

  Future<void> _open(Person person) async {
    if (person.isDeleted) {
      await _restore(person);
      return;
    }
    _afterForm(
      await Navigator.push<Object>(
        context,
        MaterialPageRoute(builder: (_) => AddPersonScreen(person: person)),
      ),
    );
  }

  Future<void> _add() async {
    _afterForm(
      await Navigator.push<Object>(
        context,
        MaterialPageRoute(builder: (_) => const AddPersonScreen()),
      ),
    );
  }

  Future<void> _restore(Person person) async {
    final name = AddPersonProvider.fullName(person);
    final choice = await deletedRecordDialog(
      context,
      title: "$name is deleted",
      message:
          "Restoring them puts them back in the cast and crew of every "
          "title they worked on.\n\nDeleting them for good also removes "
          "those roles.",
    );
    if (choice == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<AddPersonProvider>();
    if (choice == DeletedChoice.purge) {
      final ok = await confirmDialog(
        context,
        title: "Delete $name for good?",
        message:
            "Their cast and crew roles are deleted too. This can't be "
            "undone.",
        action: "Delete for good",
      );
      if (!ok || !mounted) return;
      try {
        await provider.purgePerson(person);
        messenger.showSnackBar(
          SnackBar(content: Text("$name was deleted for good")),
        );
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text("Couldn't delete them: $e")),
        );
      }
      return;
    }

    try {
      await provider.restorePerson(person);
      messenger.showSnackBar(SnackBar(content: Text("$name was restored")));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text("Couldn't restore them: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddPersonProvider>();
    final people = provider.shown;
    final cantAdd = provider.cantAddReason;
    final deletedCount = provider.deletedCount;

    return AdminShell(
      section: AdminSection.people,
      searchHint: "Search people",
      onSearch: provider.search,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FormTitle(
                  provider.isLoading && provider.items.isEmpty
                      ? "People"
                      : "People (${provider.total - deletedCount})",
                ),
                if (deletedCount > 0) ...[
                  const SizedBox(width: 12),
                  Text(
                    "$deletedCount deleted",
                    style: const TextStyle(color: Colors.white60),
                  ),
                ],
                const Spacer(),
                Tooltip(
                  message: cantAdd ?? "Add a new person",
                  child: ElevatedButton.icon(
                    key: const Key('add-person-button'),
                    onPressed: cantAdd == null ? _add : null,
                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                    label: const Text("Add person"),
                  ),
                ),
              ],
            ),
            if (cantAdd != null) ...[
              const SizedBox(height: 8),
              Text(
                cantAdd,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            Expanded(child: _body(provider, people)),
          ],
        ),
      ),
    );
  }

  Widget _body(AddPersonProvider provider, List<Person> people) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (provider.loadError != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: ErrorBanner(
          message: provider.loadError!,
          onRetry: provider.reload,
        ),
      );
    }
    if (people.isEmpty) {
      return const Text(
        "No people found",
        style: TextStyle(color: Colors.white70),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        children: [
          const _HeaderRow(),
          Expanded(
            child: LoadMoreOnScroll(
              onLoadMore: provider.loadMore,
              child: ListView.separated(
                itemCount: people.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.cardDivider),
                itemBuilder: (_, i) => _PersonRow(
                  person: people[i],
                  highlight: people[i].person_id == provider.pinned?.person_id,
                  onTap: () => _open(people[i]),
                ),
              ),
            ),
          ),
          LoadingMoreBar(visible: provider.isLoading),
        ],
      ),
    );
  }
}

const _cellText = TextStyle(color: AppColors.label, fontSize: 13);

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppColors.label,
      fontSize: 13,
      fontWeight: FontWeight.bold,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.label, width: 1.2)),
      ),
      child: const Row(
        children: [
          SizedBox(width: 48),
          Expanded(flex: 4, child: Text("Name", style: style)),
          Expanded(flex: 2, child: Text("Gender", style: style)),
          Expanded(flex: 2, child: Text("Born", style: style)),
          SizedBox(width: 24),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final Person person;
  final VoidCallback onTap;
  final bool highlight;

  const _PersonRow({
    required this.person,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final deleted = person.isDeleted;
    final text = deleted
        ? _cellText.copyWith(color: Colors.black38)
        : _cellText;
    final name = AddPersonProvider.fullName(person);

    return Material(
      // Darker, so deleted people stand apart
      color: deleted
          ? Colors.black.withValues(alpha: 0.12)
          : highlight
          ? AppColors.accent.withValues(alpha: 0.45)
          : Colors.transparent,
      child: InkWell(
        key: ValueKey("person-${person.person_id}"),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Opacity(
                opacity: deleted ? 0.4 : 1,
                child: ImageAvatar(
                  url: imageUrl(person.picture),
                  fallback: name,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: text.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (deleted) ...[
                      const SizedBox(width: 8),
                      const Text(
                        "(deleted)",
                        style: TextStyle(
                          color: Colors.black45,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(person.gender?.gender_name ?? "", style: text),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  person.birthday == null ? "" : formatDate(person.birthday!),
                  style: text,
                ),
              ),
              Tooltip(
                message: deleted ? "Restore" : "Edit",
                child: Icon(
                  deleted ? Icons.restore : Icons.chevron_right,
                  color: deleted ? Colors.black45 : AppColors.label,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
