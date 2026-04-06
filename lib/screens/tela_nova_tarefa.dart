import 'package:flutter/material.dart';

class TelaNovaTarefa extends StatefulWidget {
  const TelaNovaTarefa({super.key});

  @override
  State<TelaNovaTarefa> createState() => _TelaNovaTarefaState();
}

class _TelaNovaTarefaState extends State<TelaNovaTarefa> {
  final _controladorTitulo = TextEditingController();
  final _controladorDisciplina = TextEditingController();
  final _controladorDescricao = TextEditingController();
  DateTime? _dataEscolhida;

  final List<Color> _paletaApp = [
    const Color(0xFFE9445A),
    const Color(0xFFF08C2B),
    const Color(0xFFF1D86E),
    const Color(0xFF33B657),
    const Color(0xFF3293E3),
    const Color(0xFF4B79DF),
    const Color(0xFFB453C6),
  ];

  late Color _corSelecionada;

  @override
  void initState() {
    super.initState();
    _corSelecionada = _paletaApp[5]; 
  }

  void _escolherData() async {
    DateTime? data = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              onPrimary: Colors.white,
              surface: Color(0xFF1C1C1E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (data != null) setState(() => _dataEscolhida = data);
  }

  void _salvarTarefa() {
    if (_controladorTitulo.text.isNotEmpty &&
        _controladorDisciplina.text.isNotEmpty &&
        _dataEscolhida != null) {
      Navigator.pop(context, {
        'titulo': _controladorTitulo.text,
        'disciplina': _controladorDisciplina.text.toUpperCase(),
        'descricao': _controladorDescricao.text,
        'prazo':
            "${_dataEscolhida!.day.toString().padLeft(2, '0')}/${_dataEscolhida!.month.toString().padLeft(2, '0')}/${_dataEscolhida!.year}",
        'dataIso': _dataEscolhida!.toIso8601String(),
        'cor': _corSelecionada.value,
        'concluida': false,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha o título, a matéria e escolha uma data!'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nova Tarefa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controladorTitulo,
              decoration: InputDecoration(
                labelText: 'Qual é a tarefa?',
                prefixIcon: const Icon(Icons.task_alt),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controladorDisciplina,
              decoration: InputDecoration(
                labelText: 'Matéria (Ex: Física, Matemática)',
                prefixIcon: const Icon(Icons.book),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controladorDescricao,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Descrição (Opcional)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Cor da Tag',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _paletaApp.map((cor) {
                return GestureDetector(
                  onTap: () => setState(() => _corSelecionada = cor),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: cor,
                    child: _corSelecionada == cor
                        ? Icon(
                            Icons.check,
                            color: cor == const Color(0xFFF1D86E)
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade800),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.blueAccent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _dataEscolhida == null
                          ? 'Nenhum prazo definido'
                          : 'Prazo: ${_dataEscolhida!.day.toString().padLeft(2, '0')}/${_dataEscolhida!.month.toString().padLeft(2, '0')}',
                    ),
                  ),
                  TextButton(
                    onPressed: _escolherData,
                    child: const Text(
                      'Escolher',
                      style: TextStyle(color: Colors.blueAccent),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _salvarTarefa,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor:
                    _corSelecionada, 
                foregroundColor: _corSelecionada == const Color(0xFFF1D86E)
                    ? Colors.black
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Salvar Tarefa',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
