import 'package:shared_preferences/shared_preferences.dart';

class Session {
  static Future<void> save(String token, Map user) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('token', token);
    await p.setString('role', user['role']);
    await p.setString('name', user['name']);
  }

  static Future<String?> token() async =>
      (await SharedPreferences.getInstance()).getString('token');
  static Future<String?> role() async =>
      (await SharedPreferences.getInstance()).getString('role');
  static Future<String?> name() async =>
      (await SharedPreferences.getInstance()).getString('name');
  static Future<void> clear() async =>
      (await SharedPreferences.getInstance()).clear();
}
