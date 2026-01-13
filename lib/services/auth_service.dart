import 'package:shared_preferences/shared_preferences.dart';
import 'package:contact_app/database/database_helper.dart';
import 'package:contact_app/models/user.dart';
import 'package:contact_app/utils/constants.dart';

class AuthService {
  // Login user
  Future<bool> login(String username, String password) async {
    final user = await DatabaseHelper.instance.getUserByUsername(username);

    if (user != null && user.password == password) {
      // Simpan session login
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keyIsLoggedIn, true);
      await prefs.setString(AppConstants.keyUsername, user.username);
      await prefs.setString(AppConstants.keyFullName, user.fullName);
      return true;
    }
    return false;
  }

  // Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Check apakah user sudah login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  // Get username yang sedang login
  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyUsername);
  }

  // Get full name yang sedang login
  Future<String?> getFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyFullName);
  }

  // Register user baru
  Future<bool> register(
      String username, String password, String fullName) async {
    try {
      final user = User(
        username: username,
        password: password,
        fullName: fullName,
      );
      await DatabaseHelper.instance.createUser(user);
      return true;
    } catch (e) {
      return false;
    }
  }
}
