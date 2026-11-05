import 'package:flutter/material.dart';

import 'api/fake_api.dart';
import 'widgets/empty_view.dart';
import 'widgets/error_view.dart';
import 'widgets/loading_view.dart';
import 'widgets/student_list.dart';

class StudentsFutureScreen extends StatefulWidget {
  const StudentsFutureScreen({super.key, this.api});

  final FakeApi? api;

  @override
  State<StudentsFutureScreen> createState() => _StudentsFutureScreenState();
}

class _StudentsFutureScreenState extends State<StudentsFutureScreen> {
  late final FakeApi _api;
  late Future<List<Student>> _future;
  bool _compact = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? FakeApi();
    _future = _api.fetchStudents();
  }

  // Retry is the one intentional place that creates a replacement Future.
  void _retry() {
    final nextFuture = _api.fetchStudents();
    setState(() {
      _future = nextFuture;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Students — FutureBuilder'),
      actions: [
        Row(
          children: [
            const Text('Compact'),
            Switch(
              key: const ValueKey('compact-switch'),
              value: _compact,
              onChanged: (value) => setState(() => _compact = value),
              activeThumbColor: Colors.teal,
              activeTrackColor: Colors.teal,
            ),
          ],
        ),
      ],
    ),
    body: FutureBuilder<List<Student>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorView(onRetry: _retry);
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        final list = snapshot.data ?? const [];
        if (list.isEmpty) {
          return const EmptyView();
        }
        return StudentList(students: list, compact: _compact);
      },
    ),
  );
}
