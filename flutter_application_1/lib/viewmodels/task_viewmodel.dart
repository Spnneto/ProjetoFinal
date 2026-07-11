// lib/viewmodels/task_viewmodel.dart
import 'package:flutter/material.dart';
import '../models/task_models.dart';

class TaskViewModel extends ChangeNotifier {
  final List<TaskModel> _tarefas = [];
  DateTime _dataSelecionada = DateTime.now();

  DateTime get dataSelecionada => _dataSelecionada;

  List<TaskModel> get tarefasFiltradas {
    return _tarefas.where((t) =>
        t.date.year == _dataSelecionada.year &&
        t.date.month == _dataSelecionada.month &&
        t.date.day == _dataSelecionada.day).toList();
  }

  void selecionarData(DateTime data) {
    _dataSelecionada = data;
    notifyListeners();
  }

  void adicionarTarefa(String titulo, DateTime data) {
    final novaTarefa = TaskModel(
      id: DateTime.now().toString(),
      title: titulo,
      date: data,
    );
    _tarefas.add(novaTarefa);
    selecionarData(data);
  }
  void alternarStatusTarefa(String id) {
  final index = _tarefas.indexWhere((t) => t.id == id);
  if (index != -1) {
    _tarefas[index].isCompleted = !_tarefas[index].isCompleted;
    notifyListeners();
  }
 }
}