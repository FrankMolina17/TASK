# Evidencia — CODELAB 15 (documentación y calidad)

Fecha: 2026-12-09  
Aplicación: TaskFlow (Flutter)  
Documento de entrada: `README.md`

## Objetivo

Dejar el repositorio listo para que otra persona pueda instalar, ejecutar y
comprender TaskFlow leyendo el README, sin instrucciones orales adicionales.

## Lista de verificación

- [x] La app inicia y consulta `GET /todos?userId=2` desde
  `lib/features/tasks/data/task_api_service.dart`.
- [x] La lista muestra las tarjetas y el detalle abre la tarea correcta por
  `/task/:id`.
- [x] Crear, editar y eliminar muestran éxito o el mensaje de `TaskFailure`.
- [x] **Reintentar** vuelve a cargar después de un error de red.
- [x] La búsqueda y el filtro **Solo pendientes** calculan `visibleTasks` sin
  borrar la lista original.
- [x] El nombre de **Configuración** se conserva con `SharedPreferencesAsync`.
- [x] `flutter analyze` y `flutter test` terminan sin fallos.

## Comprobaciones automáticas

Comandos ejecutados desde la raíz de `TASKFLOW`:

```text
flutter pub get   → Got dependencies!
dart format lib test → 0 archivos modificados
flutter analyze   → No issues found!
flutter test      → 23 pruebas aprobadas
git diff --check  → sin errores de espacios
```

Las pruebas usan `test/fake_task_repository.dart` y repositorios en memoria, por
lo que no consultan JSONPlaceholder.

## Documentación del README

El README incluye propósito y usuario, requisitos, instalación, rutas, capas de
la arquitectura, endpoints y campos JSON, limitaciones, comandos de prueba,
capturas e instrucciones de comprobación manual. El punto de entrada para leer el
código es `lib/main.dart`.

## Limitaciones conocidas

JSONPlaceholder no conserva POST, PATCH ni DELETE. La app actualiza su copia en
memoria y la interfaz, pero al recargar la lista reaparecen los datos originales
del usuario 2. La preferencia de nombre sí queda guardada en el dispositivo y no
es una sesión autenticada.
