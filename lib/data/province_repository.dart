import 'app_database.dart';
import '../models/province.dart';

class ProvinceRepository {
  final AppDatabase _database;

  ProvinceRepository(this._database);

  Future<List<Province>> getAll() async {
    final rows = await _database.db.query(
      'provinces',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Province.fromMap).toList(growable: false);
  }

  Future<List<Province>> searchByName(String query) async {
    final q = query.trim();
    if (q.isEmpty) return getAll();

    final rows = await _database.db.query(
      'provinces',
      where: 'name LIKE ?',
      whereArgs: ['%$q%'],
      orderBy: 'name COLLATE NOCASE ASC',
    );

    return rows.map(Province.fromMap).toList(growable: false);
  }
}
