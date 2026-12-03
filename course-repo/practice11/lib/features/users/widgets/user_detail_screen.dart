import 'package:flutter/material.dart';

import '../user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _DetailRow(label: 'ID', value: '${user.id}'),
          _DetailRow(label: 'Name', value: user.name),
          _DetailRow(label: 'Username', value: user.username),
          _DetailRow(label: 'Email', value: user.email),
          ListTile(
            title: const Text('Phone'),
            subtitle: Text('${user.phone}\nNormalized: ${user.phoneDigits}'),
            isThreeLine: true,
            onTap: () {}, // Phone actions are introduced in Practice 12.
          ),
          ListTile(
            title: const Text('Website'),
            subtitle: Text(user.website ?? 'Not provided'),
            onTap: () {}, // Website actions are introduced in Practice 12.
          ),
          const Divider(),
          _DetailRow(label: 'Street', value: user.address.street),
          _DetailRow(label: 'Suite', value: user.address.suite),
          _DetailRow(label: 'City', value: user.address.city),
          _DetailRow(label: 'Zip code', value: user.address.zipcode),
          _DetailRow(label: 'Latitude', value: '${user.address.geo.lat}'),
          _DetailRow(label: 'Longitude', value: '${user.address.geo.lng}'),
          const Divider(),
          _DetailRow(label: 'Company', value: user.company.name),
          _DetailRow(label: 'Company phrase', value: user.company.catchPhrase),
          _DetailRow(label: 'Company business', value: user.companyBs),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(label), subtitle: Text(value));
  }
}
