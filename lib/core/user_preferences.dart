import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias locales no sensibles de TaskFlow.
///
/// No almacena contraseñas ni tokens: solo datos de presentación como el
/// nombre con el que se saluda al estudiante.
class UserPreferences {
  UserPreferences(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _nameKey = 'user_name';
  static const defaultName = 'Estudiante';

  Future<String> readName() async =>
      await _preferences.getString(_nameKey) ?? defaultName;

  Future<void> saveName(String name) async {
    await _preferences.setString(_nameKey, name.trim());
  }
}
