import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'collection_model.dart';

class PlannedCount extends StatelessWidget {
  const PlannedCount({super.key});

  @override
  Widget build(BuildContext context) {
    // Only rebuild the count when the number of planned entries changes.
    final count = context.select((CollectionModel model) => model.plannedCount);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text('Planned: $count'),
    );
  }
}
