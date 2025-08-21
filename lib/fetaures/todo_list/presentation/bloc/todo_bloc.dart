import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository _repository;
  List<Todo> _todos = [];
  StreamSubscription<List<Todo>>? _todosSubscription;

  TodoBloc({
    required TodoRepository repository,
  })  : _repository = repository,
        super(TodoInitial()) {
    on<LoadTodosEvent>(_onLoadTodos);
    on<AddTodoEvent>(_onAddTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<CheckTodoEvent>(_onCheckTodo);
    on<UncheckTodoEvent>(_onUncheckTodo);
    on<TodosLoadedFromStreamEvent>(_onTodosLoadedFromStream);
  }

  Future<void> _onLoadTodos(
    LoadTodosEvent event,
    Emitter<TodoState> emit,
  ) async {
    try {
      emit(TodoLoading());
      // Cancel any existing subscription
      await _todosSubscription?.cancel();
      
      // Get the initial todos
      final initialTodos = await _repository.getTodos(userId: event.userId).first;
      _todos = initialTodos;
      if (emit.isDone) return;
      emit(TodoLoaded(_todos));

      // Subscribe to the todos stream for subsequent updates
      _todosSubscription = _repository.getTodos(userId: event.userId).listen(
        (todos) {
          _todos = todos;
          add(TodosLoadedFromStreamEvent(todos: todos));
        },
        onError: (error) {
          if (emit.isDone) return;
          emit(TodoError(error.toString()));
        },
      );
    } catch (e) {
      if (emit.isDone) return;
      emit(TodoError(e.toString()));
    }
  }

  void _onTodosLoadedFromStream(
    TodosLoadedFromStreamEvent event,
    Emitter<TodoState> emit,
  ) {
    _todos = event.todos;
    emit(TodoLoaded(_todos));
  }

  Future<void> _onAddTodo(
    AddTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    try {
      final todo = await _repository.createTodo(
        title: event.title,
        userId: event.userId,
      );
      // emit(TodoActionSuccess(
      //   message: 'Todo created successfully',
      //   todo: todo,
      // ));
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> _onDeleteTodo(
    DeleteTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    try {
      emit(TodoLoading());
      await _repository.deleteTodo(
        todoId: event.todoId,
        userId: event.userId,
      );
      emit(TodoActionSuccess(message: 'Todo deleted successfully'));
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> _onCheckTodo(
    CheckTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    try {
      emit(TodoLoading());
      final updatedTodo = await _repository.checkTodo(
        todoId: event.todoId,
        userId: event.userId,
      );
      emit(TodoActionSuccess(
        message: 'Todo marked as completed',
        todo: updatedTodo,
      ));
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> _onUncheckTodo(
    UncheckTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    try {
      emit(TodoLoading());
      final updatedTodo = await _repository.uncheckTodo(
        todoId: event.todoId,
        userId: event.userId,
      );
      emit(TodoActionSuccess(
        message: 'Todo marked as uncompleted',
        todo: updatedTodo,
      ));
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _todosSubscription?.cancel();
    return super.close();
  }
} 