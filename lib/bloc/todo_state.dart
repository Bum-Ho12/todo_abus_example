// lib/bloc/todo_state.dart
import 'package:todo_abus_example/models/todo.dart';

enum TodoStatus { initial, loading, success, failure }

class TodoState {
  final List<Todo> todos;
  final TodoStatus status;
  final String? error;

  TodoState({
    this.todos = const [],
    this.status = TodoStatus.initial,
    this.error,
  });

  List<Todo> get completedTodos => todos.where((t) => t.isCompleted).toList();
  List<Todo> get pendingTodos => todos.where((t) => !t.isCompleted).toList();

  TodoState copyWith({List<Todo>? todos, TodoStatus? status, String? error}) {
    return TodoState(
      todos: todos ?? this.todos,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }

  @override
  String toString() =>
      'TodoState(status: $status, todos: ${todos.length}, error: $error)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoState &&
          runtimeType == other.runtimeType &&
          todos == other.todos &&
          status == other.status &&
          error == other.error;

  @override
  int get hashCode => todos.hashCode ^ status.hashCode ^ error.hashCode;
}
