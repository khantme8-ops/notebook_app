import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user preferences (theme mode, sort order, editor defaults).
class SettingsProvider extends ChangeNotifier {
  static const String _kTheme = 'settings.themeMode';
  static const String _kSort = 'settings.sortOrder';
  static const String _kGrid = 'settings.gridView';

  ThemeMode _themeMode = ThemeMode.system;
  String _sortOrder = 'updated';
  bool _gridView = false;

  ThemeMode get themeMode => _themeMode;
  String get sortOrder => _sortOrder;
  bool get gridView => _gridView;

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int themeIndex = prefs.getInt(_kTheme) ?? ThemeMode.system.index;
    _themeMode = ThemeMode.values[themeIndex.clamp(0, 2)];
    _sortOrder = prefs.getString(_kSort) ?? 'updated';
    _gridView = prefs.getBool(_kGrid) ?? false;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTheme, mode.index);
  }

  Future<void> setSortOrder(String order) async {
    _sortOrder = order;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSort, order);
  }

  Future<void> setGridView(bool value) async {
    _gridView = value;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kGrid, value);
  }
}
