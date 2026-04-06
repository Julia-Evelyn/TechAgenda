import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/tela_horario.dart';
import 'screens/tela_tarefas.dart';
import 'screens/tela_radar_tech.dart';

void main() {
  runApp(const MeuAppAcademico());
}

class MeuAppAcademico extends StatelessWidget {
  const MeuAppAcademico({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark, 
        scaffoldBackgroundColor: Colors.black, 
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
          surface: Color(
            0xFF121212,
          ), 
        ),
      ),
      home: const TelaPrincipal(),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int _indiceAtual = 0;

  final List<Widget> _telas = [
    const TelaHorario(), 
    const TelaTarefas(), 
    const TelaRadarTech(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _indiceAtual, children: _telas),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceAtual,
        onTap: (index) => setState(() => _indiceAtual = index),
        backgroundColor: const Color(0xFF1C1C1E), 
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.view_agenda_outlined),
            activeIcon: Icon(Icons.view_agenda),
            label: 'Horário',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            activeIcon: Icon(Icons.check_circle),
            label: 'Tarefas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.memory_outlined),
            activeIcon: Icon(Icons.memory),
            label: 'Notícias',
          ),
        ],
      ),
    );
  }
}
