import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isSignedIn = prefs.getBool('isSignedIn') ?? false;
    _username = _isSignedIn ? _decryptUsername(prefs) : '';
    notifyListeners();
  }

  String _decryptUsername(SharedPreferences prefs) {
    final encryptedUsername = prefs.getString('username') ?? '';
    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';
    if (encryptedUsername.isEmpty ||
        keyString.isEmpty ||
        ivString.isEmpty) {
      return '';
    }

    try {
      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      return encrypter.decrypt64(encryptedUsername, iv: iv);
    } catch (_) {
      return '';
    }
  }

  void signIn(String username) {
    _isSignedIn = true;
    _username = username;
    notifyListeners();
  }

  void signOut() {
    _isSignedIn = false;
    _username = '';
    notifyListeners();
  }
}
