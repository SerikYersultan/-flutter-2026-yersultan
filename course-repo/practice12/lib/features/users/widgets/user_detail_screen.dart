import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../auth/auth_model.dart';
import '../user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _open(BuildContext context, Uri uri) async {
    bool opened;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  Future<void> _copyToken(BuildContext context) async {
    final token = await context.read<AuthModel>().readDebugToken();
    if (token == null || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: token));
  }

  @override
  Widget build(BuildContext context) {
    final site = user.website ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _DetailRow(label: 'ID', value: '${user.id}'),
          _DetailRow(label: 'Name', value: user.name),
          _DetailRow(label: 'Username', value: user.username),
          ListTile(
            title: const Text('Email'),
            subtitle: Text(user.email),
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          ListTile(
            title: const Text('Phone'),
            subtitle: Text('${user.phone}\nNormalized: ${user.phoneDigits}'),
            isThreeLine: true,
            onTap: user.phoneDigits.isEmpty
                ? null
                : () => _open(
                    context,
                    Uri(scheme: 'tel', path: user.phoneDigits),
                  ),
          ),
          ListTile(
            title: const Text('Website'),
            subtitle: Text(user.website ?? 'Not provided'),
            onTap: site.isEmpty
                ? null
                : () => _open(context, Uri.parse('https://$site')),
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
          if (kDebugMode)
            TextButton(
              onPressed: () => _copyToken(context),
              child: const Text('Copy token to clipboard'),
            ),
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
