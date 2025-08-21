import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'fetaures/todo_list/data/repositories/todo_repository_impl.dart';
import 'fetaures/todo_list/presentation/bloc/todo_bloc.dart';
import 'fetaures/todo_list/presentation/bloc/todo_event.dart';
import 'fetaures/todo_list/presentation/pages/todo_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) {
          final todoRepository = TodoRepositoryImpl();
          return TodoBloc(repository: todoRepository)
            ..add(const LoadTodosEvent(userId: 'user_1'));
        },
        child: const TodoListScreen(userId: 'user_1'),
      ),
    );
  }
}
