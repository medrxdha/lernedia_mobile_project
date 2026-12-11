import 'package:sqflite/sqflite.dart';
import 'db_helper.dart';

abstract class DBBaseTable {
  String get tableName;

  Future<Database> get database => DBHelper.instance.getDatabase();

  Future<List<Map<String, dynamic>>> getAll({String? orderBy}) async {
    final db = await database;
    return db.query(tableName, orderBy: orderBy);
  }

  Future<int> insert(Map<String, dynamic> row) async {
    final db = await database;
    return db.insert(
      tableName,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateById(int id, Map<String, dynamic> values) async {
    final db = await database;
    return db.update(
      tableName,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteById(int id) async {
    final db = await database;
    return db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}