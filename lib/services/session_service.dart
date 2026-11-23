import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class SessionService {
  static const String _keyLoginData = 'loginData';
  static const String _keyCurrentUser = 'currentUser';
  static const String _keySavedAccounts = 'savedAccounts';
  static const String _keyBiometricEnabled = 'biometricEnabled';
  static const String _keyToken = 'authToken';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoginData) ?? false;
  }

  static Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoginData, value);
  }

  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken) ?? '';
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  static Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBiometricEnabled) ?? true;
  }

  static Future<void> setBiometricEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBiometricEnabled, value);
  }

  static Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_keyCurrentUser);
    if (str != null && str.isNotEmpty) {
      try {
        return UserModel.fromJson(jsonDecode(str));
      } catch (_) {}
    }
    return defaultUser;
  }

  static Future<void> saveCurrentUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentUser, jsonEncode(user.toJson()));
    await addSavedAccount(user);
  }

  static Future<List<UserModel>> getSavedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keySavedAccounts);
    if (list == null || list.isEmpty) {
      return [defaultUser, defaultSecondUser];
    }
    try {
      return list.map((e) => UserModel.fromJson(jsonDecode(e))).toList();
    } catch (_) {
      return [defaultUser, defaultSecondUser];
    }
  }

  static Future<void> addSavedAccount(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await getSavedAccounts();
    accounts.removeWhere((e) => e.username == user.username || e.nim == user.nim);
    accounts.insert(0, user);
    final stringList = accounts.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_keySavedAccounts, stringList);
  }

  static Future<void> removeSavedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySavedAccounts);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoginData, false);
    await prefs.remove(_keyToken);
  }

  static final UserModel defaultUser = UserModel(
    id: 1,
    name: "Rafi'i Maulana",
    nim: '124240138',
    prodi: 'Sistem Informasi',
    email: 'rafii.124240138@student.upnyk.ac.id',
    username: 'rafii',
    isVerified: true,
  );

  static final UserModel defaultSecondUser = UserModel(
    id: 2,
    name: 'Juan Titisan',
    nim: '124240147',
    prodi: 'Sistem Informasi',
    email: 'juan.124240147@student.upnyk.ac.id',
    username: 'juan',
    isVerified: true,
  );
}
