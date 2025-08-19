// lib/providers/todo_provider.dart
import 'package:flutter/foundation.dart';
import 'package:abus/abus.dart';
import '../../models/todo.dart';
import '../../services/todo_api_service.dart';

class TodoProvider extends ChangeNotifier with AbusProvider {
  final List<Todo> _todos = [];
  bool _isLoading = false;
  String? _error;

  List<Todo> get todos => List.unmodifiable(_todos);
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Todo> get completedTodos => _todos.where((t) => t.isCompleted).toList();
  List<Todo> get pendingTodos => _todos.where((t) => !t.isCompleted).toList();

  @override
  bool canHandle(InteractionDefinition interaction) {
    return interaction.tags.contains('todo');
  }

  @override
  Future<void> handleOptimistic(
    String interactionId,
    InteractionDefinition interaction,
  ) async {
    final payload = interaction.getPayload<Map<String, dynamic>>();
    if (payload == null) return;

    final action = payload['action'] as String?;

    switch (action) {
      case 'create':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final todo = Todo.fromJson(todoData);
          _todos.add(todo);
          notifyListeners();
        }
        break;

      case 'update':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final updatedTodo = Todo.fromJson(todoData);
          final index = _todos.indexWhere((t) => t.id == updatedTodo.id);
          if (index != -1) {
            _todos[index] = updatedTodo;
            notifyListeners();
          }
        }
        break;

      case 'delete':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          _todos.removeWhere((t) => t.id == todoId);
          notifyListeners();
        }
        break;

      case 'toggle':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          final index = _todos.indexWhere((t) => t.id == todoId);
          if (index != -1) {
            _todos[index] = _todos[index].copyWith(
              isCompleted: !_todos[index].isCompleted,
              updatedAt: DateTime.now(),
            );
            notifyListeners();
          }
        }
        break;
    }
  }

  @override
  Future<ABUSResult>? executeAPI(InteractionDefinition interaction) {
    final payload = interaction.getPayload<Map<String, dynamic>>();
    if (payload == null) return null;

    final action = payload['action'] as String?;

    switch (action) {
      case 'fetch':
        return _fetchTodos();
      case 'create':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final todo = Todo.fromJson(todoData);
          return _createTodo(todo);
        }
        break;
      case 'update':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final todo = Todo.fromJson(todoData);
          return _updateTodo(todo);
        }
        break;
      case 'delete':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          return _deleteTodo(todoId);
        }
        break;
      case 'toggle':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          final todo = _todos.firstWhere((t) => t.id == todoId);
          final updatedTodo = todo.copyWith(
            isCompleted: !todo.isCompleted,
            updatedAt: DateTime.now(),
          );
          return _updateTodo(updatedTodo);
        }
        break;
    }

    return null;
  }

  Future<ABUSResult> _fetchTodos() async {
    try {
      _setLoading(true);
      final todos = await TodoApiService.instance.fetchTodos();
      _todos.clear();
      _todos.addAll(todos);
      _error = null;
      _setLoading(false);
      return ABUSResult.success(data: todos.map((t) => t.toJson()).toList());
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return ABUSResult.error(e.toString());
    }
  }

  Future<ABUSResult> _createTodo(Todo todo) async {
    try {
      final createdTodo = await TodoApiService.instance.createTodo(todo);
      return ABUSResult.success(data: createdTodo.toJson());
    } catch (e) {
      return ABUSResult.error(e.toString());
    }
  }

  Future<ABUSResult> _updateTodo(Todo todo) async {
    try {
      final updatedTodo = await TodoApiService.instance.updateTodo(todo);
      return ABUSResult.success(data: updatedTodo.toJson());
    } catch (e) {
      return ABUSResult.error(e.toString());
    }
  }

  Future<ABUSResult> _deleteTodo(String id) async {
    try {
      await TodoApiService.instance.deleteTodo(id);
      return ABUSResult.success(data: {'deletedId': id});
    } catch (e) {
      return ABUSResult.error(e.toString());
    }
  }

  @override
  Future<void> handleCommit(
    String interactionId,
    InteractionDefinition interaction,
  ) async {
    // Update local state with server response if needed
    notifyListeners();
  }

  @override
  Future<void> handleRollback(
    String interactionId,
    InteractionDefinition interaction,
  ) async {
    // Revert optimistic changes
    final payload = interaction.getPayload<Map<String, dynamic>>();
    if (payload == null) return;

    final action = payload['action'] as String?;

    switch (action) {
      case 'create':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final todo = Todo.fromJson(todoData);
          _todos.removeWhere((t) => t.id == todo.id);
          notifyListeners();
        }
        break;

      case 'delete':
        // In a real app, you'd restore from previous state
        // For now, just refresh from server
        await _fetchTodos();
        break;

      case 'update':
      case 'toggle':
        // In a real app, you'd restore from previous state
        // For now, just refresh from server
        await _fetchTodos();
        break;
    }
  }

  @override
  Map<String, dynamic>? getCurrentState(InteractionDefinition interaction) {
    return {
      'todos': _todos.map((t) => t.toJson()).toList(),
      'isLoading': _isLoading,
      'error': _error,
    };
  }

  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  // Public methods for UI
  Future<ABUSResult> fetchTodos() {
    return ABUS.execute(
      ABUS
          .builder()
          .withId('fetch_todos')
          .withPayload({'action': 'fetch'})
          .addTag('todo')
          .build(),
    );
  }

  Future<ABUSResult> createTodo(String title, String description) {
    final todo = Todo(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
    );

    return ABUS.execute(
      ABUS
          .builder()
          .withId('create_todo_${todo.id}')
          .withPayload({'action': 'create', 'todo': todo.toJson()})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );
  }

  Future<ABUSResult> updateTodo(Todo todo) {
    return ABUS.execute(
      ABUS
          .builder()
          .withId('update_todo_${todo.id}')
          .withPayload({'action': 'update', 'todo': todo.toJson()})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );
  }

  Future<ABUSResult> toggleTodo(String todoId) {
    return ABUS.execute(
      ABUS
          .builder()
          .withId('toggle_todo_$todoId')
          .withPayload({'action': 'toggle', 'todoId': todoId})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );
  }

  Future<ABUSResult> deleteTodo(String todoId) {
    return ABUS.execute(
      ABUS
          .builder()
          .withId('delete_todo_$todoId')
          .withPayload({'action': 'delete', 'todoId': todoId})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );
  }
}
