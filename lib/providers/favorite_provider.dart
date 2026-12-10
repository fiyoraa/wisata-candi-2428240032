import 'package:flutter/foundation.dart';
import 'package:proyek_candiii/data/candi_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favorites = {};

  int get count => _favorites.length;

  bool isFavorite(String name) => _favorites.contains(name);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _favorites
      ..clear()
      ..addAll(
        candiList
            .map((candi) => candi.name)
            .where((name) => prefs.getBool('favorite_$name') ?? false),
      );
    notifyListeners();
  }

  Future<void> toggle(String name) async {
    final isFav = !_favorites.contains(name);
    isFav ? _favorites.add(name) : _favorites.remove(name);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('favorite_$name', isFav);
  }

  Future<void> clearAll() async {
    _favorites.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    for (final name in candiList.map((candi) => candi.name)) {
      await prefs.remove('favorite_$name');
    }
  }
}
