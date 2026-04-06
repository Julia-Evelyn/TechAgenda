import 'package:flutter/material.dart';
import 'dart:math'; 

class TelaNovoHorario extends StatefulWidget {
  const TelaNovoHorario({super.key});

  @override
  State<TelaNovoHorario> createState() => _TelaNovoHorarioState();
}

class _TelaNovoHorarioState extends State<TelaNovoHorario> {
  final _controladorMateria = TextEditingController();
  final _controladorTema = TextEditingController();
  final _controladorHoraInicio = TextEditingController();
  final _controladorHoraFim = TextEditingController();

  String _diaSelecionado = 'Segunda-feira';
  final List<String> _diasDaSemana = [
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
  ];


  final List<Color> _paletaApp = [
    const Color(0xFFE9445A), 
    const Color(0xFFF08C2B), 
    const Color(0xFFF1D86E), 
    const Color(0xFF33B657), 
    const Color(0xFF3293E3), 
    const Color(0xFF4B79DF), 
    const Color(0xFFB453C6), 
  ];

  void _salvar() {
    if (_controladorMateria.text.isNotEmpty &&
        _controladorHoraInicio.text.isNotEmpty) {
      final corAleatoria = _paletaApp[Random().nextInt(_paletaApp.length)];

      Navigator.pop(context, {
        'materia': _controladorMateria.text,
        'tema': _controladorTema.text,
        'hora': '${_controladorHoraInicio.text}\n${_controladorHoraFim.text}',
        'dia': _diaSelecionado,
        'cor': corAleatoria.value, 
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha a matéria e o horário de início!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Adicionar Aula',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _diaSelecionado,
              decoration: const InputDecoration(
                labelText: 'Dia da Semana',
                border: OutlineInputBorder(),
              ),
              items: _diasDaSemana
                  .map((dia) => DropdownMenuItem(value: dia, child: Text(dia)))
                  .toList(),
              onChanged: (val) => setState(() => _diaSelecionado = val!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controladorMateria,
              decoration: const InputDecoration(
                labelText: 'Matéria',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controladorTema,
              decoration: const InputDecoration(
                labelText: 'Professor ou Tema',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controladorHoraInicio,
                    decoration: const InputDecoration(
                      labelText: 'Início (ex: 08:30)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controladorHoraFim,
                    decoration: const InputDecoration(
                      labelText: 'Fim (ex: 09:15)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _salvar,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Salvar Horário',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
