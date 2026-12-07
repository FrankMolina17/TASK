# TASKFLOW

Aplicación móvil en Flutter para organizar tareas académicas.

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos
Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

## Estados de la lista remota (Sesión 8)

La lista distingue cuatro estados:

- **Carga**: se muestra un indicador circular mientras se espera la respuesta de la API.
- **Éxito**: se dibuja una tarjeta por cada tarea remota. Se puede actualizar deslizando hacia abajo (pull to refresh) o con el botón de actualizar en la barra.
- **Vacío**: cuando la API responde con una lista vacía (por ejemplo con `userId=9999`), se muestra el mensaje "Todavía no hay tareas para mostrar." y un botón Actualizar.
- **Error**: cuando la petición falla, se muestra un mensaje de dominio y un botón Reintentar que vuelve a consultar sin reiniciar la app.

El botón Reintentar solo aparece después de un error; Actualizar aparece cuando la respuesta fue válida pero no contiene tareas.

TaskFlow consulta tareas de JSONPlaceholder mediante HTTPS:

- URL base: `https://jsonplaceholder.typicode.com`
- Endpoint: `GET /todos`
- Parámetro de filtro: `userId=2` (limita los resultados al usuario 2)
- Campos que llegan del servidor: `id`, `title`, `completed`, `userId`
- Valores que TaskFlow completa por defecto: `description` → `'Sin descripción (API)'`, `priority` → `'Sin prioridad (API)'`
- El campo `completed` del servidor se lee como `isCompleted` del modelo local.
- Marcar una tarea como completada es solo local: el cambio se guarda en la copia en memoria y se pierde al reiniciar la app.

## Formulario de tareas (Sesión 9)

La ruta `/new` abre `TaskFormScreen`, un `StatefulWidget` con un `Form` y un
`GlobalKey<FormState>`. Guardar llama a `validate()` antes de preparar un
`TaskDraft` y devolverlo con `context.pop(draft)`.

Validaciones y mensajes personalizados:

- **Título**: obligatorio y con al menos 3 caracteres.
  - Vacío: `El título no puede estar vacío.`
  - Corto: `Escribe al menos 3 caracteres en el título.`
- **Descripción**: obligatoria y con al menos 5 caracteres.
  - Vacía: `La descripción no puede estar vacía.`
  - Corta: `Agrega al menos 5 caracteres de descripción.`
- **Prioridad**: se debe elegir entre `Alta`, `Media` o `Baja`.
  - Sin elegir: `Selecciona una prioridad.`
- **Fecha de entrega**: opcional, se elige con `showDatePicker`; se puede
  guardar sin fecha y se puede quitar con el botón de limpiar.

Los controladores se liberan en `dispose()`. Guardar devuelve el borrador; la
lista lo envía con POST en la sesión 10 y muestra `Tarea creada`. El botón
Cancelar regresa sin mensaje.

## CRUD con API simulada (Sesión 10)

TaskFlow realiza las tres operaciones de escritura y actualiza la lista solo
después de recibir la respuesta:

- **POST** `/todos`: cuerpo `{'title', 'completed': false, 'userId': 2}`.
  El id lo devuelve JSONPlaceholder; descripción y prioridad se conservan solo
  en la copia local.
- **PATCH** `/todos/:id`: cuerpo `{'title', 'completed'}`. El detalle permite
  editar el título con un diálogo que exige al menos 3 caracteres.
- **DELETE** `/todos/:id`: el detalle pide confirmación antes de borrar; al
  cancelar no se llama a la API.

Los SnackBar de éxito (`Tarea creada`, `Tarea actualizada`) se muestran después
del `await`. Si la operación falla, la vista muestra el mensaje de `TaskFailure`
(conexión, espera agotada o código HTTP) y nunca un éxito.

**Persistencia simulada:** JSONPlaceholder responde como si hubiera escrito,
pero no guarda los cambios. La tarea creada o editada vive en memoria hasta la
siguiente recarga; al volver a consultar `GET /todos?userId=2` reaparecen los
datos originales. Por eso una tarea "eliminada" puede volver a aparecer.

