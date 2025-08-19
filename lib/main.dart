// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:abus/abus.dart';
import 'providers/todo_provider.dart';
import 'screens/todo_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final provider = TodoProvider();
        // Register the provider with ABUS
        ABUS.registerHandler(provider);
        return provider;
      },
      child: MaterialApp(
        title: 'Todo App with ABUS',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: TodoScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// // lib/main.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:abus/abus.dart';
// import 'bloc/todo_bloc.dart';
// import 'screens/todo_screen_bloc.dart';

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) {
//         final bloc = TodoBloc();
//         // Register the BLoC with ABUS
//         ABUS.registerHandler(bloc);
//         return bloc;
//       },
//       child: MaterialApp(
//         title: 'Todo App with ABUS & BLoC',
//         theme: ThemeData(
//           colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//           useMaterial3: true,
//         ),
//         home: TodoScreenBloc(),
//         debugShowCheckedModeBanner: false,
//       ),
//     );
//   }
// }
