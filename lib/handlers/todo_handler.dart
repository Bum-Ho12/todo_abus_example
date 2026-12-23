// lib/handlers/todo_handler.dart
import 'package:abus/abus.dart';
import 'package:flutter/material.dart';
import '../models/todo.dart';

class TodoHandler extends CustomAbusHandler with ChangeNotifier {
  final Map<String, Todo> _todos = {};
  final Map<String, Map<String, dynamic>> _previousStates = {};
  bool _isLoading = false;

  // Getters
  List<Todo> get allTodos =>
      _todos.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Todo> get likedTodos => allTodos.where((todo) => todo.isLiked).toList();

  List<Todo> get bookmarkedTodos =>
      allTodos.where((todo) => todo.isBookmarked).toList();

  bool get isLoading => _isLoading;

  Todo? getTodoById(String id) => _todos[id];

  @override
  bool canHandle(InteractionDefinition interaction) {
    return interaction.id.startsWith('todo_') ||
        [
          TodoInteractions.createTodo,
          TodoInteractions.updateTodo,
          TodoInteractions.deleteTodo,
          TodoInteractions.toggleLike,
          TodoInteractions.toggleBookmark,
          TodoInteractions.toggleComplete,
          TodoInteractions.loadTodos,
        ].contains(interaction.id);
  }

  @override
  Future<void> handleOptimistic(
    String interactionId,
    InteractionDefinition interaction,
  ) async {
    // Store current state before making changes
    _previousStates[interactionId] = getCurrentState(interaction) ?? {};

    switch (interaction.id) {
      case TodoInteractions.createTodo:
        final todo = _extractTodoFromInteraction(interaction);
        if (todo != null) {
          _todos[todo.id] = todo;
          notifyListeners();
        }
        break;

      case TodoInteractions.updateTodo:
        final todo = _extractTodoFromInteraction(interaction);
        if (todo != null && _todos.containsKey(todo.id)) {
          _todos[todo.id] = todo;
          notifyListeners();
        }
        break;

      case TodoInteractions.deleteTodo:
        final todoId = _extractTodoId(interaction);
        if (todoId != null) {
          _todos.remove(todoId);
          notifyListeners();
        }
        break;

      case TodoInteractions.toggleLike:
        _toggleTodoProperty(
          interaction,
          (todo) =>
              todo.copyWith(isLiked: !todo.isLiked, updatedAt: DateTime.now()),
        );
        break;

      case TodoInteractions.toggleBookmark:
        _toggleTodoProperty(
          interaction,
          (todo) => todo.copyWith(
            isBookmarked: !todo.isBookmarked,
            updatedAt: DateTime.now(),
          ),
        );
        break;

      case TodoInteractions.toggleComplete:
        _toggleTodoProperty(
          interaction,
          (todo) => todo.copyWith(
            isCompleted: !todo.isCompleted,
            updatedAt: DateTime.now(),
          ),
        );
        break;

      case TodoInteractions.loadTodos:
        _isLoading = true;
        notifyListeners();
        break;
    }
  }

  @override
  Future<void> handleCommit(
    String interactionId,
    InteractionDefinition interaction,
  ) async {
    // Clean up stored state after successful commit
    _previousStates.remove(interactionId);

    switch (interaction.id) {
      case TodoInteractions.loadTodos:
        _isLoading = false;
        notifyListeners();
        break;
    }
  }

  @override
  Future<void> handleRollback(
    String interactionId,
    InteractionDefinition interaction,
  ) async {
    // Restore previous state
    final previousState = _previousStates[interactionId];
    if (previousState != null) {
      _restoreState(previousState);
      _previousStates.remove(interactionId);
      notifyListeners();
    }
  }

  @override
  Map<String, dynamic>? getCurrentState(InteractionDefinition interaction) {
    return {
      'todos': _todos.map((key, value) => MapEntry(key, value.toJson())),
      'isLoading': _isLoading,
    };
  }

  void _restoreState(Map<String, dynamic> state) {
    _todos.clear();

    final todosData = state['todos'] as Map<String, dynamic>?;
    if (todosData != null) {
      todosData.forEach((key, value) {
        _todos[key] = Todo.fromJson(value as Map<String, dynamic>);
      });
    }

    _isLoading = state['isLoading'] as bool? ?? false;
  }

  Todo? _extractTodoFromInteraction(InteractionDefinition interaction) {
    if (interaction is ClassInteraction && interaction.payload is Todo) {
      return interaction.payload as Todo;
    } else if (interaction is GenericInteraction) {
      final data = interaction.toJson()['data'] as Map<String, dynamic>?;
      if (data != null && data.containsKey('todo')) {
        return Todo.fromJson(data['todo'] as Map<String, dynamic>);
      }
    }
    return null;
  }

  String? _extractTodoId(InteractionDefinition interaction) {
    if (interaction is ClassInteraction && interaction.payload is String) {
      return interaction.payload as String;
    } else if (interaction is GenericInteraction) {
      final data = interaction.toJson()['data'] as Map<String, dynamic>?;
      return data?['todoId'] as String?;
    }
    return null;
  }

  void _toggleTodoProperty(
    InteractionDefinition interaction,
    Todo Function(Todo) modifier,
  ) {
    final todoId = _extractTodoId(interaction);
    if (todoId != null && _todos.containsKey(todoId)) {
      _todos[todoId] = modifier(_todos[todoId]!);
      notifyListeners();
    }
  }

  // Helper method to load initial todos
  void loadInitialTodos(List<Todo> todos) {
    _todos.clear();
    for (final todo in todos) {
      _todos[todo.id] = todo;
    }
    _isLoading = false;
    notifyListeners();
  }

  // Helper methods for creating interactions
  static InteractionDefinition createTodoInteraction(Todo todo) {
    return ClassInteraction<Todo>(
      id: TodoInteractions.createTodo,
      payload: todo,
      supportsOptimistic: true,
      tags: {'todo', 'create'},
    );
  }

  static InteractionDefinition updateTodoInteraction(Todo todo) {
    return ClassInteraction<Todo>(
      id: TodoInteractions.updateTodo,
      payload: todo,
      supportsOptimistic: true,
      tags: {'todo', 'update'},
    );
  }

  static InteractionDefinition deleteTodoInteraction(String todoId) {
    return GenericInteraction(
      id: TodoInteractions.deleteTodo,
      data: {'todoId': todoId},
      supportsOptimistic: true,
      tags: {'todo', 'delete'},
    );
  }

  static InteractionDefinition toggleLikeInteraction(String todoId) {
    return GenericInteraction(
      id: TodoInteractions.toggleLike,
      data: {'todoId': todoId},
      supportsOptimistic: true,
      tags: {'todo', 'like'},
    );
  }

  static InteractionDefinition toggleBookmarkInteraction(String todoId) {
    return GenericInteraction(
      id: TodoInteractions.toggleBookmark,
      data: {'todoId': todoId},
      supportsOptimistic: true,
      tags: {'todo', 'bookmark'},
    );
  }

  static InteractionDefinition toggleCompleteInteraction(String todoId) {
    return GenericInteraction(
      id: TodoInteractions.toggleComplete,
      data: {'todoId': todoId},
      supportsOptimistic: true,
      tags: {'todo', 'complete'},
    );
  }

  static InteractionDefinition loadTodosInteraction() {
    return GenericInteraction(
      id: TodoInteractions.loadTodos,
      data: {},
      supportsOptimistic: false,
      tags: {'todo', 'load'},
    );
  }
}
