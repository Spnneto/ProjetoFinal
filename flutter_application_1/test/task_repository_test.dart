import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/models/task_models.dart';
import 'package:flutter_application_1/repositories/task_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('salva e recupera tarefas locais', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = TaskRepository();

    final tarefa = TaskModel(
      id: '1',
      title: 'Estudar Flutter',
      date: DateTime(2026, 7, 11),
      isCompleted: false,
    );

    await repository.salvarTarefasLocal([tarefa]);
    final tarefas = await repository.buscarTarefasLocal();

    expect(tarefas.length, 1);
    expect(tarefas.first.id, '1');
    expect(tarefas.first.title, 'Estudar Flutter');
    expect(tarefas.first.isCompleted, isFalse);
  });
}
