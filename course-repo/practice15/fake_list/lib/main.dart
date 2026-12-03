import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() => runApp(const FakeListApp());

enum DemoResult { data, empty, error }

class FakeRepository {
  Future<List<String>> load(DemoResult result) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return switch (result) {
      DemoResult.data => ['Item A', 'Item B'],
      DemoResult.empty => [],
      DemoResult.error => throw StateError('Could not load the list.'),
    };
  }
}

enum ListStatus { loading, error, empty, data }

class ListModel extends ChangeNotifier {
  ListModel(this._repository);

  final FakeRepository _repository;
  ListStatus status = ListStatus.loading;
  List<String> items = const [];

  Future<void> load(DemoResult result) async {
    status = ListStatus.loading;
    notifyListeners();
    try {
      items = await _repository.load(result);
      status = items.isEmpty ? ListStatus.empty : ListStatus.data;
    } on StateError {
      status = ListStatus.error;
    }
    notifyListeners();
  }
}

class FakeListApp extends StatelessWidget {
  const FakeListApp({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) {
      final model = ListModel(FakeRepository());
      unawaited(model.load(DemoResult.data));
      return model;
    },
    child: const MaterialApp(home: FakeListScreen()),
  );
}

class FakeListScreen extends StatelessWidget {
  const FakeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ListModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fake list'),
        actions: [
          PopupMenuButton<DemoResult>(
            enabled: model.status != ListStatus.loading,
            onSelected: (result) => context.read<ListModel>().load(result),
            itemBuilder: (_) => const [
              PopupMenuItem(value: DemoResult.data, child: Text('Load data')),
              PopupMenuItem(value: DemoResult.empty, child: Text('Load empty')),
              PopupMenuItem(
                value: DemoResult.error,
                child: Text('Fail next load'),
              ),
            ],
          ),
        ],
      ),
      body: switch (model.status) {
        ListStatus.loading => const Center(child: CircularProgressIndicator()),
        ListStatus.error => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load the list.'),
              FilledButton(
                onPressed: () =>
                    context.read<ListModel>().load(DemoResult.data),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        ListStatus.empty => const Center(child: Text('No items')),
        ListStatus.data => ListView(
          children: [
            for (final item in model.items) ListTile(title: Text(item)),
          ],
        ),
      },
    );
  }
}
