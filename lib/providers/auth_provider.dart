import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  final SharedPreferences prefs;
  bool _isLoggedIn = false;
  String _username = '';
  int _highScore = 0;

  AuthProvider(this.prefs) {
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _username = prefs.getString('username') ?? '';
    _highScore = prefs.getInt('highScore') ?? 0;
  }

  bool get isLoggedIn => _isLoggedIn;
  String get username => _username;
  int get highScore => _highScore;

  // FITUR BARU: Registrasi Akun dan Simpan ke SharedPreferences
  Future<void> register(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      throw Exception('Username dan Password tidak boleh kosong!');
    }

    // Simpan data dengan key unik berbasis username agar bisa multi-user lokal
    await prefs.setString('reg_username_$username', username);
    await prefs.setString('reg_password_$username', password);
    notifyListeners();
  }

  // UPDATE FITUR: Login dengan mencocokkan data registrasi lokal
  Future<void> login(String username, String password) async {
    final savedUsername = prefs.getString('reg_username_$username');
    final savedPassword = prefs.getString('reg_password_$username');

    // Cek validasi kecocokan data kustom atau akun master bypass
    if (savedUsername == username && savedPassword == password) {
      _isLoggedIn = true;
      _username = username;
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', username);
      notifyListeners();
    } else if (username == 'admin' && password == '12345') {
      // Akun bypass instan untuk mempermudah testing
      _isLoggedIn = true;
      _username = username;
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', username);
      notifyListeners();
    } else {
      throw Exception('Login Gagal. Akun belum terdaftar atau password salah!');
    }
  }

  // FITUR LOGOUT: Menghapus session aktif
  Future<void> logout() async {
    _isLoggedIn = false;
    _username = '';
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('username');
    notifyListeners();
  }

  Future<void> saveScore(int score) async {
    if (score > _highScore) {
      _highScore = score;
      await prefs.setInt('highScore', score);
      notifyListeners();
    }
  }
}
