import 'package:material_ui/material_ui.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/models/genre.dart';
import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/providers/genre_preferences_provider.dart';

class FavouriteGenresScreen extends StatefulWidget {
  final GenrePreferencesProvider? provider;

  const FavouriteGenresScreen({super.key, this.provider});

  @override
  State<FavouriteGenresScreen> createState() => _FavouriteGenresScreenState();
}

class _FavouriteGenresScreenState extends State<FavouriteGenresScreen> {
  late final GenrePreferencesProvider _provider =
      widget.provider ?? GenrePreferencesProvider();

  List<Genre> _all = [];
  final Set<int> _selected = {};
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _provider.allGenres(),
        _provider.mine(),
      ]);
      if (!mounted) return;
      setState(() {
        _all = results[0]
          ..sort((a, b) => (a.genre_name ?? '').compareTo(b.genre_name ?? ''));
        _selected
          ..clear()
          ..addAll(results[1].map((g) => g.genre_id!));
      });
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = errorText(
            context,
            e,
            context.l10n.favouriteGenresLoadFailed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggle(Genre genre) {
    final id = genre.genre_id!;
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else if (_selected.length < GenrePreferencesProvider.maxGenres) {
        _selected.add(id);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.favouriteGenresLimit(
                GenrePreferencesProvider.maxGenres,
              ),
            ),
          ),
        );
      }
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    try {
      await _provider.save(_selected);
      if (!mounted) return;
      Navigator.pop(context, true);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.favouriteGenresSaved)),
      );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              errorText(context, e, l10n.favouriteGenresSaveFailed),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: const Color(0xFF81689D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(l10n.favouriteGenres),
        actions: [
          TextButton(
            key: const Key('favourite-genres-save'),
            onPressed: _isLoading || _isSaving || _error != null ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(l10n.save, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    TextButton(
                      onPressed: _load,
                      child: Text(
                        l10n.tryAgain,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.favouriteGenresHint,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final genre in _all)
                      FilterChip(
                        key: Key('genre-${genre.genre_id}'),
                        label: Text(genre.genre_name ?? ''),
                        selected: _selected.contains(genre.genre_id),
                        onSelected: (_) => _toggle(genre),
                        selectedColor: kChipSelectedColor,
                        backgroundColor: kChipColor,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _selected.contains(genre.genre_id)
                              ? Colors.white
                              : kChipSelectedColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
