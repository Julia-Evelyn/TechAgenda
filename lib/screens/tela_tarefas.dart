import 'package:flutter/material.dart';
import 'tela_nova_tarefa.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TelaTarefas extends StatefulWidget {
  const TelaTarefas({super.key});

  @override
  State<TelaTarefas> createState() => _TelaTarefasState();
}

class _TelaTarefasState extends State<TelaTarefas> {
  List<Map<String, dynamic>> minhasTarefas = [];
  String filtroAtual = 'Todas';

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  List<Map<String, dynamic>> get tarefasFiltradas {
    if (filtroAtual == 'Todas') return minhasTarefas;

    if (filtroAtual == 'Urgentes') {
      final limite = DateTime.now().add(const Duration(days: 7));
      return minhasTarefas.where((t) {
        if (t['concluida'] == true || t['dataIso'] == null) return false;
        DateTime prazo = DateTime.parse(t['dataIso']);
        return prazo.isBefore(limite);
      }).toList();
    }

    return minhasTarefas.where((t) => t['disciplina'] == filtroAtual).toList();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tarefasString = prefs.getString('lista_tarefas');
    if (tarefasString != null) {
      setState(
        () => minhasTarefas = List<Map<String, dynamic>>.from(
          jsonDecode(tarefasString),
        ),
      );
    }
  }

  Future<void> _salvarDados() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lista_tarefas', jsonEncode(minhasTarefas));
  }

  void _irParaNovaTarefa() async {
    final novaTarefa = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TelaNovaTarefa()),
    );
    if (novaTarefa != null) {
      setState(() => minhasTarefas.add(novaTarefa));
      _salvarDados();
    }
  }

  void _mudarStatus(Map<String, dynamic> tarefa, bool? valor) {
    setState(() => tarefa['concluida'] = valor!);
    _salvarDados();
  }

  void _deletarTarefa(Map<String, dynamic> tarefa) {
    setState(() => minhasTarefas.remove(tarefa));
    _salvarDados();
  }

  @override
  Widget build(BuildContext context) {
    Set<String> disciplinas = {'Todas', 'Urgentes'};
    for (var t in minhasTarefas) {
      if (t['disciplina'] != null) disciplinas.add(t['disciplina']);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tarefas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: disciplinas.map((filtro) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    label: Text(
                      filtro == 'Urgentes' ? 'Urgentes' : filtro,
                    ),
                    selected: filtroAtual == filtro,
                    selectedColor: Colors.blueAccent.withValues(alpha: 0.3),
                    backgroundColor: const Color(0xFF1C1C1E),
                    onSelected: (bool selecionado) =>
                        setState(() => filtroAtual = filtro),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: tarefasFiltradas.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhuma tarefa neste filtro!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: tarefasFiltradas.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Color(0xFF2C2C2E), height: 1),
                    itemBuilder: (context, index) {
                      final tarefa = tarefasFiltradas[index];

                      final corTema = Color(tarefa['cor'] ?? 0xFF4B79DF);

                      return Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 8,
                          ),
                          iconColor: Colors.blueAccent,
                          collapsedIconColor: Colors.grey,
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: corTema,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${tarefa['prazo']} • ${tarefa['disciplina']}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: corTema == const Color(0xFFF1D86E)
                                        ? Colors.black
                                        : Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                tarefa['titulo'],
                                style: TextStyle(
                                  fontSize: 17,
                                  color: tarefa['concluida']
                                      ? Colors.grey
                                      : Colors.white,
                                  decoration: tarefa['concluida']
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () =>
                                    _mudarStatus(tarefa, !tarefa['concluida']),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: corTema,
                                      width: 2,
                                    ),
                                    color: tarefa['concluida']
                                        ? corTema
                                        : Colors.transparent,
                                  ),
                                  child: tarefa['concluida']
                                      ? const Icon(
                                          Icons.check,
                                          size: 18,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (tarefa['descricao'] != null &&
                                      tarefa['descricao']
                                          .toString()
                                          .isNotEmpty) ...[
                                    Text(
                                      'DESCRIÇÃO:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: corTema,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      tarefa['descricao'],
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  TextButton.icon(
                                    onPressed: () => _deletarTarefa(tarefa),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                    label: const Text(
                                      'Excluir Tarefa',
                                      style: TextStyle(color: Colors.redAccent),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      alignment: Alignment.centerLeft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _irParaNovaTarefa,
        backgroundColor: Colors.blueAccent,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
