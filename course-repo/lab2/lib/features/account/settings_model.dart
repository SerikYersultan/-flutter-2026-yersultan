import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this.dark,
    required this.query,
    this.avatar,
  });

  final SharedPreferencesAsync _prefs;
  bool dark;
  String query;
  String? avatar;

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setQuery(String value) async {
    query = value.trim();
    notifyListeners();
    await _prefs.setString('defaultQuery', query);
  }

  Future<void> setAvatar(String path) async {
    await _prefs.setString('avatarPath', path);
    avatar = path;
    notifyListeners();
  }
}
