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
}