import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_diary_app/db/dto/notes_entity.dart';
import 'package:flutter_diary_app/db/service/db_service.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

enum Status {
  empty, loading, done;
}

class NotebookState extends ChangeNotifier {
  List<NotesEntity> notes = [];
  Status status = Status.empty;

  NotesEntity? byId(String id) {
    for(NotesEntity notesEntity in notes) {
      if(notesEntity.id == id) return notesEntity;
    }
    return null;
  }

  void edit(NotesEntity notesEntity) async {
    for(int i = 0; i<notes.length; i++) {
      if (notes[i].id == notesEntity.id){
        notes[i] = notesEntity;
        await DbService.instance().update(notesEntity);
        notifyListeners();
        return;
      }
    }
  }

  // Future<void> delete(NotesEntity notesEntity) async {
  //   for(int i = 0; i<notes.length; i++) {
  //     if (notes[i].id == notesEntity.id){
  //       notes.removeAt(i);
  //       await DbService.instance().delete(notesEntity.id);
  //       notifyListeners();
  //       return;
  //     }
  //   }
  // }

  Future<void> delete(NotesEntity notesEntity) async {
    try {
      await DbService.instance().delete(notesEntity.id);

      int index = notes.indexWhere((note) => note.id == notesEntity.id);
      if (index != -1) {
        notes.removeAt(index);
        notifyListeners();
        print('Заметка ${notesEntity.id} удалена');
      } else {
        print('Заметка с ID ${notesEntity.id} не найдена в списке');
      }
    } catch (e) {
      print('Ошибка удаления заметки ${notesEntity.id}: $e');
      load();
    }
  }

  Future<void> deleteAll() async {
    try {
      await DbService.instance().deleteAll();
      notes.clear();
      notifyListeners();
    } catch (e) {
      print('Error delete all notes: $e');
      rethrow;
    }
  }

  Future<NotesEntity> create() async {
    NotesEntity notesEntity = NotesEntity();
    DateTime now = DateTime.now();
    String formatDate = DateFormat('dd MM yyyy').format(now);
    notesEntity.date = formatDate;
    notesEntity.id = Uuid().v4();
    notesEntity.note = "";
    await DbService.instance().insert(notesEntity);
    notes.add(notesEntity);
    _sortNotes();
    notifyListeners();
    return notesEntity;
  }

  void load() async {
      Future.delayed(Duration(seconds: 2), () async {
        status = Status.loading;
        notifyListeners();
        List<NotesEntity> all = await DbService.instance().list();
        notes.clear();

        if(all.isEmpty) {
          for(int i = 0; i < 10; i++) {
            NotesEntity notesEntity = NotesEntity.random();
            await DbService.instance().insert(notesEntity);
            notes.add(notesEntity);
          }
        } else {
          notes.addAll(all);
        }

        _sortNotes();


        status = Status.done;
        notifyListeners();

      }
      );
  }

  void _sortNotes() {
    notes.sort((a, b) {
      try {
        List<String> dateAParts = a.date.split(' ');
        List<String> dateBParts = b.date.split(' ');

        DateTime dateA = DateTime(
          int.parse(dateAParts[2]),
          int.parse(dateAParts[1]),
          int.parse(dateAParts[0]),
        );
        DateTime dateB = DateTime(
          int.parse(dateBParts[2]),
          int.parse(dateBParts[1]),
          int.parse(dateBParts[0]),
        );

        return dateB.compareTo(dateA); // от новых к старым
      } catch (e) {
        return 0;
      }
    });
  }
}