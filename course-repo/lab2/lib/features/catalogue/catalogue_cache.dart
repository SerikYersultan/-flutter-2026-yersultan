import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'product.dart';

class CatalogueCache {
  const CatalogueCache({this.directory = getApplicationDocumentsDirectory});

  final Future<Directory> Function() directory;

  Future<File> _file() async =>
      File('${(await directory()).path}/catalogue.json');

  Future<void> save(List<Product> items) async {
    try {
      final file = await _file();
      final staged = File('${file.path}.tmp');
      await staged.writeAsString(
        jsonEncode([for (final product in items) product.toJson()]),
        flush: true,
      );
      await staged.rename(file.path);
    } on FileSystemException catch (error) {
      if (kDebugMode) {
        log('Cannot save catalogue', error: error, name: 'catalogue');
      }
    }
  }

  Future<List<Product>?> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final payload = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final item in payload)
          Product.fromJson(item as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      if (kDebugMode) {
        log('Cannot read catalogue', error: error, name: 'catalogue');
      }
      return null;
    }
  }
}
