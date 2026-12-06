import 'package:shared_preferences/shared_preferences.dart';

class Prefs {
  static const _kNotif = 'notif_enabled';

  static Future<bool> notifEnabled() async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getBool(_kNotif) ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> setNotifEnabled(bool v) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kNotif, v);
    } catch (_) {}
  }
}
