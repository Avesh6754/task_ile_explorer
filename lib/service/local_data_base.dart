import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../model/file_node.dart';

class DatabaseService {

  static Database? _db;

  Future<Database> get database async {

    if(_db != null) return _db!;

    _db = await initDB();

    return _db!;
  }

  Future<Database> initDB() async {

    final path = join(await getDatabasesPath(), "file_explorer.db");

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {

        await db.execute('''
        CREATE TABLE files(
          id TEXT PRIMARY KEY,
          name TEXT,
          isFolder INTEGER,
          extension TEXT,
          filePath TEXT,
          parentId TEXT
        )
        ''');
      },
    );
  }
  Future<void> insertNode(FileNode node) async {

    final db = await database;

    await db.insert(
      "files",
      {
        "id": node.id,
        "name": node.name,
        "isFolder": node.isFolder ? 1 : 0,
        "extension": node.extension,
        "filePath": node.filePath,
        "parentId": node.parent?.id
      },
    );
  }
  Future<List<Map<String, Object?>>> getAllRows() async {
    final db = await database;
    return db.query("files");
  }

  Future<int> countRows() async {
    final db = await database;
    final res = await db.rawQuery("SELECT COUNT(*) as c FROM files");
    return (res.first["c"] as int?) ?? 0;
  }

  Future<void> updateNodeName(String id, String newName) async {
    final db = await database;
    await db.update(
      "files",
      {"name": newName},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<void> updateParent(String id, String? newParentId) async {
    final db = await database;
    await db.update(
      "files",
      {"parentId": newParentId},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<void> deleteNodeCascade(String id) async {
    final db = await database;
    final children =
        await db.query("files", where: "parentId = ?", whereArgs: [id]);
    for (final child in children) {
      final childId = child["id"] as String;
      await deleteNodeCascade(childId);
    }
    await db.delete("files", where: "id = ?", whereArgs: [id]);
  }
}
