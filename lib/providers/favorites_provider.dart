import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

class FavoritesProvider extends ChangeNotifier {
  static const _boxName = 'favorites';
  static const _key = 'placeIds';

  Box<dynamic>? _box;
  final Set<int> _ids = <int>{};

  List<int> get ids => _ids.toList(growable: false);

  bool isFavorite(int placeId) => _ids.contains(placeId);

  Future<void> load() async {
    _box ??= await Hive.openBox<dynamic>(_boxName);
    final raw = _box!.get(_key);

    _ids.clear();
    if (raw is List) {
      for (final v in raw) {
        if (v is int) _ids.add(v);
      }
    }

    notifyListeners();
  }

  Future<void> toggle(int placeId) async {
    _box ??= await Hive.openBox<dynamic>(_boxName);

    if (_ids.contains(placeId)) {
      _ids.remove(placeId);
    } else {
      _ids.add(placeId);
    }

    await _box!.put(_key, _ids.toList(growable: false));
    notifyListeners();
  }
}
