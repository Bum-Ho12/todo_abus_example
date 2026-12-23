// lib/screens/all_todos_screen.dart
import 'package:flutter/material.dart';
import 'package:abus/abus.dart';
import '../models/todo.dart';
import '../handlers/todo_handler.dart';
import '../widgets/todo_item_widget.dart';

class AllTodosScreen extends StatefulWidget {
  const AllTodosScreen({super.key});

  @override
  State<AllTodosScreen> createState() => _AllTodosScreenState();
}

class _AllTodosScreenState extends State<AllTodosScreen>
    with AbusWidgetMixin<AllTodosScreen> {
  @override
  AbusUpdateConfig get abusConfig => const AbusUpdateConfig(
    tags: {'todo'},
    debounceDelay: Duration(milliseconds: 100),
  );

  @override
  void initState() {
    super.initState();
    // Load todos when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTodos();
    });
  }

  void _loadTodos() {
    executeInteraction(TodoHandler.loadTodosInteraction());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Todos'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTodos),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateTodoDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {

    if (handler == null) {
      return const Center(child: Text('Todo handler not found'));
    }

    if (handler.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final todos = handler.allTodos;

    if (todos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_add, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No todos yet',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to create your first todo',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: todos.length,
      itemBuilder: (context, index) {
        return TodoItemWidget(
          todo: todos[index],
          onToggleLike: () => _toggleLike(todos[index].id),
          onToggleBookmark: () => _toggleBookmark(todos[index].id),
          onToggleComplete: () => _toggleComplete(todos[index].id),
          onEdit: () => _showEditTodoDialog(todos[index]),
          onDelete: () => _deleteTodo(todos[index].id),
        );
      },
    );
  }

  void _toggleLike(String todoId) {
    executeInteraction(TodoHandler.toggleLikeInteraction(todoId));
  }

  void _toggleBookmark(String todoId) {
    executeInteraction(TodoHandler.toggleBookmarkInteraction(todoId));
  }

  void _toggleComplete(String todoId) {
    executeInteraction(TodoHandler.toggleCompleteInteraction(todoId));
  }

  void _deleteTodo(String todoId) {
    executeInteraction(TodoHandler.deleteTodoInteraction(todoId));
  }

  void _showCreateTodoDialog() {
    showDialog(
      context: context,
      builder: (context) => TodoFormDialog(
        title: 'Create Todo',
        onSave: (title, description) {
          final todo = Todo(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: title,
            description: description,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          executeInteraction(TodoHandler.createTodoInteraction(todo));
        },
      ),
    );
  }

  void _showEditTodoDialog(Todo todo) {
    showDialog(
      context: context,
      builder: (context) => TodoFormDialog(
        title: 'Edit Todo',
        initialTitle: todo.title,
        initialDescription: todo.description,
        onSave: (title, description) {
          final updatedTodo = todo.copyWith(
            title: title,
            description: description,
            updatedAt: DateTime.now(),
          );

          executeInteraction(TodoHandler.updateTodoInteraction(updatedTodo));
        },
      ),
    );
  }
}

class TodoFormDialog extends StatefulWidget {
  final String title;
  final String? initialTitle;
  final String? initialDescription;
  final Function(String title, String description) onSave;

  const TodoFormDialog({
    super.key,
    required this.title,
    this.initialTitle,
    this.initialDescription,
    required this.onSave,
  });

  @override
  State<TodoFormDialog> createState() => _TodoFormDialogState();
}

class _TodoFormDialogState extends State<TodoFormDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _descriptionController = TextEditingController(
      text: widget.initialDescription ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Enter todo title',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter todo description',
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Description is required';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      widget.onSave(
        _titleController.text.trim(),
        _descriptionController.text.trim(),
      );
      Navigator.of(context).pop();
    }
  }
}
