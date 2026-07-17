import 'package:flutter/material.dart';
import 'package:flutter_diary_app/state/notebook_state.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_diary_app/db/dto/notes_entity.dart';

class NotesWidget extends StatelessWidget {
  const NotesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotebookState>(
      builder: (context, state, child) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color.fromRGBO(220, 220, 220, 1),
            title: const Text(
              'Notes',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 36),
            ),
          ),
          body: state.status == Status.done
              ? Container(
                  color: const Color.fromRGBO(220, 220, 220, 1),
                  width: double.infinity,
                  child: ListView.builder(
                    itemCount: state.notes.length,
                    itemBuilder: (context, index) {
                      NotesEntity notesEntity = state.notes[index];
                      if (index == state.notes.length) {
                        return const SizedBox(height: 100, width: 1);
                      }
                      return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(
                              top: 8,
                              left: 16,
                              right: 16,
                              bottom: 16,
                            ),
                            child: Slidable(
                              key: ValueKey(notesEntity),
                              endActionPane: ActionPane(
                                extentRatio: 0.2,
                                motion: BehindMotion(),
                                children: [ SlidableAction(
                                  onPressed: (BuildContext context) async {
                                    NotebookState state = Provider.of<NotebookState>(
                                      context,
                                      listen: false,
                                    );
                                    await state.delete(notesEntity);

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).clearSnackBars();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("Note deleted"),
                                        duration: Duration(seconds: 2),)
                                      );
                                    }

                                  },
                                  // borderRadius: BorderRadius.only(
                                  //   topRight: Radius.circular(8),
                                  //   bottomRight: Radius.circular(8),
                                  // ),
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                  backgroundColor: const Color.fromRGBO(0, 0, 0, 0.3),
                                  icon: Icons.delete_forever,
                                  foregroundColor: Colors.red,
                                  label: 'Delete',

                                ),
                                ],
                              ),
                              child: GestureDetector(
                              onTap: () {
                                context.push("/edit/${notesEntity.id}");
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 12,
                                ),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      notesEntity.note,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    SizedBox(height: 16, width: 1),
                                    Container(
                                      color: Color.fromRGBO(220, 220, 220, 1),
                                      width: double.infinity,
                                      height: 2,
                                    ),
                                    SizedBox(height: 8, width: 1),
                                    Text(
                                      notesEntity.date,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ),
                          );

                    },
                  ),
                )
              : const Center(child: CircularProgressIndicator()),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: state.status == Status.done
              ? FloatingActionButton(
                  onPressed: () async {
                    NotebookState state = Provider.of<NotebookState>(
                      context,
                      listen: false,
                    );
                    NotesEntity notebookEntity = await state.create();
                    if (context.mounted) {
                      context.push('/edit/${notebookEntity.id}');
                    }
                  },
                  tooltip: 'add',
                  backgroundColor: Colors.blue,
                  shape: const CircleBorder(),
                  child: Icon(Icons.add, color: Colors.white),
                )
              : null,
        );
      },
    );
  }
}
