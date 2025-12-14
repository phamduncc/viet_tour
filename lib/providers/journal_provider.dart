import 'package:flutter/foundation.dart';

import '../data/journal_repository.dart';
import '../models/visit.dart';

class JournalProvider extends ChangeNotifier {
  final JournalRepository _repo;

  JournalProvider(this._repo);

  bool _loading = false;
  bool _loadedOnce = false;
  List<VisitView> _visits = const [];

  bool get loading => _loading;
  List<VisitView> get visits => _visits;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    notifyListeners();

    try {
      _visits = await _repo.listVisits();
      _loadedOnce = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> ensureLoaded() async {
    if (_loadedOnce) return;
    await load();
  }

  Future<void> upsert({required int placeId, required DateTime visitedAt, required String note}) async {
    await _repo.upsertVisit(placeId: placeId, visitedAt: visitedAt, note: note);
    await load();
  }

  Future<void> delete(int placeId) async {
    await _repo.deleteVisit(placeId);
    await load();
  }
}
