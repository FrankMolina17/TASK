import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

class FailingTaskRepository implements TaskRepository {
  FailingTaskRepository({this.failure = const TaskFailure('Fallo de prueba')});

  final TaskFailure failure;

  @override
  Future<List<Task>> getTasks() async => const [
    Task(
      id: 99,
      title: 'Tarea remota',
      description: 'Descripción',
      priority: 'Media',
      isCompleted: false,
      userId: 2,
    ),
  ];

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async => throw failure;

  @override
  Future<void> updateTask(Task task) async => throw failure;

  @override
  Future<void> deleteTask(int id) async => throw failure;

  @override
  void save(Task task) {}
}

Future<void> _pumpApp(
  WidgetTester tester,
  TaskRepository repository, {
  bool loadTasks = true,
}) async {
  final viewModel = TasksViewModel(repository);
  await tester.pumpWidget(
    ChangeNotifierProvider<TasksViewModel>.value(
      value: viewModel,
      child: TaskFlowApp(router: createAppRouter()),
    ),
  );
  if (loadTasks) await viewModel.loadTasks();
  await tester.pumpAndSettle();
}

Future<void> _advanceAfterAction(WidgetTester tester) async {
  await tester.pump();
  await tester.pumpAndSettle();
}

Future<void> _openForm(WidgetTester tester) async {
  await tester.tap(find.text('Nueva tarea'));
  await tester.pumpAndSettle();
}

Future<void> _fillForm(WidgetTester tester, String title) async {
  await tester.enterText(find.byType(TextFormField).at(0), title);
  await tester.enterText(
    find.byType(TextFormField).at(1),
    'Descripción válida',
  );
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Alta').last);
  await tester.pumpAndSettle();
}

Future<void> _submitForm(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Guardar'));
  await tester.pump();
  await tester.tap(find.text('Guardar'));
  await _advanceAfterAction(tester);
}

