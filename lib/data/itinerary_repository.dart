import '../models/itinerary.dart';
import 'app_database.dart';

class ItineraryRepository {
  final AppDatabase _database;

  static const Object _unset = Object();

  ItineraryRepository(this._database);

  Future<List<Itinerary>> getAll() async {
    final rows = await _database.db.query(
      'itineraries',
      orderBy: 'updatedAt DESC',
    );
    return rows.map(Itinerary.fromMap).toList(growable: false);
  }

  Future<Itinerary?> getById(int id) async {
    final rows = await _database.db.query(
      'itineraries',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Itinerary.fromMap(rows.first);
  }

  Future<int> create({
    required String title,
    required int days,
    int? provinceId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _database.db.insert('itineraries', {
      'title': title.trim().isEmpty ? 'Lịch trình của tôi' : title.trim(),
      'provinceId': provinceId,
      'days': days.clamp(1, 3),
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> updateMeta({
    required int id,
    String? title,
    int? days,
    Object? provinceId = _unset,
  }) async {
    final map = <String, Object?>{
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
    if (title != null) map['title'] = title;
    if (days != null) map['days'] = days.clamp(1, 3);
    if (!identical(provinceId, _unset)) map['provinceId'] = provinceId as int?;

    await _database.db.update(
      'itineraries',
      map,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    await _database.db.delete('itineraries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ItineraryItemView>> getItems(int itineraryId, {int? day}) async {
    final whereParts = <String>['ii.itineraryId = ?'];
    final args = <Object?>[itineraryId];
    if (day != null) {
      whereParts.add('ii.day = ?');
      args.add(day);
    }

    final rows = await _database.db.rawQuery('''
SELECT
  ii.id,
  ii.itineraryId,
  ii.day,
  ii.position,
  ii.placeId,
  ii.note,
  p.name AS placeName,
  prov.name AS provinceName,
  p.thumbnailAsset,
  p.category
FROM itinerary_items ii
JOIN places p ON p.id = ii.placeId
JOIN provinces prov ON prov.id = p.provinceId
WHERE ${whereParts.join(' AND ')}
ORDER BY ii.day ASC, ii.position ASC
''', args);

    return rows.map(ItineraryItemView.fromJoinedMap).toList(growable: false);
  }

  Future<void> addPlace({
    required int itineraryId,
    required int day,
    required int placeId,
    String note = '',
  }) async {
    final maxPosRows = await _database.db.rawQuery(
      'SELECT MAX(position) as maxPos FROM itinerary_items WHERE itineraryId = ? AND day = ?',
      [itineraryId, day],
    );

    final maxPos = (maxPosRows.first['maxPos'] as int?) ?? -1;
    final newPos = maxPos + 1;

    await _database.db.insert('itinerary_items', {
      'itineraryId': itineraryId,
      'day': day,
      'position': newPos,
      'placeId': placeId,
      'note': note,
    });

    await _touch(itineraryId);
  }

  Future<void> removeItem(int itemId, int itineraryId, int day) async {
    await _database.db.delete('itinerary_items', where: 'id = ?', whereArgs: [itemId]);
    await _reindexDay(itineraryId, day);
    await _touch(itineraryId);
  }

  Future<void> updateItemNote({
    required int itemId,
    required int itineraryId,
    required String note,
  }) async {
    await _database.db.update(
      'itinerary_items',
      {'note': note},
      where: 'id = ?',
      whereArgs: [itemId],
    );
    await _touch(itineraryId);
  }

  Future<void> reorderDay({
    required int itineraryId,
    required int day,
    required List<int> orderedItemIds,
  }) async {
    final batch = _database.db.batch();
    for (var i = 0; i < orderedItemIds.length; i++) {
      batch.update(
        'itinerary_items',
        {'position': i},
        where: 'id = ?',
        whereArgs: [orderedItemIds[i]],
      );
    }

    await batch.commit(noResult: true);
    await _touch(itineraryId);
  }

  Future<void> _reindexDay(int itineraryId, int day) async {
    final rows = await _database.db.query(
      'itinerary_items',
      columns: ['id'],
      where: 'itineraryId = ? AND day = ?',
      whereArgs: [itineraryId, day],
      orderBy: 'position ASC',
    );

    final ids = rows.map((e) => e['id'] as int).toList(growable: false);
    final batch = _database.db.batch();
    for (var i = 0; i < ids.length; i++) {
      batch.update('itinerary_items', {'position': i}, where: 'id = ?', whereArgs: [ids[i]]);
    }
    await batch.commit(noResult: true);
  }

  Future<void> _touch(int itineraryId) async {
    await _database.db.update(
      'itineraries',
      {'updatedAt': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [itineraryId],
    );
  }
}
