import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../users/users_model.dart';
import '../settings_model.dart';

class CityFilter extends StatelessWidget {
  const CityFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final city = context.watch<SettingsModel>().city;
    final cities = {
      ?city,
      for (final user in context.watch<UsersModel>().items)
        if (user.address.city.isNotEmpty) user.address.city,
    }.toList()..sort();
    return DropdownButtonFormField<String>(
      initialValue: city ?? '',
      decoration: const InputDecoration(labelText: 'City filter'),
      items: [
        const DropdownMenuItem(value: '', child: Text('All cities')),
        for (final name in cities)
          DropdownMenuItem(value: name, child: Text(name)),
      ],
      onChanged: (value) =>
          context.read<SettingsModel>().setCity(value == '' ? null : value),
    );
  }
}
