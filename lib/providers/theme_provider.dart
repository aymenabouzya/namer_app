import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/local_store.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._store) {
    _restore();
  }

  final LocalStore _store;
  bool isDark = true;

  Future<void> _restore() async {
    isDark = await _store.readDarkMode();
    notifyListeners();
  }

  void toggle() {
    isDark = !isDark;
    unawaited(_store.writeDarkMode(isDark));
    notifyListeners();
  }
}
