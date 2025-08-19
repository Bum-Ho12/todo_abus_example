// lib/bloc/todo_bloc.dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:abus/abus.dart';
import '../models/todo.dart';
import '../services/todo_api_service.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> with AbusBloc<TodoState> {
  TodoBloc() : super(TodoState()) {
    on<FetchTodos>(_onFetchTodos);
    on<CreateTodo>(_onCreateTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<ToggleTodo>(_onToggleTodo);
    on<DeleteTodo>(_onDeleteTodo);
  }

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
    final currentTodos = List<Todo>.from(state.todos);

    switch (action) {
      case 'create':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final todo = Todo.fromJson(todoData);
          currentTodos.add(todo);
          emit(state.copyWith(todos: currentTodos));
        }
        break;

      case 'update':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final updatedTodo = Todo.fromJson(todoData);
          final index = currentTodos.indexWhere((t) => t.id == updatedTodo.id);
          if (index != -1) {
            currentTodos[index] = updatedTodo;
            emit(state.copyWith(todos: currentTodos));
          }
        }
        break;

      case 'delete':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          currentTodos.removeWhere((t) => t.id == todoId);
          emit(state.copyWith(todos: currentTodos));
        }
        break;

      case 'toggle':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          final index = currentTodos.indexWhere((t) => t.id == todoId);
          if (index != -1) {
            currentTodos[index] = currentTodos[index].copyWith(
              isCompleted: !currentTodos[index].isCompleted,
              updatedAt: DateTime.now(),
            );
            emit(state.copyWith(todos: currentTodos));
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
        return _fetchTodosAPI();
      case 'create':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final todo = Todo.fromJson(todoData);
          return _createTodoAPI(todo);
        }
        break;
      case 'update':
        final todoData = payload['todo'] as Map<String, dynamic>?;
        if (todoData != null) {
          final todo = Todo.fromJson(todoData);
          return _updateTodoAPI(todo);
        }
        break;
      case 'delete':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          return _deleteTodoAPI(todoId);
        }
        break;
      case 'toggle':
        final todoId = payload['todoId'] as String?;
        if (todoId != null) {
          final todo = state.todos.firstWhere((t) => t.id == todoId);
          final updatedTodo = todo.copyWith(
            isCompleted: !todo.isCompleted,
            updatedAt: DateTime.now(),
          );
          return _updateTodoAPI(updatedTodo);
        }
        break;
    }

    return null;
  }

  Future<ABUSResult> _fetchTodosAPI() async {
    try {
      final todos = await TodoApiService.instance.fetchTodos();
      return ABUSResult.success(data: todos.map((t) => t.toJson()).toList());
    } catch (e) {
      return ABUSResult.error(e.toString());
    }
  }

  Future<ABUSResult> _createTodoAPI(Todo todo) async {
    try {
      final createdTodo = await TodoApiService.instance.createTodo(todo);
      return ABUSResult.success(data: createdTodo.toJson());
    } catch (e) {
      return ABUSResult.error(e.toString());
    }
  }

  Future<ABUSResult> _updateTodoAPI(Todo todo) async {
    try {
      final updatedTodo = await TodoApiService.instance.updateTodo(todo);
      return ABUSResult.success(data: updatedTodo.toJson());
    } catch (e) {
      return ABUSResult.error(e.toString());
    }
  }

  Future<ABUSResult> _deleteTodoAPI(String id) async {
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
    // API succeeded, state is already updated optimistically
    // Could update with server response if needed
  }

  @override
  Future<void> handleRollback(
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
          final currentTodos = List<Todo>.from(state.todos);
          currentTodos.removeWhere((t) => t.id == todo.id);
          emit(state.copyWith(todos: currentTodos));
        }
        break;

      case 'delete':
      case 'update':
      case 'toggle':
        // In a real app, you'd restore from previous state snapshot
        // For now, refresh from server
        add(FetchTodos());
        break;
    }
  }

  @override
  Map<String, dynamic>? getCurrentState(InteractionDefinition interaction) {
    return {
      'todos': state.todos.map((t) => t.toJson()).toList(),
      'status': state.status.toString(),
      'error': state.error,
    };
  }

  // Event handlers
  Future<void> _onFetchTodos(FetchTodos event, Emitter<TodoState> emit) async {
    emit(state.copyWith(status: TodoStatus.loading));

    final result = await ABUS.execute(
      ABUS
          .builder()
          .withId('fetch_todos')
          .withPayload({'action': 'fetch'})
          .addTag('todo')
          .withOptimistic(false)
          .build(),
    );

    if (result.isSuccess) {
      final todosData = result.getData<List<dynamic>>();
      if (todosData != null) {
        final todos = todosData
            .map((data) => Todo.fromJson(data as Map<String, dynamic>))
            .toList();
        emit(
          state.copyWith(todos: todos, status: TodoStatus.success, error: null),
        );
      }
    } else {
      emit(state.copyWith(status: TodoStatus.failure, error: result.error));
    }
  }

  Future<void> _onCreateTodo(CreateTodo event, Emitter<TodoState> emit) async {
    final todo = Todo(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      title: event.title,
      description: event.description,
    );

    final result = await ABUS.execute(
      ABUS
          .builder()
          .withId('create_todo_${todo.id}')
          .withPayload({'action': 'create', 'todo': todo.toJson()})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );

    if (result.isSuccess) {
      final todoData = result.getData<Map<String, dynamic>>();
      if (todoData != null) {
        final createdTodo = Todo.fromJson(todoData);
        final currentTodos = List<Todo>.from(state.todos);
        // Replace temp todo with real one
        final tempIndex = currentTodos.indexWhere((t) => t.id == todo.id);
        if (tempIndex != -1) {
          currentTodos[tempIndex] = createdTodo;
          emit(state.copyWith(todos: currentTodos));
        }
      }
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    await ABUS.execute(
      ABUS
          .builder()
          .withId('update_todo_${event.todo.id}')
          .withPayload({'action': 'update', 'todo': event.todo.toJson()})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );
  }

  Future<void> _onToggleTodo(ToggleTodo event, Emitter<TodoState> emit) async {
    await ABUS.execute(
      ABUS
          .builder()
          .withId('toggle_todo_${event.todoId}')
          .withPayload({'action': 'toggle', 'todoId': event.todoId})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    await ABUS.execute(
      ABUS
          .builder()
          .withId('delete_todo_${event.todoId}')
          .withPayload({'action': 'delete', 'todoId': event.todoId})
          .addTag('todo')
          .withOptimistic(true)
          .build(),
    );
  }
}
