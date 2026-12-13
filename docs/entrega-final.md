# Presentación escrita de TaskFlow

## 1. Proyecto

- **Repositorio:** https://github.com/FrankMolina17/TASK
- **APK:** archivo `app-release.apk` (54.1 MB), compilado con `flutter build apk --release`. Se adjunta como archivo en la entrega del aula virtual; la copia local está en `build/app/outputs/flutter-apk/app-release.apk`.
- **SHA-256 del APK:** `730ef549eb023b2fd7e02316d7f2b0ac0070a100fa4bfcde363f011d606c5dfd`.
- **Problema que resuelve:** un estudiante necesita organizar sus entregas académicas y saber con claridad qué actividades siguen pendientes. TaskFlow reúne la lista de tareas, su detalle, la creación, edición y eliminación en una sola aplicación.
- **Usuario objetivo:** estudiante que planifica entregas semanales y consulta sus pendientes desde el teléfono.
- **Historial:** el repositorio muestra **19 commits** del curso, por encima del mínimo de 16.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)

La lista consulta las tareas de la API y muestra título, prioridad y estado, con buscador, filtro de pendientes y acceso a configuración.

![Detalle de una tarea](capturas/02-detalle.png)

El detalle presenta la tarea seleccionada y permite marcarla como completada, editar su título o eliminarla.

![Formulario y validación](capturas/03-formulario.png)

Al pulsar **Guardar** con campos vacíos, el formulario impide continuar y muestra los mensajes de título, descripción y prioridad obligatorios.

![Error recuperable y Reintentar](capturas/04-error.png)

Sin conexión, la lista muestra `Revisa tu conexión a internet.` y el botón **Reintentar**; al recuperar la red, el reintento vuelve a cargar las tareas.

## 3. Cómo funciona

- **Arquitectura:** View → ViewModel → Repository → TaskApiService → API. La vista notifica al `TasksViewModel`, este pide la operación al repositorio y el repositorio usa `TaskApiService` para las peticiones HTTP.
- **API y endpoints:** JSONPlaceholder, `https://jsonplaceholder.typicode.com`, con `userId=2`.
  - `GET /todos?userId=2`: carga la lista.
  - `POST /todos`: crea una tarea con `title`, `completed` y `userId`.
  - `PATCH /todos/:id`: actualiza `title` y `completed`.
  - `DELETE /todos/:id`: elimina la tarea.
- **Flujo comprobado:** se abrió la lista remota, se consultó el detalle de una tarea, se marcó como completada con `PATCH` y se validó el formulario; también se provocó un error sin conexión y se recuperó con **Reintentar**.
- **Pruebas:** `flutter analyze` terminó con **No issues found** y `flutter test` aprobó **27 pruebas** sin consultar la API real.
- **Integración continua:** `.github/workflows/flutter.yml` verifica formato, análisis, pruebas y compilación del APK en cada push a `main`.
- **Limitación conocida:** JSONPlaceholder simula las escrituras. Crear, editar o eliminar actualiza la copia en memoria y la interfaz, pero al recargar la lista reaparecen los datos originales del usuario 2. La preferencia del nombre sí se conserva en el dispositivo con `SharedPreferencesAsync`.

## 4. Instalación del APK

Con un dispositivo Android o emulador activo:

```bash
flutter devices
flutter install --release
```

También se puede instalar directamente el archivo generado:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

El APK release fue compilado e instalado en el emulador Pixel 7 para comprobar la lista, el detalle, el cambio a completada, el formulario y la recuperación después de un error.

Para verificar la integridad del archivo entregado:

```bash
shasum -a 256 build/app/outputs/flutter-apk/app-release.apk
```

El resultado debe coincidir con el SHA-256 indicado en la sección 1.
