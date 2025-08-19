// lib/bloc/todo_event.dart
import 'package:todo_abus_example/models/todo.dart';

abstract class TodoEvent {}

class FetchTodos extends TodoEvent {}

class CreateTodo extends TodoEvent {
  final String title;
  final String description;

  CreateTodo({required this.title, this.description = ''});
}

class UpdateTodo extends TodoEvent {
  final Todo todo;

  UpdateTodo(this.todo);
}

class ToggleTodo extends TodoEvent {
  final String todoId;

  ToggleTodo(this.todoId);
}

class DeleteTodo extends TodoEvent {
  final String todoId;

  DeleteTodo(this.todoId);
}
