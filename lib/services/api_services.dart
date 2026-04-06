import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart'; 
import 'package:flutter/foundation.dart';

class ApiService {
  final String baseUrl = 'https://hacker-news.firebaseio.com/v0';

  Future<List<NewsModel>> fetchTopNews() async {
    List<NewsModel> newsList = [];

    try {
      final responseIds = await http.get(Uri.parse('$baseUrl/topstories.json'));

      if (responseIds.statusCode == 200) {
        List<dynamic> allIds = jsonDecode(responseIds.body);

        List<dynamic> top10Ids = allIds.take(10).toList();

        for (var id in top10Ids) {
          final responseItem = await http.get(Uri.parse('$baseUrl/item/$id.json'));

          if (responseItem.statusCode == 200) {
            Map<String, dynamic> itemJson = jsonDecode(responseItem.body);
            
            if (itemJson['type'] == 'story' && itemJson['deleted'] != true) {
              // Converte o JSON para o nosso NewsModel e adiciona na lista
              newsList.add(NewsModel.fromJson(itemJson));
            }
          }
        }
      } else {
        throw Exception('Falha na comunicação com o servidor: Status ${responseIds.statusCode}');
      }
    } catch (e) {
      debugPrint('Erro ao buscar notícias: $e');
    }

    return newsList;
  }
}