void main() {
  test('LocalTaskRepository aplica create, update y delete', () async {
    final repository = LocalTaskRepository();
    expect((await repository.getTasks()).length, 5);

    final created = await repository.createTask('Nueva', 'Desc', 'Baja');
    expect(created.id, 6);
    expect((await repository.getTasks()).length, 6);

    await repository.updateTask(created.copyWith(title: 'Editada'));
    expect((await repository.getTasks()).last.title, 'Editada');

    await repository.deleteTask(created.id);
    expect((await repository.getTasks()).length, 5);
  });

  testWidgets('POST exitoso muestra éxito y agrega la tarea', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, LocalTaskRepository());
    await _openForm(tester);
    await _fillForm(tester, 'Tarea creada por POST');
    await _submitForm(tester);

    expect(find.text('Tarea creada'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Tarea creada por POST'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Tarea creada por POST'), findsOneWidget);
  });

  testWidgets('POST fallido no muestra mensaje de éxito', (
    WidgetTester tester,
  ) async {
    await _pumpApp(
      tester,
      FailingTaskRepository(
        failure: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );
    await _openForm(tester);
    await _fillForm(tester, 'Tarea que falla');
    await _submitForm(tester);

    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Tarea creada'), findsNothing);
    expect(find.text('Tarea que falla'), findsNothing);
  });

  testWidgets('PATCH actualiza el título tras la respuesta', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, LocalTaskRepository());
    await tester.tap(find.text('Personalizar la bienvenida de TaskFlow'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Editar título'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Título editado por PATCH');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await _advanceAfterAction(tester);

    expect(find.text('Tarea actualizada'), findsOneWidget);
    expect(find.text('Título editado por PATCH'), findsOneWidget);
  });

  testWidgets('marcar completada actualiza el detalle y el repositorio', (
    WidgetTester tester,
  ) async {
    final repository = FakeTaskRepository([
      const Task(
        id: 1,
        title: 'Tarea pendiente',
        description: 'Descripción',
        priority: 'Media',
        isCompleted: false,
        userId: 1,
      ),
    ]);
    await _pumpApp(tester, repository);
    await tester.tap(find.text('Tarea pendiente'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Marcar como completada'),
    );
    await _advanceAfterAction(tester);

    expect(find.text('Estado: completada'), findsOneWidget);
    expect(repository.items.single.isCompleted, isTrue);
  });

  testWidgets('un fallo al completar muestra el error y conserva el estado', (
    WidgetTester tester,
  ) async {
    await _pumpApp(
      tester,
      FailingTaskRepository(
        failure: const TaskFailure('No se pudo actualizar la tarea.'),
      ),
    );
    await tester.tap(find.text('Tarea remota'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Marcar como completada'),
    );
    await _advanceAfterAction(tester);

    expect(find.text('No se pudo actualizar la tarea.'), findsOneWidget);
    expect(find.text('Estado: pendiente'), findsOneWidget);
  });

  testWidgets('Cancelar el diálogo de DELETE conserva la tarea', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, LocalTaskRepository());
    await tester.tap(find.text('Personalizar la bienvenida de TaskFlow'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Eliminar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle de tarea'), findsOneWidget);
    expect(find.text('Personalizar la bienvenida de TaskFlow'), findsOneWidget);
  });

  testWidgets('DELETE confirmado vuelve a la lista sin la tarea', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, LocalTaskRepository());
    await tester.tap(find.text('Personalizar la bienvenida de TaskFlow'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Eliminar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.text('Personalizar la bienvenida de TaskFlow'), findsNothing);
  });

  testWidgets('loadTasks muestra error de conexión y reintenta con éxito', (
    WidgetTester tester,
  ) async {
    final repo = FlakyGetTasksRepository();
    appRouter.go('/');
    final viewModel = TasksViewModel(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: viewModel,
        child: TaskFlowApp(router: createAppRouter()),
      ),
    );
    await viewModel.loadTasks();
    await tester.pumpAndSettle();

    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Revisa tu conexión a internet.'), findsNothing);
    expect(find.text('Tarea remota'), findsOneWidget);
  });

  testWidgets('loadTasks distingue respuesta HTTP del servidor', (
    WidgetTester tester,
  ) async {
    final repo = FailingGetTasksRepository(
      const TaskFailure('La API respondió con HTTP 404.'),
    );
    await _pumpApp(tester, repo, loadTasks: false);
    await contextlessLoad(tester, repo);
  });
}

class FlakyGetTasksRepository implements TaskRepository {
  bool shouldFail = true;

  @override
  Future<List<Task>> getTasks() async {
    if (shouldFail) {
      throw const TaskFailure('Revisa tu conexión a internet.');
    }
    return const [
      Task(
        id: 99,
        title: 'Tarea remota',
        description: 'Descripción',
        priority: 'Media',
        isCompleted: false,
        userId: 2,
      ),
    ];
  }

  @override
  Future<Task> createTask(String t, String d, String p) async =>
      throw UnimplementedError();
  @override
  Future<void> updateTask(Task task) async => throw UnimplementedError();
  @override
  Future<void> deleteTask(int id) async => throw UnimplementedError();
  @override
  void save(Task task) {}
}

class FailingGetTasksRepository implements TaskRepository {
  FailingGetTasksRepository(this.failure);
  final TaskFailure failure;

  @override
  Future<List<Task>> getTasks() async => throw failure;

  @override
  Future<Task> createTask(String t, String d, String p) async =>
      throw UnimplementedError();
  @override
  Future<void> updateTask(Task task) async => throw UnimplementedError();
  @override
  Future<void> deleteTask(int id) async => throw UnimplementedError();
  @override
  void save(Task task) {}
}

Future<void> contextlessLoad(WidgetTester tester, TaskRepository repo) async {
  final viewModel = TasksViewModel(repo);
  await tester.pumpWidget(
    ChangeNotifierProvider<TasksViewModel>.value(
      value: viewModel,
      child: TaskFlowApp(router: createAppRouter()),
    ),
  );
  await viewModel.loadTasks();
  await tester.pumpAndSettle();
  expect(find.text('La API respondió con HTTP 404.'), findsOneWidget);
  expect(find.text('Reintentar'), findsOneWidget);
}
