import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/discipline.dart';

/// 记录用户每个训练体系分别练到第几式。
class ProgressRepository {
  ProgressRepository(this._database);

  final AppDatabase _database;

  /// 未记录的体系默认从第 1 式开始。
  Future<Map<Discipline, int>> levels() async {
    final db = await _database.open();
    final rows = await db.query('progress');
    final result = {for (final e in Discipline.values) e: 1};
    for (final row in rows) {
      final exercise = Discipline.byNameOrNull(row['exercise'] as String);
      if (exercise == null) continue;
      result[exercise] = (row['level'] as int).clamp(1, exercise.moveCount);
    }
    return result;
  }

  Future<void> setLevel(Discipline exercise, int level) async {
    final db = await _database.open();
    await db.insert(
        'progress',
        {
          'exercise': exercise.name,
          'level': level.clamp(1, exercise.moveCount),
          'updated_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
