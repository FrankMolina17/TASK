import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:taskflow/core/settings_screen.dart';
import 'package:taskflow/core/user_preferences.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('lee el nombre inicial y guarda el valor recortado', () async {
    final preferences = UserPreferences(SharedPreferencesAsync());

    expect(await preferences.readName(), 'Estudiante');

    await preferences.saveName('  Ana  ');

    expect(await preferences.readName(), 'Ana');
  });

  test('el nombre guardado se recupera con una instancia nueva', () async {
    await UserPreferences(SharedPreferencesAsync()).saveName('Carlos');

    final reloaded = UserPreferences(SharedPreferencesAsync());

    expect(await reloaded.readName(), 'Carlos');
  });

  testWidgets('configuración muestra y guarda el nombre', (tester) async {
    final preferences = UserPreferences(SharedPreferencesAsync());

    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(preferences: preferences)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Estudiante'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'María');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Nombre guardado'), findsOneWidget);
    expect(await preferences.readName(), 'María');
  });
}