### Evidencia

Informe: `evidence/EVIDENCIA_SESION_10.md`. Capturas antes y después de cada
operación:

- `evidence/01-antes-crear.png` y `evidence/02-despues-crear.png`.
- `evidence/03-antes-editar.png` y `evidence/04-despues-editar.png`.
- `evidence/05-antes-eliminar.png` y `evidence/06-despues-eliminar.png`.

## Manejo de errores (Sesión 11)

`TaskFailure` en `lib/core/task_failure.dart` encapsula mensajes comprensibles
para la vista; los detalles técnicos solo van a `debugPrint`.

`RemoteTaskRepository` traduce `DioException` y `FormatException`:

- `connectionTimeout` / `receiveTimeout` → `El servidor tardó demasiado.`
- `response.statusCode != null` → `La API respondió con HTTP <código>.`
- otra `DioException` → `Revisa tu conexión a internet.`
- `FormatException` → `La API devolvió datos inesperados.`

`TasksViewModel` captura `TaskFailure` al cargar, expone `isSaving` para
deshabilitar acciones mientras hay una escritura en curso y evita envíos
repetidos. La vista muestra el mensaje y permite reintentar la carga.

## Pruebas sin conexión (Sesión 12)

La suite de `flutter test` no consulta JSONPlaceholder: los tests de ViewModel y
widget usan `test/fake_task_repository.dart`, un repositorio en memoria.

- `test/task_model_test.dart`: convierte el JSON remoto al modelo de seis campos.
- `test/tasks_view_model_test.dart`: lista vacía y propagación de un fallo simulado.
- `test/task_widgets_test.dart`: validación del formulario y estado vacío de la lista.
- `test/user_preferences_test.dart`: lectura, guardado y recuperación de preferencias.

## Preferencia de nombre (Sesión 13)

El botón de configuración de la barra de la lista abre `/settings`. Allí se lee y
escribe `user_name` con `SharedPreferencesAsync` mediante
`lib/core/user_preferences.dart`; si no hay valor guardado se usa `Estudiante`.
El nombre se conserva al cerrar y volver a abrir la aplicación.

Esta preferencia es local y no representa una sesión autenticada: no se guardan
contraseñas ni tokens en `shared_preferences`.

### Evidencia

Informe: `evidence/EVIDENCIA_SESION_13.md`. Capturas antes y después de
reiniciar la aplicación:

- `evidence/10-antes-reiniciar.png`.
- `evidence/11-despues-reiniciar.png`.

## Estructura

- `lib/core/task_failure.dart`: excepción de dominio con mensaje para la UI.
- `lib/core/user_preferences.dart`: lectura y escritura del nombre local.
- `lib/core/settings_screen.dart`: pantalla de configuración del nombre.
- `lib/features/tasks/domain/task.dart`: modelo `Task` con `Task.fromJson`.
- `lib/app/taskflow_app.dart`: lista, detalle, formulario y rutas con go_router.
- `lib/features/tasks/presentation/task_form_screen.dart`: formulario y `TaskDraft`.
- `lib/features/tasks/data/task_api_service.dart`: GET, POST, PATCH y DELETE.
- `lib/features/tasks/data/remote_task_repository.dart`: escrituras + copia local + mapeo de errores.
- `lib/features/tasks/presentation/tasks_view_model.dart`: CRUD, `isSaving` y errores de dominio.
- `test/widget_test.dart`: prueba de la pantalla de lista.
- `test/task_form_test.dart`: pruebas de validación y retorno del formulario.
- `test/task_crud_test.dart`: pruebas de POST, PATCH, DELETE, errores y reintento.
- `test/fake_task_repository.dart`: doble en memoria para pruebas sin red.
- `test/user_preferences_test.dart`: persistencia local del nombre mostrado.

## Ejecutar

```bash
flutter pub get
flutter run
```
