// lib/main.dart
// This is the entry point of your application.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todoapp/providers/theme_provider.dart';
import 'package:todoapp/screens/add_task_screen.dart';
import 'package:todoapp/screens/dashboard_screen.dart';

void main() {
  runApp(
    // Wrap the app in a ProviderScope for Riverpod to work.
    const ProviderScope(child: MyApp()),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: falsegit,
      title: 'My To-Do App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: const AppBarTheme(elevation: 0),
      ),
      darkTheme: ThemeData.dark().copyWith(
        primaryColor: Colors.deepPurple,
        appBarTheme: const AppBarTheme(elevation: 0, color: Colors.black26),
      ),
      themeMode: themeMode,
      home: const TasksScreen(),
      routes: {
        '/addTask': (context) => const AddTaskScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
