
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _accountsKey = 'accounts';
  static const String _loggedInKey = 'loggedInUser';

  static Future<String?> signUp(
    String username,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final accounts = prefs.getStringList(_accountsKey) ?? [];

    if (accounts.contains(username)) {
      return 'Username already exists';
    }

    // Practice only: passwords are not securely stored.
    await prefs.setString('password_$username', password);

    accounts.add(username);
    await prefs.setStringList(_accountsKey, accounts);

    return null;
  }

  static Future<String?> login(
    String username,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final savedPassword =
        prefs.getString('password_$username');

    if (savedPassword == null || savedPassword != password) {
      return 'Wrong username or password';
    }

    await prefs.setString(_loggedInKey, username);
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
  }

  static Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loggedInKey);
  }
}

