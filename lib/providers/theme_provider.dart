import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._box) : _dark = _box.get('dark', defaultValue: false) ?? false;

  final Box<bool> _box;
  bool _dark;

  bool get isDark => _dark;

  void toggle() {
    _dark = !_dark;
    _box.put('dark', _dark);
    notifyListeners();
  }
}
