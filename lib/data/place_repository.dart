import '../models/place.dart';
import '../models/place_category.dart';
import 'app_database.dart';

class PlaceFilter {
  final PlaceCategory? category;
  final int? minPopularity;
  final bool? family;
  final bool? backpacker;
  final bool? checkin;

  const PlaceFilter({
    this.category,
    this.minPopularity,
    this.family,
    this.backpacker,
    this.checkin,
  });

  static const Object _unset = Object();

  PlaceFilter copyWith({
    Object? category = _unset,
    Object? minPopularity = _unset,
    Object? family = _unset,
    Object? backpacker = _unset,
    Object? checkin = _unset,
  }) {
    return PlaceFilter(
      category: identical(category, _unset) ? this.category : category as PlaceCategory?,
      minPopularity: identical(minPopularity, _unset) ? this.minPopularity : minPopularity as int?,
      family: identical(family, _unset) ? this.family : family as bool?,
      backpacker: identical(backpacker, _unset) ? this.backpacker : backpacker as bool?,
      checkin: identical(checkin, _unset) ? this.checkin : checkin as bool?,
    );
  }
}

class PlaceRepository {
  final AppDatabase _database;

  PlaceRepository(this._database);

  Future<List<int>> getAllIds() async {
    final rows = await _database.db.query('places', columns: ['id']);
    return rows.map((e) => e['id'] as int).toList(growable: false);
  }

  Future<List<Place>> getByProvince(
    int provinceId, {
    String? query,
    PlaceFilter filter = const PlaceFilter(),
  }) async {
    final whereParts = <String>['p.provinceId = ?'];
    final args = <Object?>[provinceId];

    final q = query?.trim();
    if (q != null && q.isNotEmpty) {
      whereParts.add('(p.name LIKE ? OR p.description LIKE ? OR p.story LIKE ?)');
      args.addAll(['%$q%', '%$q%', '%$q%']);
    }

    if (filter.category != null) {
      whereParts.add('p.category = ?');
      args.add(filter.category!.name);
    }

    if (filter.minPopularity != null) {
      whereParts.add('p.popularity >= ?');
      args.add(filter.minPopularity);
    }

    if (filter.family == true) {
      whereParts.add('p.suitableFamily = 1');
    }

    if (filter.backpacker == true) {
      whereParts.add('p.suitableBackpacker = 1');
    }

    if (filter.checkin == true) {
      whereParts.add('p.suitableCheckin = 1');
    }

    final where = whereParts.join(' AND ');

    final rows = await _database.db.rawQuery('''
SELECT
  p.*, prov.name AS provinceName
FROM places p
JOIN provinces prov ON prov.id = p.provinceId
WHERE $where
ORDER BY p.popularity DESC, p.name COLLATE NOCASE ASC
''', args);

    if (rows.isEmpty) return const [];

    final placeIds = rows.map((e) => e['id'] as int).toList(growable: false);
    final imagesByPlace = await _getImagesForPlaces(placeIds);

    return rows
        .map((r) => Place.fromJoinedMap(
              r,
              imagesByPlace[r['id'] as int] ?? const [],
            ))
        .toList(growable: false);
  }

  Future<List<Place>> searchAll({
    String? query,
    int? provinceId,
    int limit = 200,
  }) async {
    final whereParts = <String>[];
    final args = <Object?>[];

    if (provinceId != null) {
      whereParts.add('p.provinceId = ?');
      args.add(provinceId);
    }

    final q = query?.trim();
    if (q != null && q.isNotEmpty) {
      whereParts.add('(p.name LIKE ? OR p.description LIKE ? OR p.story LIKE ?)');
      args.addAll(['%$q%', '%$q%', '%$q%']);
    }

    final where = whereParts.isEmpty ? '1=1' : whereParts.join(' AND ');

    final rows = await _database.db.rawQuery('''
SELECT
  p.*, prov.name AS provinceName
FROM places p
JOIN provinces prov ON prov.id = p.provinceId
WHERE $where
ORDER BY p.popularity DESC, p.name COLLATE NOCASE ASC
LIMIT ?
''', [...args, limit]);

    if (rows.isEmpty) return const [];

    final placeIds = rows.map((e) => e['id'] as int).toList(growable: false);
    final imagesByPlace = await _getImagesForPlaces(placeIds);
    return rows
        .map((r) => Place.fromJoinedMap(
              r,
              imagesByPlace[r['id'] as int] ?? const [],
            ))
        .toList(growable: false);
  }

  Future<Place?> getById(int placeId) async {
    final rows = await _database.db.rawQuery('''
SELECT
  p.*, prov.name AS provinceName
FROM places p
JOIN provinces prov ON prov.id = p.provinceId
WHERE p.id = ?
LIMIT 1
''', [placeId]);

    if (rows.isEmpty) return null;

    final imagesByPlace = await _getImagesForPlaces([placeId]);
    return Place.fromJoinedMap(rows.first, imagesByPlace[placeId] ?? const []);
  }

  Future<List<Place>> getByIds(List<int> placeIds) async {
    if (placeIds.isEmpty) return const [];

    final placeholders = List.filled(placeIds.length, '?').join(',');
    final rows = await _database.db.rawQuery('''
SELECT
  p.*, prov.name AS provinceName
FROM places p
JOIN provinces prov ON prov.id = p.provinceId
WHERE p.id IN ($placeholders)
ORDER BY p.popularity DESC, p.name COLLATE NOCASE ASC
''', placeIds);

    if (rows.isEmpty) return const [];

    final imagesByPlace = await _getImagesForPlaces(placeIds);
    return rows
        .map((r) => Place.fromJoinedMap(
              r,
              imagesByPlace[r['id'] as int] ?? const [],
            ))
        .toList(growable: false);
  }

  Future<Map<int, List<String>>> _getImagesForPlaces(List<int> placeIds) async {
    if (placeIds.isEmpty) return const {};

    final placeholders = List.filled(placeIds.length, '?').join(',');
    final rows = await _database.db.rawQuery('''
SELECT placeId, asset
FROM place_images
WHERE placeId IN ($placeholders)
ORDER BY placeId ASC, position ASC
''', placeIds);

    final out = <int, List<String>>{};
    for (final r in rows) {
      final id = r['placeId'] as int;
      final asset = r['asset'] as String;
      out.putIfAbsent(id, () => <String>[]).add(asset);
    }
    return out;
  }
}
