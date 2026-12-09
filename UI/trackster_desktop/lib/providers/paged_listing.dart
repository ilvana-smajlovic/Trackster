import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:trackster_desktop/providers/admin_api.dart';

mixin PagedListing<T> on ChangeNotifier {
  List<T> items = [];
  int total = 0;
  String query = "";
  bool isLoading = false;
  String? loadError;
  // Shown first, e.g. the record just added or edited
  T? pinned;

  int _generation = 0;
  Timer? _searchDelay;

  // One page of the list for [query]
  Future<PageOf<T>> fetchPage(int page, String query);

  bool isSame(T a, T b);

  bool get hasMore => items.length < total;

  // The list as shown: the pinned record first
  List<T> get shown {
    final keep = pinned;
    if (keep == null) return items;
    return [keep, ...items.where((i) => !isSame(i, keep))];
  }

  // The first page again, e.g. after a search or a change
  Future<void> reload() => _load(more: false);

  Future<void> loadMore() async {
    if (isLoading || !hasMore || loadError != null) return;
    await _load(more: true);
  }

  Future<void> _load({required bool more}) async {
    final generation = more ? _generation : ++_generation;
    // From the count, not pages loaded: items removed here (e.g. an approved review) shift the API's pages
    final page = more ? items.length ~/ defaultPageSize : 0;
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      final result = await fetchPage(page, query);
      if (generation == _generation) {
        final fresh = more
            ? result.items.where((n) => !items.any((i) => isSame(i, n)))
            : result.items;
        items = [if (more) ...items, ...fresh];
        total = result.total;
      }
    } catch (e) {
      if (generation == _generation) loadError = "Couldn't load the list: $e";
    } finally {
      if (generation == _generation) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  // Waits for typing to pause before asking the API
  void search(String text) {
    query = text.trim();
    pinned = null;
    _searchDelay?.cancel();
    _searchDelay = Timer(const Duration(milliseconds: 300), reload);
  }

  // After a form saved [item]: the list from the start with it on top
  Future<void> showFirst(T item) {
    pinned = item;
    return reload();
  }

  @override
  void dispose() {
    _searchDelay?.cancel();
    super.dispose();
  }
}
