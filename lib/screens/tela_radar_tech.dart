import 'package:flutter/material.dart';
import 'package:translator/translator.dart';
import '../models/news_model.dart';
import '../services/api_services.dart';
import 'tela_detalhes_noticia.dart';

class TelaRadarTech extends StatefulWidget {
  const TelaRadarTech({super.key});

  @override
  State<TelaRadarTech> createState() => _TelaRadarTechState();
}

class _TelaRadarTechState extends State<TelaRadarTech> {
  final ApiService _apiService = ApiService();

  final List<Color> coresCards = [
    const Color(0xFF4B79DF),
    const Color(0xFFB453C6),
    const Color(0xFFE9445A),
    const Color(0xFFF08C2B),
    const Color(0xFF33B657),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Radar Tech',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: FutureBuilder<List<NewsModel>>(
        future: _apiService.fetchTopNews(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.blueAccent),
                  SizedBox(height: 16),
                  Text(
                    'Buscando as novidades...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro: ${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma notícia no momento.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final noticias = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: noticias.length,
            itemBuilder: (context, index) {
              final noticia = noticias[index];
              final corAccent = coresCards[index % coresCards.length];

              return CardNoticiaTraduzido(noticia: noticia, corTema: corAccent);
            },
          );
        },
      ),
    );
  }
}

class CardNoticiaTraduzido extends StatefulWidget {
  final NewsModel noticia;
  final Color corTema;

  const CardNoticiaTraduzido({
    super.key,
    required this.noticia,
    required this.corTema,
  });

  @override
  State<CardNoticiaTraduzido> createState() => _CardNoticiaTraduzidoState();
}

class _CardNoticiaTraduzidoState extends State<CardNoticiaTraduzido> {
  final translator = GoogleTranslator();
  String tituloExibicao = 'Traduzindo...';
  bool traduzido = false;

  @override
  void initState() {
    super.initState();
    _traduzirTitulo();
  }

  Future<void> _traduzirTitulo() async {
    try {
      var trans = await translator.translate(widget.noticia.title, to: 'pt');
      if (mounted) {
        setState(() {
          tituloExibicao = trans.text;
          traduzido = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          tituloExibicao =
              widget.noticia.title; 
          traduzido = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TelaDetalhesNoticia(
                noticia: widget.noticia,
                corTema: widget.corTema,
                tituloPreTraduzido:
                    tituloExibicao,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.corTema.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: widget.corTema.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.whatshot, size: 14, color: widget.corTema),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.noticia.score} pts',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: widget.corTema,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'por ${widget.noticia.by}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              AnimatedOpacity(
                opacity: traduzido ? 1.0 : 0.5,
                duration: const Duration(milliseconds: 300),
                child: Text(
                  tituloExibicao,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Ler artigo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: widget.corTema,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: widget.corTema,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
