import 'package:flutter/material.dart';
import 'package:flutter_diary_app/components/edit_notes_widget.dart';
import 'package:flutter_diary_app/components/notes_widget.dart';
import 'package:flutter_diary_app/state/notebook_state.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class StateAppWidget extends StatelessWidget {
  const StateAppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    NotebookState notebookState = NotebookState();
    notebookState.load();

    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (context) => notebookState)],
      child: MaterialApp.router(title: 'Diary app', routerConfig: router()),
    );
  }

  GoRouter router() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const NotesWidget(),
          routes: [
            GoRoute(
              path: 'edit/:id',
              builder: (context, state) => EditNotesWidget(
                id: state.pathParameters['id']!
              ),
            ),
          ],
        ),
      ],
    );
  }
}
