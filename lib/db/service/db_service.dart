import 'package:flutter_diary_app/db/dto/notes_entity.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbService {
  late final Future<Database> database;
  static DbService? service;

  static DbService instance() {
    if (service == null) {
      service = DbService();
      service!.init();
    }
    return service!;
  }

  Future<Database> init() async {
    database = openDatabase(
      join(await getDatabasesPath(), NotesEntity.dbFileName),
      onCreate: (db, version) {
        return db.execute(NotesEntity.createDB);
      },
      version: 1,
    );
    return database;
  }

  Future<void> insert(NotesEntity notesEntity) async {
    final db = await database;
    await db.insert(
      NotesEntity.table,
      notesEntity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<NotesEntity>> list() async {
    final db = await database;
    final List<Map<String, Object?>> notesMap = await db.query(
      NotesEntity.table,
    );

    return [
      for (final {
            'id': id as String,
            'note': note as String,
            'date': date as String,
          }
          in notesMap)
        NotesEntity.of(id: id, note: note, date: date),
    ];
  }

  Future<void> update(NotesEntity notesEntity) async {
    final db = await database;
    await db.update(
      NotesEntity.table,
      notesEntity.toMap(),
      where: 'id = ?',
      whereArgs: [notesEntity.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await database;
    await db.delete(
      NotesEntity.table,
      where: 'id = ?',
      whereArgs: [id],);
  }

  Future<void> deleteAll() async {
    final db = await database;
    await db.delete('notes');
  }
}
