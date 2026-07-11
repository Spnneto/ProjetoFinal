import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../viewmodels/task_viewmodel.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TaskViewModel viewModel = TaskViewModel();
  late List<DateTime> diasDoMes;

  @override
  void initState() {
    super.initState();
    DateTime hoje = DateTime.now();
    diasDoMes = List.generate(30, (index) => hoje.add(Duration(days: index)));
  }

  String obterDiaSemana(int weekday) {
    const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
    return dias[weekday - 1];
  }

  void _mostrarDialogoNovaTarefa(BuildContext context) {
    final TextEditingController controleTitulo = TextEditingController();
    DateTime dataEscolhida = viewModel.dataSelecionada;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Nova Tarefa', style: AppTypography.heading2),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controleTitulo,
                    decoration: const InputDecoration(labelText: 'O que você precisa fazer?'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Data: ${dataEscolhida.day}/${dataEscolhida.month}/${dataEscolhida.year}',
                        style: AppTypography.bodyText,
                      ),
                      TextButton(
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: dataEscolhida,
                            firstDate: DateTime.now().subtract(const Duration(days: 30)),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setStateDialog(() {
                              dataEscolhida = picked;
                            });
                          }
                        },
                        child: const Text('Alterar'),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (controleTitulo.text.isNotEmpty) {
                      viewModel.adicionarTarefa(controleTitulo.text, dataEscolhida);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Lista de Tarefas',
                style: AppTypography.heading2,
              ),
            ),
            SizedBox(
              height: 80,
              child: AnimatedBuilder(
                animation: viewModel,
                builder: (context, child) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: diasDoMes.length,
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    itemBuilder: (context, index) {
                      DateTime dia = diasDoMes[index];
                      bool isSelected = dia.year == viewModel.dataSelecionada.year &&
                                        dia.month == viewModel.dataSelecionada.month &&
                                        dia.day == viewModel.dataSelecionada.day;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ElevatedButton(
                          onPressed: () => viewModel.selecionarData(dia),
                          style: ElevatedButton.styleFrom(
                            primary: isSelected ? AppColors.backgroundDark : Colors.white,
                            onPrimary: isSelected ? AppColors.backgroundLight : AppColors.backgroundDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(obterDiaSemana(dia.weekday), style: AppTypography.caption.copyWith(color: isSelected ? AppColors.backgroundLight : Colors.grey)),
                              Text('${dia.day}', style: AppTypography.bodyText.copyWith(fontSize: 18, fontWeight: FontWeight.bold, color: isSelected ? AppColors.backgroundLight : AppColors.backgroundDark)),
                            ],
                          ),
                        ),
                      );
                    }
                  );
                }
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: AnimatedBuilder(
                animation: viewModel,
                builder: (context, child) {
                  if (viewModel.tarefasFiltradas.isEmpty) {
                    return Center(
                      child: Text(
                        'Nenhuma tarefa para este dia.', 
                        style: AppTypography.bodyText.copyWith(color: Colors.grey),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: viewModel.tarefasFiltradas.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemBuilder: (context, index) {
                      final tarefa = viewModel.tarefasFiltradas[index];
                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 12.0),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          side: const BorderSide(color: Colors.grey, width: 0.5),
                        ),
                        child: ListTile(
                          leading: IconButton(
                            icon: Icon(
                              tarefa.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                              color: AppColors.backgroundDark,
                              size: 28,
                            ),
                            onPressed: () {
                              viewModel.alternarStatusTarefa(tarefa.id);
                            },
                          ),
                          title: Text(
                            tarefa.title, 
                            style: AppTypography.bodyText.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration: tarefa.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text(
                            '${tarefa.date.day}/${tarefa.date.month}/${tarefa.date.year}',
                            style: AppTypography.caption,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogoNovaTarefa(context),
        backgroundColor: AppColors.backgroundDark,
        foregroundColor: AppColors.backgroundLight,
        child: const Icon(Icons.add),
      ),
    );
  }
}