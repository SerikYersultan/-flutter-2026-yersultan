import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

class UsersCache {
  const UsersCache({
    this.directory = getApplicationDocumentsDirectory,
    this.fileName = 'users.json',
  });

  final Future<Directory> Function() directory;
  final String fileName;

  Future<File> _file() async => File('${(await directory()).path}/$fileName');

  Future<void> save(List<User> users) async {
    final file = await _file();
    final staged = File('${file.path}.tmp');
    await staged.writeAsString(
      jsonEncode([for (final user in users) user.toJson()]),
      flush: true,
    );
    await staged.rename(file.path);
  }

  Future<List<User>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final item in json) User.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException catch (error) {
      log('Unreadable users cache', error: error, name: 'users');
      return null;
    } on TypeError catch (error) {
      log('Invalid users cache', error: error, name: 'users');
      return null;
    }
  }
}
