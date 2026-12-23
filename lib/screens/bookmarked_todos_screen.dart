// lib/screens/bookmarked_todos_screen.dart
import 'package:flutter/material.dart';
import 'package:abus/abus.dart';
import '../models/todo.dart';
import '../handlers/todo_handler.dart';
import '../widgets/todo_item_widget.dart';

class BookmarkedTodosScreen extends StatefulWidget {
  const BookmarkedTodosScreen({super.key});

  @override
  State<BookmarkedTodosScreen> createState() => _BookmarkedTodosScreenState();
}

class _BookmarkedTodosScreenState extends State<BookmarkedTodosScreen>
    with AbusWidgetMixin<BookmarkedTodosScreen> {
  @override
  AbusUpdateConfig get abusConfig => const AbusUpdateConfig(
    tags: {'todo', 'bookmark'},
    debounceDelay: Duration(milliseconds: 100),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarked Todos')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {

    if (handler == null) {
      return const Center(child: Text('Todo handler not found'));
    }

    final bookmarkedTodos = handler.bookmarkedTodos;

    if (bookmarkedTodos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No bookmarked todos',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Bookmark todos from the All Todos tab',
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
      itemCount: bookmarkedTodos.length,
      itemBuilder: (context, index) {
        return TodoItemWidget(
          todo: bookmarkedTodos[index],
          onToggleLike: () => _toggleLike(bookmarkedTodos[index].id),
          onToggleBookmark: () => _toggleBookmark(bookmarkedTodos[index].id),
          onToggleComplete: () => _toggleComplete(bookmarkedTodos[index].id),
          onEdit: () => _showEditDialog(bookmarkedTodos[index]),
          onDelete: () => _deleteTodo(bookmarkedTodos[index].id),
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

  void _showEditDialog(Todo todo) {
    showDialog(
      context: context,
      builder: (context) => _EditTodoDialog(todo: todo),
    );
  }
}

class _EditTodoDialog extends StatefulWidget {
  final Todo todo;

  const _EditTodoDialog({required this.todo});

  @override
  State<_EditTodoDialog> createState() => _EditTodoDialogState();
}

class _EditTodoDialogState extends State<_EditTodoDialog>
    with AbusWidgetMixin<_EditTodoDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo.title);
    _descriptionController = TextEditingController(
      text: widget.todo.description,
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
      title: const Text('Edit Todo'),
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
      final updatedTodo = widget.todo.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        updatedAt: DateTime.now(),
      );

      executeInteraction(TodoHandler.updateTodoInteraction(updatedTodo));
      Navigator.of(context).pop();
    }
  }
}
