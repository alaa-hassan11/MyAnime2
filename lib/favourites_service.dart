
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class FavouritesService {
  static Future<String> _getKey() async {
    final username = await AuthService.getLoggedInUser();

    if (username == null) {
      throw Exception('No user is logged in.');
    }

    return 'favourites_$username';
  }

  static Future<List<String>> getIds() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getKey();

    return prefs.getStringList(key) ?? [];
  }

  static Future<bool> isFavourite(String animeId) async {
    final ids = await getIds();
    return ids.contains(animeId);
  }

  static Future<void> toggle(String animeId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getKey();

    final ids = prefs.getStringList(key) ?? [];

    if (ids.contains(animeId)) {
      ids.remove(animeId);
    } else {
      ids.add(animeId);
    }

    await prefs.setStringList(key, ids);
  }

  static Future<void> remove(String animeId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getKey();

    final ids = prefs.getStringList(key) ?? [];
    ids.remove(animeId);

    await prefs.setStringList(key, ids);
  }
}
