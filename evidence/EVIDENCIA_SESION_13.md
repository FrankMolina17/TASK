# Evidencia — CODELAB 13 (preferencia de usuario)

Fecha: 2026-12-07  
Aplicación: TaskFlow (Flutter)  
Preferencia: `user_name` con `SharedPreferencesAsync`  
Pantalla: `/settings` (`Configuración`)

## Objetivo

Comprobar que TaskFlow conserva el nombre mostrado después de cerrar por
completo la aplicación y volver a abrirla. No se trata de una sesión
autenticada: es una preferencia local y no sensible.

## Capturas

- **Antes de reiniciar:** `evidence/10-antes-reiniciar.png`. La pantalla
  `Configuración` muestra el nombre escrito y guardado con el botón `Guardar`.
- **Después de reiniciar:** `evidence/11-despues-reiniciar.png`. Tras cerrar y
  volver a abrir la app, `Configuración` recupera el mismo nombre desde
  `SharedPreferencesAsync`.

## Flujo comprobado

1. Abrir la lista de tareas y pulsar el icono de configuración.
2. Escribir un nombre y pulsar `Guardar`; aparece `Nombre guardado`.
3. Cerrar completamente la aplicación (no solo Hot Reload).
4. Volver a abrirla y entrar en `Configuración`.
5. El campo muestra el nombre guardado, no el valor inicial `Estudiante`.

## Verificación

- `dart format lib test`: sin cambios pendientes.
- `flutter analyze`: **No issues found**.
- `flutter test`: **22 pruebas superadas**, incluidas las tres de
  `test/user_preferences_test.dart`.

## Nota de seguridad

La preferencia se guarda en `shared_preferences` porque no es sensible. No se
almacenan contraseñas ni tokens de autenticación en este espacio.
