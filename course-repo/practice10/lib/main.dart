import 'package:flutter/material.dart';

import 'countdown_screen.dart';
import 'students_future_screen.dart';
import 'students_screen.dart';

void main() {
  runApp(const StudentsAsyncApp());
}

class StudentsAsyncApp extends StatelessWidget {
  const StudentsAsyncApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Students Async',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      useMaterial3: true,
    ),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Students Async')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              key: const ValueKey('by-hand'),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(builder: (_) => const StudentsScreen()),
              ),
              icon: const Icon(Icons.sync),
              label: const Text('By hand'),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              key: const ValueKey('future-builder'),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const StudentsFutureScreen(),
                ),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('FutureBuilder'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('countdown'),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const CountdownScreen(),
                ),
              ),
              icon: const Icon(Icons.hourglass_bottom),
              label: const Text('Countdown'),
            ),
          ],
        ),
      ),
    ),
  );
}
