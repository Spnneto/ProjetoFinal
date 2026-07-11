// lib/repositories/task_repository.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task_models.dart';

class TaskRepository {
  static const String _storageKey = 'tarefas_salvas';

  Future<void> salvarTarefasLocal(List<TaskModel> tarefas) async {
    final prefs = await SharedPreferences.getInstance();
    final listaJson = tarefas.map((t) => jsonEncode(t)).toList();
    await prefs.setStringList(_storageKey, listaJson);
  }

  Future<List<TaskModel>> buscarTarefasLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final listaJson = prefs.getStringList(_storageKey);
    
    if (listaJson != null) {
      return listaJson.map((t) => TaskModel.fromJson(t)).toList();
    }
    return [];
  }
}