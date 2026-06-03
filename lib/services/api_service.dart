import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class Quote {
  final String text;
  final String author;

  Quote({required this.text, required this.author});

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      text: json['q'] ?? 'Fais de ta vie un rêve, et d\'un rêve, une réalité.',
      author: json['a'] ?? 'Antoine de Saint-Exupéry',
    );
  }
}

class ApiService {
  static final ApiService instance = ApiService._init();
  ApiService._init();

  // Citations de secours en cas d'absence de connexion ou d'erreur CORS
  final List<Quote> _fallbackQuotes = [
    Quote(text: "La meilleure façon de prédire l'avenir est de le créer.", author: "Peter Drucker"),
    Quote(text: "Le succès consiste à aller d'échec en échec sans perdre son enthousiasme.", author: "Winston Churchill"),
    Quote(text: "Crois que tu le peux et tu es déjà à la moitié du chemin.", author: "Theodore Roosevelt"),
    Quote(text: "Il n'est pas nécessaire d'espérer pour entreprendre, ni de réussir pour persévérer.", author: "Guillaume d'Orange"),
    Quote(text: "Ce que vous faites aujourd'hui peut améliorer tous vos lendemains.", author: "Ralph Marston"),
    Quote(text: "La discipline est le pont entre les objectifs et les réalisations.", author: "Jim Rohn"),
    Quote(text: "Rien n'est impossible, seule la volonté de réussir fait défaut.", author: "Alexandre le Grand"),
    Quote(text: "Chaque jour est une nouvelle chance d'apprendre et de progresser.", author: "Anonyme"),
  ];

  Future<Quote> getRandomQuote() async {
    try {
      final response = await http
          .get(Uri.parse('https://zenquotes.io/api/random'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          return Quote.fromJson(data.first);
        }
      }
    } catch (_) {
      // Gère les timeouts, les erreurs de connexion, CORS, etc.
    }
    
    // Retourne une citation locale aléatoire en cas d'erreur
    final random = Random();
    return _fallbackQuotes[random.nextInt(_fallbackQuotes.length)];
  }
}
