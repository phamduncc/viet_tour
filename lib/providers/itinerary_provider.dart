import 'package:flutter/foundation.dart';

import '../data/itinerary_repository.dart';
import '../models/itinerary.dart';

class ItineraryProvider extends ChangeNotifier {
  final ItineraryRepository _repo;

  ItineraryProvider(this._repo);

  bool _loading = false;
  bool _loadedOnce = false;
  List<Itinerary> _items = const [];

  bool get loading => _loading;
  List<Itinerary> get items => _items;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    notifyListeners();

    try {
      _items = await _repo.getAll();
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

  Future<int> create({required String title, required int days, int? provinceId}) async {
    final id = await _repo.create(title: title, days: days, provinceId: provinceId);
    await load();
    return id;
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    await load();
  }
}
