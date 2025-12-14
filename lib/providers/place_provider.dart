import 'package:flutter/foundation.dart';

import '../data/place_repository.dart';
import '../models/place.dart';
import '../models/place_category.dart';

class PlaceProvider extends ChangeNotifier {
  final PlaceRepository _repository;

  PlaceProvider(this._repository);

  bool _loading = false;
  int? _provinceId;
  String _query = '';
  PlaceFilter _filter = const PlaceFilter();
  List<Place> _places = const [];

  bool get loading => _loading;
  int? get provinceId => _provinceId;
  String get query => _query;
  PlaceFilter get filter => _filter;
  List<Place> get places => _places;

  Future<void> loadForProvince(int provinceId) async {
    _provinceId = provinceId;
    _loading = true;
    notifyListeners();

    _places = await _repository.getByProvince(
      provinceId,
      query: _query,
      filter: _filter,
    );

    _loading = false;
    notifyListeners();
  }

  Future<void> setQuery(String value) async {
    _query = value;
    final pid = _provinceId;
    if (pid == null) {
      notifyListeners();
      return;
    }
    await loadForProvince(pid);
  }

  Future<void> setCategory(PlaceCategory? category) async {
    _filter = _filter.copyWith(category: category);
    final pid = _provinceId;
    if (pid == null) {
      notifyListeners();
      return;
    }
    await loadForProvince(pid);
  }

  Future<void> setMinPopularity(int? value) async {
    _filter = _filter.copyWith(minPopularity: value);
    final pid = _provinceId;
    if (pid == null) {
      notifyListeners();
      return;
    }
    await loadForProvince(pid);
  }

  Future<void> setFlags({bool? family, bool? backpacker, bool? checkin}) async {
    _filter = _filter.copyWith(
      family: family ?? _filter.family,
      backpacker: backpacker ?? _filter.backpacker,
      checkin: checkin ?? _filter.checkin,
    );
    final pid = _provinceId;
    if (pid == null) {
      notifyListeners();
      return;
    }
    await loadForProvince(pid);
  }

  Future<void> resetFilters() async {
    _query = '';
    _filter = const PlaceFilter();
    final pid = _provinceId;
    if (pid == null) {
      notifyListeners();
      return;
    }
    await loadForProvince(pid);
  }
}
