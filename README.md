# TaskFlow

![Flutter CI](https://github.com/FrankMolina17/TASK/actions/workflows/flutter.yml/badge.svg)

TaskFlow es una aplicación Flutter para que un estudiante organice actividades académicas y distinga cuáles siguen pendientes.

El usuario objetivo es un estudiante que planifica entregas semanales. La app consulta tareas de una API pública, permite crear, editar y eliminar mientras la sesión está abierta, buscar por título, filtrar pendientes y guardar un nombre local.

JSONPlaceholder no guarda los cambios de forma permanente. Crear, editar o eliminar actualiza la copia en memoria y la interfaz; al volver a cargar la lista, la API devuelve otra vez sus datos originales.

La presentación escrita de la entrega final está en [`docs/entrega-final.md`](docs/entrega-final.md), con las capturas en `docs/capturas/` y la forma de entrega del APK.

## Requisitos

- Flutter SDK compatible con Dart `^3.13.7` (el proyecto se desarrolló con Flutter stable y Dart 3.13.7).
- Android SDK con un emulador o un teléfono en modo desarrollador. El mismo comando también puede ejecutarse en otro dispositivo que `flutter devices` muestre.
- Conexión a internet para la lista real. Las pruebas de `flutter test` no la necesitan.

Comprueba el entorno antes de abrir el proyecto:

```bash
flutter doctor
flutter devices
```

## Instalación

Desde la carpeta que contiene `pubspec.yaml`:

```bash
flutter pub get
flutter run
```

Si hay varios dispositivos, Flutter pedirá elegir uno. La app abre la ruta `/` y consulta la API al iniciar.

Rutas declaradas en `lib/app/taskflow_app.dart`:

| Ruta | Pantalla |
| --- | --- |
| `/` | Lista de tareas |
| `/new` | Formulario de nueva tarea |
| `/task/:id` | Detalle de la tarea con ese id |
| `/settings` | Nombre mostrado, guardado en el dispositivo |

Empieza a leer el código en `lib/main.dart`. Ahí se crea `RemoteTaskRepository` y se entrega un único `TasksViewModel` a toda la app.

## Arquitectura

El recorrido de un cambio es: la vista recibe el toque, llama al ViewModel, el ViewModel pide la operación al Repository, el Repository usa `TaskApiService` para HTTP y el ViewModel avisa a las vistas con `notifyListeners()`.

```text
View → ViewModel → Repository → TaskApiService → API
```

| Capa | Archivo | Responsabilidad |
| --- | --- | --- |
| Arranque | `lib/main.dart` | Crea el repositorio remoto y el Provider. |
| App | `lib/app/taskflow_app.dart` | Tema, `MaterialApp.router` y rutas. |
| Tema | `lib/core/app_theme.dart` | `ColorScheme` compartido. |
| Modelo | `lib/features/tasks/domain/task.dart` | `Task`, `copyWith` y `Task.fromJson`. |
| Contrato | `lib/features/tasks/data/task_repository.dart` | Operaciones que la UI puede pedir. |
| Servicio | `lib/features/tasks/data/task_api_service.dart` | URL, Dio y JSON de la API. |
| Repositorio | `lib/features/tasks/data/remote_task_repository.dart` | Traduce errores y conserva la copia en memoria. |
| ViewModel | `lib/features/tasks/presentation/tasks_view_model.dart` | Carga, CRUD, búsqueda y filtro. |
| Vistas | `lib/features/tasks/presentation/` | Lista, detalle, formulario y controles de búsqueda. |
| Preferencias | `lib/core/user_preferences.dart` y `lib/core/settings_screen.dart` | Nombre local. No es una sesión autenticada. |
| Errores | `lib/core/task_failure.dart` | Mensaje que puede mostrarse en pantalla. |

`lib/features/tasks/data/local_task_repository.dart` implementa el mismo contrato con datos en memoria. La app en ejecución no lo usa; las pruebas sí pueden usar un fake equivalente.

## API y limitaciones

- URL base: `https://jsonplaceholder.typicode.com`
- Usuario fijo de las peticiones: `userId=2`, definido en `TaskApiService.userId`.
- Tiempo máximo de conexión y de respuesta: 10 segundos.

| Acción en la app | Petición | Cuerpo que se envía |
| --- | --- | --- |
| Abrir o actualizar la lista | `GET /todos?userId=2` | — |
| Guardar el formulario | `POST /todos` | `title`, `completed: false`, `userId` |
| Editar título o marcar completada | `PATCH /todos/:id` | `title`, `completed` |
| Confirmar eliminación | `DELETE /todos/:id` | — |

JSON que llega en cada todo: `id`, `title`, `completed`, `userId`. TaskFlow lo convierte así:

- `completed` se lee como `isCompleted`.
- Si no vienen `description` ni `priority`, el modelo usa `Sin descripción (API)` y `Sin prioridad (API)`.
- Al crear, la descripción y la prioridad elegidas en el formulario se conservan solo en la copia local. La API no las almacena.

Limitaciones que hay que tener en cuenta:

- JSONPlaceholder responde como si hubiera escrito, pero no persiste POST, PATCH ni DELETE. Un pull to refresh o un reinicio vuelve a mostrar los todos originales del usuario 2.
- El nombre de `Configuración` sí se conserva en el dispositivo con `SharedPreferencesAsync`, clave `user_name`. Si no hay valor, se muestra `Estudiante`. No se guardan contraseñas ni tokens.
- La búsqueda y el filtro **Solo pendientes** no borran datos ni vuelven a llamar a la API. Calculan `visibleTasks` desde la lista ya cargada. **Limpiar filtros** recupera esa lista.
- Un id de ruta que no existe muestra `No se encontró esta tarea.` en lugar de cerrar la app.
- Sin red, la lista muestra `Revisa tu conexión a internet.` y el botón **Reintentar**. Un código HTTP se muestra como `La API respondió con HTTP <código>.` Una espera agotada muestra `El servidor tardó demasiado.`

## Pruebas

Desde la raíz del proyecto:

```bash
dart format lib test
flutter analyze
flutter test
```

`flutter test` no consulta JSONPlaceholder. Usa `test/fake_task_repository.dart` y repositorios en memoria.

| Archivo | Qué comprueba |
| --- | --- |
| `test/task_model_test.dart` | Conversión del JSON remoto al modelo de seis campos. |
| `test/tasks_view_model_test.dart` | Lista vacía, error simulado, filtros y cambio de estado con PATCH. |
| `test/task_widgets_test.dart` | Validación del título y estado vacío de la lista. |
| `test/task_form_test.dart` | Título, descripción, prioridad y fecha opcional. |
| `test/task_crud_test.dart` | Crear, editar, completar, eliminar, error y reintento. |
| `test/user_preferences_test.dart` | Lectura y guardado del nombre. |
| `test/widget_test.dart` | Lista local y navegación al detalle. |

Resultado de la última comprobación (2026-12-13):

- `dart format lib test`: 0 archivos modificados.
- `flutter analyze`: **No issues found**.
- `flutter test`: **27 pruebas aprobadas**.
- `git diff --check`: sin errores de espacios.

El flujo de integración continua está en `.github/workflows/flutter.yml`: en cada
push a `main` verifica formato, análisis, pruebas y compila el APK release como
artefacto descargable.

## Capturas

Las imágenes están en `evidence/`. Muestran la app conectada a JSONPlaceholder; los cambios de esas capturas no quedaron guardados en el servidor.

| Flujo | Archivos |
| --- | --- |
| Lista antes y después de crear | `evidence/01-antes-crear.png`, `evidence/02-despues-crear.png` |
| Detalle antes y después de editar | `evidence/03-antes-editar.png`, `evidence/04-despues-editar.png` |
| Detalle antes y después de eliminar | `evidence/05-antes-eliminar.png`, `evidence/06-despues-eliminar.png` |
| Error de conexión, HTTP y recuperación | `evidence/07-sin-conexion.png`, `evidence/08-http-404.png`, `evidence/09-recuperacion.png` |
| Nombre local antes y después de reiniciar | `evidence/10-antes-reiniciar.png`, `evidence/11-despues-reiniciar.png` |

Informes de esas sesiones: `evidence/EVIDENCIA_SESION_10.md`,
`evidence/EVIDENCIA_SESION_13.md` y el informe de entrega
`evidence/EVIDENCIA_SESION_15.md`.

## Comprobación manual

Con la app en ejecución y red disponible:

1. La lista consulta `GET /todos?userId=2` al iniciar.
2. Tocar una tarjeta abre el detalle de esa tarea.
3. Crear, editar y eliminar muestran `Tarea creada`, `Tarea actualizada` o regresan a la lista; un fallo muestra el mensaje de `TaskFailure` y no un éxito.
4. Tras un error de carga, **Reintentar** vuelve a consultar sin reiniciar la app.
5. Buscar por título, activar **Solo pendientes** y pulsar **Limpiar filtros** recupera las tareas ya cargadas.
6. En **Configuración**, un nombre guardado sigue ahí al cerrar y abrir la app.

## Alcance funcional

### Historias de usuario

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer. La lista muestra título, prioridad y estado.
2. Como estudiante, quiero abrir una tarea para leer su descripción. Al tocar una tarjeta se abre `/task/:id`.
3. Como estudiante, quiero crear una tarea para registrar un pendiente. El formulario solo vuelve a la lista si título, descripción y prioridad son válidos.
4. Como estudiante, quiero editar una tarea para corregir su título. El cambio aparece en la sesión actual.
5. Como estudiante, quiero eliminar una tarea. Después de confirmar, desaparece de la lista en memoria.

### Modelo

`Task`: `id` (entero), `title`, `description`, `priority` (`Alta`, `Media`, `Baja` o el valor por defecto de la API), `isCompleted` y `userId`.

### Formulario

`/new` usa `TaskFormScreen`. Guardar llama a `validate()` y devuelve un `TaskDraft` con `context.pop`. Cancelar regresa sin mensaje.

- Título vacío: `El título no puede estar vacío.`
- Título de menos de 3 caracteres: `Escribe al menos 3 caracteres en el título.`
- Descripción vacía: `La descripción no puede estar vacía.`
- Descripción de menos de 5 caracteres: `Agrega al menos 5 caracteres de descripción.`
- Prioridad sin elegir: `Selecciona una prioridad.`
- La fecha de `showDatePicker` es opcional y no se envía a la API.

### Estados de la lista

- **Carga:** indicador circular.
- **Éxito:** una tarjeta por cada tarea visible. Se puede actualizar con pull to refresh o con el botón **Actualizar tareas**.
- **Vacío remoto:** `Todavía no hay tareas para mostrar.` y el botón **Actualizar**.
- **Sin coincidencias de filtro:** `No hay resultados para estos filtros.`
- **Error:** mensaje de `TaskFailure` y **Reintentar**.

### Búsqueda

`TaskSearchControls` escribe en `TasksViewModel.query` y `onlyPending`. La comparación del título ignora mayúsculas. El estado de cada tarjeta también va en texto (`Pendiente` o `Completada`), no solo en el color del icono. Los botones de solo icono tienen `tooltip`.

### Errores de red

`RemoteTaskRepository` traduce `DioException` y `FormatException`:

- tiempo de espera agotado: `El servidor tardó demasiado.`
- respuesta con código HTTP: `La API respondió con HTTP <código>.`
- otra falla de Dio: `Revisa tu conexión a internet.`
- JSON inesperado: `La API devolvió datos inesperados.`

`TasksViewModel.isSaving` deshabilita acciones mientras hay una escritura en curso.
