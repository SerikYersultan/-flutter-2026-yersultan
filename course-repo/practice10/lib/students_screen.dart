import 'package:flutter/material.dart';

import 'api/fake_api.dart';
import 'widgets/empty_view.dart';
import 'widgets/error_view.dart';
import 'widgets/loading_view.dart';
import 'widgets/student_list.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key, this.empty = false, this.api});

  final bool empty;
  final FakeApi? api;

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student>? _students;
  Object? _error;
  late final FakeApi _api;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? FakeApi(empty: widget.empty);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _students = null;
      _error = null;
    });
    try {
      final list = await _api.fetchStudents();
      if (!mounted) return;
      setState(() => _students = list);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  Future<void> _save() async {
    if (_saving || _students == null) return;
    setState(() => _saving = true);
    try {
      await _api.save(_students!.length);
      if (!mounted) return;
      Navigator.pop(context);
    } on StateError catch (error) {
      if (!mounted) return;
      final message = error.message;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message.toString())));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Widget _buildContent() {
    if (_error != null) {
      return ErrorView(onRetry: _load);
    }
    if (_students == null) {
      return const LoadingView();
    }
    if (_students!.isEmpty) {
      return const EmptyView();
    }
    return StudentList(students: _students!);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Students — by hand'),
      actions: [
        IconButton(
          tooltip: 'Reload students',
          onPressed: _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: _buildContent(),
    floatingActionButton: _students == null || _error != null
        ? null
        : FloatingActionButton(
            key: const ValueKey('save-button'),
            tooltip: 'Save and return',
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
          ),
  );
}
