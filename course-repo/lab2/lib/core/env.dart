import 'package:flutter/foundation.dart';

abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'dummyjson.com',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const collectionHost = String.fromEnvironment(
    'COLLECTION_HOST',
    defaultValue: kDebugMode ? '127.0.0.1:3000' : '',
  );

  static const collectionPath = String.fromEnvironment(
    'COLLECTION_PATH',
    defaultValue: '/entries',
  );

  static bool get localCollection =>
      kDebugMode &&
      (collectionHost == '127.0.0.1:3000' || collectionHost == '10.0.2.2:3000');
}
