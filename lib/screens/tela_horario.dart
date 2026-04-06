import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'tela_novo_horario.dart';

class TelaHorario extends StatefulWidget {
  const TelaHorario({super.key});

  @override
  State<TelaHorario> createState() => _TelaHorarioState();
}

class _TelaHorarioState extends State<TelaHorario> {
  List<Map<String, dynamic>> todosHorarios = [];
  String diaFiltro = 'Segunda-feira';

  @override
  void initState() {
    super.initState();
    _carregarHorarios();
  }

  Future<void> _carregarHorarios() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('meus_horarios');
    if (data != null) {
      setState(
        () => todosHorarios = List<Map<String, dynamic>>.from(jsonDecode(data)),
      );
    }
  }

  Future<void> _salvarHorarios() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('meus_horarios', jsonEncode(todosHorarios));
  }

  void _irParaNovoHorario() async {
    final novo = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TelaNovoHorario()),
    );
    if (novo != null) {
      setState(() => todosHorarios.add(novo));
      _salvarHorarios();
    }
  }

  @override
  Widget build(BuildContext context) {
    final aulasDoDia = todosHorarios
        .where((h) => h['dia'] == diaFiltro)
        .toList();
    final dias = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Horários',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.blueAccent),
            onPressed: _irParaNovoHorario,
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: dias
                  .map(
                    (dia) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(dia),
                        selected: diaFiltro == dia,
                        onSelected: (val) => setState(() => diaFiltro = dia),
                        selectedColor: Colors.blueAccent.withValues(alpha: 0.3),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          Expanded(
            child: aulasDoDia.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhuma aula cadastrada para este dia.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: aulasDoDia.length,
                    itemBuilder: (context, index) {
                      final aula = aulasDoDia[index];

                      final cor = Color(aula['cor'] ?? 0xFF4B79DF);
                      final corTexto = cor == const Color(0xFFF1D86E)
                          ? Colors.black
                          : Colors.white;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: corTexto,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Text(
                              aula['hora'],
                              style: TextStyle(fontSize: 13, color: corTexto),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    aula['materia'],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: corTexto,
                                    ),
                                  ),
                                  Text(
                                    aula['tema'] ?? '',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: corTexto,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: corTexto.withValues(alpha: 0.6),
                              ),
                              onPressed: () {
                                setState(() => todosHorarios.remove(aula));
                                _salvarHorarios();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
