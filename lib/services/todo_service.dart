// lib/services/todo_service.dart
import 'package:abus/abus.dart';
import 'dart:math';
import '../models/todo.dart';
import '../handlers/todo_handler.dart';

class TodoService {
  static Future<ABUSResult> handleApiCall(
    InteractionDefinition interaction,
  ) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 200 + Random().nextInt(300)));

    try {
      switch (interaction.id) {
        case TodoInteractions.createTodo:
          return _handleCreateTodo(interaction);

        case TodoInteractions.updateTodo:
          return _handleUpdateTodo(interaction);

        case TodoInteractions.deleteTodo:
          return _handleDeleteTodo(interaction);

        case TodoInteractions.toggleLike:
        case TodoInteractions.toggleBookmark:
        case TodoInteractions.toggleComplete:
          return _handleToggleOperation(interaction);

        case TodoInteractions.loadTodos:
          return _handleLoadTodos(interaction);

        default:
          return ABUSResult.error(
            'Unknown interaction: ${interaction.id}',
            interactionId: interaction.id,
          );
      }
    } catch (e) {
      return ABUSResult.error(
        'API call failed: $e',
        interactionId: interaction.id,
      );
    }
  }

  static Future<ABUSResult> _handleCreateTodo(
    InteractionDefinition interaction,
  ) async {
    Todo? todo;

    if (interaction is ClassInteraction && interaction.payload is Todo) {
      todo = interaction.payload as Todo;
    }

    if (todo == null) {
      return ABUSResult.error(
        'No todo data provided',
        interactionId: interaction.id,
      );
    }

    // Simulate success
    return ABUSResult.success(
      data: {'created': true, 'todo': todo.toJson()},
      payload: todo,
      interactionId: interaction.id,
      metadata: {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  static Future<ABUSResult> _handleUpdateTodo(
    InteractionDefinition interaction,
  ) async {
    Todo? todo;

    if (interaction is ClassInteraction && interaction.payload is Todo) {
      todo = interaction.payload as Todo;
    }

    if (todo == null) {
      return ABUSResult.error(
        'No todo data provided',
        interactionId: interaction.id,
      );
    }

    return ABUSResult.success(
      data: {'updated': true, 'todo': todo.toJson()},
      payload: todo,
      interactionId: interaction.id,
    );
  }

  static Future<ABUSResult> _handleDeleteTodo(
    InteractionDefinition interaction,
  ) async {
    String? todoId;

    if (interaction is GenericInteraction) {
      final data = interaction.toJson()['data'] as Map<String, dynamic>?;
      todoId = data?['todoId'] as String?;
    }

    if (todoId == null) {
      return ABUSResult.error(
        'No todo ID provided',
        interactionId: interaction.id,
      );
    }

    return ABUSResult.success(
      data: {'deleted': true, 'todoId': todoId},
      interactionId: interaction.id,
    );
  }

  static Future<ABUSResult> _handleToggleOperation(
    InteractionDefinition interaction,
  ) async {
    String? todoId;

    if (interaction is GenericInteraction) {
      final data = interaction.toJson()['data'] as Map<String, dynamic>?;
      todoId = data?['todoId'] as String?;
    }

    if (todoId == null) {
      return ABUSResult.error(
        'No todo ID provided',
        interactionId: interaction.id,
      );
    }

    return ABUSResult.success(
      data: {'toggled': true, 'todoId': todoId, 'operation': interaction.id},
      interactionId: interaction.id,
    );
  }

  static Future<ABUSResult> _handleLoadTodos(
    InteractionDefinition interaction,
  ) async {
    // Simulate loading initial todos
    final sampleTodos = [
      Todo(
        id: '1',
        title: 'Learn Flutter ABUS',
        description: 'Understand optimistic updates and state management',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Todo(
        id: '2',
        title: 'Build Todo App',
        description: 'Create a working example with like and bookmark features',
        isLiked: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      Todo(
        id: '3',
        title: 'Test ABUS Integration',
        description: 'Verify all interactions work correctly',
        isBookmarked: true,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        updatedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ];

    // Load initial todos into the handler
    final handler = ABUS.manager.handlerCount > 0
        ? (ABUS.manager as dynamic)._handlers
              .whereType<TodoHandler>()
              .firstOrNull
        : null;

    if (handler != null) {
      handler.loadInitialTodos(sampleTodos);
    }

    return ABUSResult.success(
      data: {'todos': sampleTodos.map((t) => t.toJson()).toList()},
      interactionId: interaction.id,
    );
  }
}
