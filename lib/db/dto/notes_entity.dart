import 'package:flutter_diary_app/state/random_values.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class NotesEntity {
  String id;
  String note;
  String date;

  static const dbFileName = 'notes_database.db';
  static const table = 'notes';
  static const createDB = "CREATE TABLE notes("
      "id TEXT PRIMARY KEY,"
      "note TEXT,"
      "date TEXT"
      ")";

  NotesEntity()
  : id = const Uuid().v4(),
  note = "",
  date = DateTime.now().toString();

  NotesEntity.of({required this.id, required this.note, required this.date});

  NotesEntity.copy({required NotesEntity notesEntity})
  : id = notesEntity.id,
  note = notesEntity.note,
  date = notesEntity.date;

  NotesEntity.withDate({required this.date})
  : id = const Uuid().v4(),
  note = '';

  @override
  String toString() {
    return 'NotesEntity{id: $id, note: $note, date: $date}';
  }

  String? validateNote() {
    if(note.isEmpty) {
      return 'Please enter a note';
    }
    return null;
  }

  bool validate() {
    if(validateNote() != null) {
      return false;
    }
    return true;
  }

  static NotesEntity random() {
    const uuid = Uuid();
    NotesEntity notesEntity = NotesEntity();

    notesEntity.id = uuid.v4();
    notesEntity.date = RandomValues.randomDate();
    notesEntity.note = RandomValues.randomNote();

    return notesEntity;
  }


  Map<String, Object?> toMap() {
    return {
      'id': id,
      'note': note,
      'date': date
    };
  }

}