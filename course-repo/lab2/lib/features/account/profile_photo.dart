import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'settings_model.dart';

class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key});

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  bool _busy = false;
  int _photoRevision = 0;

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _allowCamera() async {
    final status = await Permission.camera.request();
    if (!mounted) return false;
    switch (status) {
      case PermissionStatus.granted:
        return true;
      case PermissionStatus.permanentlyDenied:
        final open = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Camera access is blocked'),
            content: const Text(
              'Allow camera access in app settings to take a photo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        );
        if (open == true && mounted) {
          final opened = await openAppSettings();
          if (!opened && mounted) _message('Could not open app settings.');
        }
      case PermissionStatus.denied:
        _message('Camera access was denied. You can still choose a photo.');
      case PermissionStatus.restricted:
        _message('Camera access is restricted on this device.');
      case PermissionStatus.limited || PermissionStatus.provisional:
        _message('Full camera access is required to take a photo.');
    }
    return false;
  }

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    if (source == ImageSource.camera &&
        !Platform.isAndroid &&
        !Platform.isIOS) {
      _message('Camera capture is available on Android and iOS.');
      return;
    }
    final settings = context.read<SettingsModel>();
    setState(() => _busy = true);
    try {
      if (source == ImageSource.camera && !await _allowCamera()) return;
      if (!mounted) return;
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (photo == null || !mounted) return;
      final dir = await getApplicationDocumentsDirectory();
      if (!mounted) return;
      final file = File('${dir.path}/avatar.jpg');
      await photo.saveTo(file.path);
      await FileImage(file).evict();
      if (!mounted) return;
      await settings.setAvatar(file.path);
      _photoRevision++;
    } on PlatformException {
      if (mounted) _message('Could not choose a photo.');
    } on FileSystemException {
      if (mounted) _message('Could not save the photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.select((SettingsModel settings) => settings.avatar);
    return Column(
      children: [
        CircleAvatar(
          key: ValueKey(_photoRevision),
          radius: 48,
          foregroundImage: path == null ? null : FileImage(File(path)),
          child: const Text('S'),
        ),
        FilledButton(
          onPressed: _busy ? null : () => _pick(ImageSource.gallery),
          child: const Text('Choose photo'),
        ),
        OutlinedButton(
          onPressed: _busy ? null : () => _pick(ImageSource.camera),
          child: const Text('Take photo'),
        ),
        if (_busy) const LinearProgressIndicator(),
      ],
    );
  }
}
