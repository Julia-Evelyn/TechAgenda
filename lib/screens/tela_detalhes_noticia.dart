import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:translator/translator.dart';
import '../models/news_model.dart';

class TelaDetalhesNoticia extends StatefulWidget {
  final NewsModel noticia;
  final Color corTema;
  final String
  tituloPreTraduzido;

  const TelaDetalhesNoticia({
    super.key,
    required this.noticia,
    required this.corTema,
    required this.tituloPreTraduzido,
  });

  @override
  State<TelaDetalhesNoticia> createState() => _TelaDetalhesNoticiaState();
}

class _TelaDetalhesNoticiaState extends State<TelaDetalhesNoticia> {
  String? resumoArtigo;
  bool carregandoResumo = true;
  final translator = GoogleTranslator();

  @override
  void initState() {
    super.initState();
    _buscarETraduzirResumo();
  }

  Future<void> _buscarETraduzirResumo() async {
    if (widget.noticia.url == null) {
      if (mounted) {
        setState(() {
          resumoArtigo =
              'Este artigo não possui um link externo para gerar resumo.';
          carregandoResumo = false;
        });
      }
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('https://api.microlink.io/?url=${widget.noticia.url}'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        String textoOriginal =
            json['data']['description'] ??
            'O site original não disponibilizou um resumo público.';

        if (textoOriginal !=
            'O site original não disponibilizou um resumo público.') {
          var transSummary = await translator.translate(
            textoOriginal,
            to: 'pt',
          );
          textoOriginal = transSummary.text;
        }

        if (mounted) {
          setState(() {
            resumoArtigo = textoOriginal;
            carregandoResumo = false;
          });
        }
      } else {
        throw Exception();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          resumoArtigo =
              'Não foi possível extrair e traduzir o resumo deste site.';
          carregandoResumo = false;
        });
      }
    }
  }

  Future<void> _abrirLink() async {
    if (widget.noticia.url != null) {
      final Uri url = Uri.parse(widget.noticia.url!);
      if (!await launchUrl(url)) {
        throw Exception('Não foi possível abrir o link: $url');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Visão Geral',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: widget.corTema.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Radar Tech (Traduzido)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.corTema,
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              widget
                  .tituloPreTraduzido,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF1C1C1E),
                  child: Icon(Icons.person, color: widget.corTema),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Publicado por',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      widget.noticia.by,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Text(
              'Resumo do Artigo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade800),
              ),
              child: carregandoResumo
                  ? Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: widget.corTema,
                            strokeWidth: 2,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Traduzindo insights...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    )
                  : Text(
                      resumoArtigo!,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
            ),

            const SizedBox(height: 40),

            if (widget.noticia.url != null)
              ElevatedButton(
                onPressed: _abrirLink,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: widget.corTema,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.open_in_browser),
                    SizedBox(width: 12),
                    Text(
                      'Ler Artigo Completo (Inglês)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            else
              const Center(
                child: Text(
                  'Esta notícia não possui link externo.',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
