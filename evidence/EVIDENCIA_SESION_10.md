# Evidencia — CODELAB 10 (POST, PATCH, DELETE)

Fecha: 2026-11-29  
Aplicación: TaskFlow (Flutter Web, `flutter build web --release`)  
Servidor local: `http://127.0.0.1:8099`  
API: `https://jsonplaceholder.typicode.com`

## POST /todos — crear tarea

- **Antes:** `evidence/01-antes-crear.png`. Lista inicial con las tareas de
  `GET /todos?userId=2` y el botón `Nueva tarea`.
- **Acción:** se abre `/new`, se escribe el título `evidenciapost`, la
  descripción `creadaporpost`, se elige prioridad `Alta` y se pulsa `Guardar`.
- **Petición:** `POST /todos` con
  `{"title":"evidenciapost","completed":false,"userId":2}`.
- **Respuesta:** HTTP **201**, id asignado por la API: **201**.
- **Después:** `evidence/02-despues-crear.png`. La lista incluye
  `evidenciapost Prioridad: Alta`. La interfaz mostró `Tarea creada` antes de
  la captura.

## PATCH /todos/201 — editar título

- **Antes:** `evidence/03-antes-editar.png`. Detalle de la tarea 201 con el
  título `evidenciapost`.
- **Acción:** `Editar título` → diálogo → nuevo título `evidenciapatch` →
  `Guardar`. El view model usó `task.copyWith(title: nuevoTitulo)`.
- **Petición:** `PATCH /todos/201` con
  `{"title":"evidenciapatch","completed":false}`.
- **Respuesta:** HTTP **200**.
- **Después:** `evidence/04-despues-editar.png`. El detalle muestra
  `evidenciapatch` y el SnackBar `Tarea actualizada`.

## DELETE /todos/201 — eliminar tarea

- **Antes:** `evidence/05-antes-eliminar.png`. Detalle con `evidenciapatch` y
  el botón `Eliminar tarea`.
- **Acción:** diálogo de confirmación → `Eliminar`. Al confirmar se ejecuta la
  petición y se regresa a la lista; al cancelar no se llama a la API.
- **Petición:** `DELETE /todos/201`.
- **Respuesta:** HTTP **200** con cuerpo `{}`.
- **Después:** `evidence/06-despues-eliminar.png`. La lista ya no contiene
  `evidenciapatch`.

## Persistencia simulada

JSONPlaceholder responde a las tres escrituras, pero **no conserva los
cambios**. Los registros creados, editados o eliminados viven solo en la copia
local de `RemoteTaskRepository`. Al ejecutar de nuevo
`GET /todos?userId=2` reaparecen los datos originales.

## Verificación

- `dart format lib test`: sin cambios pendientes.
- `flutter analyze`: **No issues found**.
- `flutter test`: **12 pruebas superadas** (POST/PATCH/DELETE, errores,
  confirmación y formulario).
