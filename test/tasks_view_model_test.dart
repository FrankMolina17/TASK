import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('loadTasks propaga el error cuando getTasks falla', () async {
    final failingRepo = _FailingFakeTaskRepository();
    final model = TasksViewModel(failingRepo);
    await model.loadTasks();
    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, isNotNull);
    expect(model.errorMessage, 'Fallo simulado en getTasks');
  });
}

class _FailingFakeTaskRepository implements TaskRepository {
  @override
  Future<List<Task>> getTasks() async =>
      throw const TaskFailure('Fallo simulado en getTasks');

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async => throw UnimplementedError();

  @override
  Future<void> updateTask(Task task) async => throw UnimplementedError();

  @override
  Future<void> deleteTask(int id) async => throw UnimplementedError();

  @override
  void save(Task task) {}
}
