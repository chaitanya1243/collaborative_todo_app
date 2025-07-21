import '../entities/todo.dart';

abstract class TodoRepository {
  /// Creates a new todo
  Future<Todo> createTodo({
    required String title,
    required String userId,
  });

  /// Deletes a todo by its ID
  Future<void> deleteTodo({
    required String todoId,
    required String userId,
  });

  /// Marks a todo as completed
  Future<Todo> checkTodo({
    required String todoId,
    required String userId,
  });

  /// Marks a todo as uncompleted
  Future<Todo> uncheckTodo({
    required String todoId,
    required String userId,
  });
} 