class NewsModel {
  final int id;
  final String title;
  final String by;
  final int score;
  final String? url;

  NewsModel({
    required this.id,
    required this.title,
    required this.by,
    required this.score,
    this.url,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sem título',
      by: json['by'] ?? 'Autor desconhecido',
      score: json['score'] ?? 0,
      url: json['url'], 
    );
  }
}