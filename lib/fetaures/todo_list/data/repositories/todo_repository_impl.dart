import 'dart:async';
import 'dart:math';

import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  final List<Todo> _todos = [];
  int _idCounter = 0;
  final _todoStreamController = StreamController<List<Todo>>.broadcast();
  Timer? _updateTimer;
  final _random = Random();

  TodoRepositoryImpl() {
    _initializeTodos();
    _startRandomUpdates();
  }

  void _initializeTodos() {
    final initialTodos = [
      'Buy groceries',
      'Complete Flutter project',
      'Go to the gym',
      'Read a book',
      'Call mom',
      'Pay bills',
      'Clean the house',
      'Write documentation',
    ];

    for (final title in initialTodos) {
      _todos.add(Todo(
        id: (++_idCounter).toString(),
        title: title,
        isCompleted: _random.nextBool(),
        createdAt: DateTime.now().subtract(Duration(days: _random.nextInt(7))),
        userId: 'default_user',
      ));
    }
    _emitTodos('default_user');
  }

  void _startRandomUpdates() {
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      await _performRandomUpdate('default_user');
    });
  }

  Future<void> _performRandomUpdate(String userId) async {
    if (_todos.isEmpty) return;

    final userTodos = _todos.where((todo) => todo.userId == userId).toList();
    if (userTodos.isEmpty) return;

    final randomTodo = userTodos[_random.nextInt(userTodos.length)];
    final action = _random.nextInt(3); // 0: delete, 1: check, 2: uncheck

    try {
      switch (action) {
        case 0:
          await deleteTodo(todoId: randomTodo.id, userId: userId);
          print('Randomly deleted todo: ${randomTodo.title}');
          break;
        case 1:
          final updated = await checkTodo(todoId: randomTodo.id, userId: userId);
          print('Randomly checked todo: ${updated.title}');
          break;
        case 2:
          final updated = await uncheckTodo(todoId: randomTodo.id, userId: userId);
          print('Randomly unchecked todo: ${updated.title}');
          break;
      }
      // Ensure we emit the updated list after any operation
      _emitTodos(userId);
    } catch (e) {
      print('Error during random update: $e');
    }
  }

  @override
  Stream<List<Todo>> getTodos({required String userId}) {
    // Emit initial todos immediately
    _emitTodos(userId);
    
    // Create a filtered stream of todos for the specific user
    return _todoStreamController.stream.map((todos) {
      return todos.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Sort by creation date, newest first
    });
  }

  void _emitTodos(String userId) {
    if (!_todoStreamController.isClosed) {
      _todoStreamController.add(_todos.toList());
    }
  }

  @override
  Future<Todo> createTodo({
    required String title,
    required String userId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final todo = Todo(
      id: (++_idCounter).toString(),
      title: title,
      isCompleted: false,
      createdAt: DateTime.now(),
      userId: userId,
    );
    _todos.add(todo);
    _emitTodos(userId);
    return todo;
  }

  @override
  Future<void> deleteTodo({
    required String todoId,
    required String userId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _todos.removeWhere((todo) => todo.id == todoId && todo.userId == userId);
    _emitTodos(userId);
  }

  @override
  Future<Todo> checkTodo({
    required String todoId,
    required String userId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final todoIndex = _todos.indexWhere(
      (todo) => todo.id == todoId && todo.userId == userId,
    );
    if (todoIndex == -1) {
      throw Exception('Todo not found');
    }
    final updatedTodo = _todos[todoIndex].copyWith(isCompleted: true);
    _todos[todoIndex] = updatedTodo;
    _emitTodos(userId);
    return updatedTodo;
  }

  @override
  Future<Todo> uncheckTodo({
    required String todoId,
    required String userId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final todoIndex = _todos.indexWhere(
      (todo) => todo.id == todoId && todo.userId == userId,
    );
    if (todoIndex == -1) {
      throw Exception('Todo not found');
    }
    final updatedTodo = _todos[todoIndex].copyWith(isCompleted: false);
    _todos[todoIndex] = updatedTodo;
    _emitTodos(userId);
    return updatedTodo;
  }

  void dispose() {
    _updateTimer?.cancel();
    _todoStreamController.close();
  }
} 