import 'package:equatable/equatable.dart';
import '../../domain/entities/todo.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodosEvent extends TodoEvent {
  final String userId;

  const LoadTodosEvent({
    required this.userId,
  });

  @override
  List<Object?> get props => [userId];
}

class AddTodoEvent extends TodoEvent {
  final String title;
  final String userId;

  const AddTodoEvent({
    required this.title,
    required this.userId,
  });

  @override
  List<Object?> get props => [title, userId];
}

class DeleteTodoEvent extends TodoEvent {
  final String todoId;
  final String userId;

  const DeleteTodoEvent({
    required this.todoId,
    required this.userId,
  });

  @override
  List<Object?> get props => [todoId, userId];
}

class CheckTodoEvent extends TodoEvent {
  final String todoId;
  final String userId;

  const CheckTodoEvent({
    required this.todoId,
    required this.userId,
  });

  @override
  List<Object?> get props => [todoId, userId];
}

class UncheckTodoEvent extends TodoEvent {
  final String todoId;
  final String userId;

  const UncheckTodoEvent({
    required this.todoId,
    required this.userId,
  });

  @override
  List<Object?> get props => [todoId, userId];
}

class TodosLoadedFromStreamEvent extends TodoEvent {
  final List<Todo> todos;

  const TodosLoadedFromStreamEvent({
    required this.todos,
  });

  @override
  List<Object?> get props => [todos];
} 