import 'package:flutter/foundation.dart';

import '../data/province_repository.dart';
import '../models/province.dart';

class ProvinceProvider extends ChangeNotifier {
  final ProvinceRepository _repository;

  ProvinceProvider(this._repository);

  bool _loading = false;
  String _query = '';
  List<Province> _all = const [];

  bool get loading => _loading;
  String get query => _query;

  List<Province> get provinces {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all.where((p) => p.name.toLowerCase().contains(q)).toList(growable: false);
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    _all = await _repository.getAll();

    _loading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }
}
