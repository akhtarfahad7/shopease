import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._box) {
    _load();
  }

  final Box _box;
  final Set<String> _ids = {};

  void _load() {
    final raw = _box.get('favs');
    if (raw is List) {
      for (final id in raw) {
        if (id is String) _ids.add(id);
      }
    }
  }

  bool isFavorite(String productId) => _ids.contains(productId);

  void toggle(String productId) {
    if (_ids.contains(productId)) {
      _ids.remove(productId);
    } else {
      _ids.add(productId);
    }
    _box.put('favs', _ids.toList());
    notifyListeners();
  }
}
