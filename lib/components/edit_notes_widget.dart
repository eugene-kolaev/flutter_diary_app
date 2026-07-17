import 'package:flutter/material.dart';
import 'package:flutter_diary_app/db/dto/notes_entity.dart';
import 'package:flutter_diary_app/state/notebook_state.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class EditNotesWidget extends StatefulWidget {
  final String id;

  const EditNotesWidget({super.key, required this.id});

  @override
  State<EditNotesWidget> createState() => _EditNotesWidgetState();
}

class _EditNotesWidgetState extends State<EditNotesWidget> {
  NotesEntity? _notesEntity;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      setState(() {
        NotebookState state = Provider.of<NotebookState>(context, listen: false);
        _notesEntity = state.byId(widget.id);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(220, 220, 220, 1),
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(220, 220, 220, 1),
        title: Text(
          _notesEntity?.date ?? 'loading',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 36),
        ),
      ),
      body: Container(
        color: const Color.fromRGBO(220, 220, 220, 1),
        width: double.infinity,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.only(
            top: 16,
            left: 16,
            right: 16,
            bottom: 82,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: _notesEntity != null
                ? TextFormField(
              decoration: InputDecoration(
                hintText: 'Enter a note',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
              ),
                    maxLines: null,
                    initialValue: _notesEntity?.note ?? '',

                    onChanged: (value) {
                      if(_notesEntity!.note != value){
                        setState(() {
                          _notesEntity?.note = value;
                        });
                      }
                    },
                  )
                : Container(),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (context.mounted && _notesEntity != null) {
            NotebookState state = Provider.of<NotebookState>(
              context,
              listen: false,
            );
            state.edit(_notesEntity!);
            context.pop();
          }
        },
        tooltip: 'save',
        backgroundColor: Colors.blueAccent,
        shape: const CircleBorder(),
        child: const Icon(Icons.save, color: Colors.white),
      ),
    );
  }
}
