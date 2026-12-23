// lib/main.dart
import 'package:flutter/material.dart';
import 'package:abus/abus.dart';
import 'handlers/todo_handler.dart';
import 'services/todo_service.dart';
import 'screens/all_todos_screen.dart';
import 'screens/bookmarked_todos_screen.dart';
import 'screens/liked_todos_screen.dart';

void main() {
  // Initialize ABUS dependencies
  _setupABUS();

  runApp(const TodoApp());
}

void _setupABUS() {
  // Register the todo handler
  ABUS.registerHandler(TodoHandler());

  // Register API handler for network operations
  ABUS.registerApiHandler((interaction) async {
    return TodoService.handleApiCall(interaction);
  });
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ABUS Todo App',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const MainNavigator(),
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const AllTodosScreen(),
    const BookmarkedTodosScreen(),
    const LikedTodosScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'All Todos'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Bookmarked',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Liked'),
        ],
      ),
    );
  }
}
