import 'package:shared_preferences/shared_preferences.dart';

class GuestWelcomePreferences {
  const GuestWelcomePreferences(this._preferences);

  static const _hiddenKey = 'guest.welcome.hidden';
  final SharedPreferences _preferences;

  bool get isHidden => _preferences.getBool(_hiddenKey) ?? false;

  Future<bool> hide() => _preferences.setBool(_hiddenKey, true);
}
