// lib/services/todo_api_service.dart
import 'dart:math';
import '../models/todo.dart';

/// Mock API service for todos
class TodoApiService {
  static final TodoApiService _instance = TodoApiService._();
  static TodoApiService get instance => _instance;
  TodoApiService._();

  final Random _random = Random();
  final List<Todo> _mockDatabase = [];

  /// Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1000)));
  }

  /// Simulate occasional failures
  void _simulateFailure() {
    if (_random.nextInt(10) == 0) {
      throw Exception('Random API failure for testing');
    }
  }

  Future<List<Todo>> fetchTodos() async {
    await _simulateDelay();
    _simulateFailure();
    return List.from(_mockDatabase);
  }

  Future<Todo> createTodo(Todo todo) async {
    await _simulateDelay();
    _simulateFailure();

    final newTodo = todo.copyWith(
      id: 'todo_${_random.nextInt(10000)}',
      createdAt: DateTime.now(),
    );
    _mockDatabase.add(newTodo);
    return newTodo;
  }

  Future<Todo> updateTodo(Todo todo) async {
    await _simulateDelay();
    _simulateFailure();

    final index = _mockDatabase.indexWhere((t) => t.id == todo.id);
    if (index == -1) {
      throw Exception('Todo not found: ${todo.id}');
    }

    final updatedTodo = todo.copyWith(updatedAt: DateTime.now());
    _mockDatabase[index] = updatedTodo;
    return updatedTodo;
  }

  Future<void> deleteTodo(String id) async {
    await _simulateDelay();
    _simulateFailure();

    _mockDatabase.removeWhere((t) => t.id == id);
  }
}
