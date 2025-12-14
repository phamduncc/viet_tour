import 'package:sqflite/sqflite.dart';

import '../models/visit.dart';
import 'app_database.dart';

class JournalRepository {
  final AppDatabase _database;

  JournalRepository(this._database);

  Future<Visit?> getVisit(int placeId) async {
    final rows = await _database.db.query(
      'visits',
      where: 'placeId = ?',
      whereArgs: [placeId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Visit.fromMap(rows.first);
  }

  Future<void> upsertVisit({
    required int placeId,
    required DateTime visitedAt,
    required String note,
  }) async {
    await _database.db.insert(
      'visits',
      {
        'placeId': placeId,
        'visitedAt': visitedAt.millisecondsSinceEpoch,
        'note': note,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteVisit(int placeId) async {
    await _database.db.delete('visits', where: 'placeId = ?', whereArgs: [placeId]);
  }

  Future<List<VisitView>> listVisits() async {
    final rows = await _database.db.rawQuery('''
SELECT
  v.placeId,
  v.visitedAt,
  v.note,
  p.name AS placeName,
  prov.name AS provinceName,
  p.thumbnailAsset
FROM visits v
JOIN places p ON p.id = v.placeId
JOIN provinces prov ON prov.id = p.provinceId
ORDER BY v.visitedAt DESC
''');

    return rows.map(VisitView.fromJoinedMap).toList(growable: false);
  }
}
