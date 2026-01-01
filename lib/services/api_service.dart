import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class ApiService {
  // TODO: Replace with user's API key
  static const String _baseUrl = 'https://gnews.io/api/v4';
  static const String _apiKey = '34c2543465d0571a18265cab6a653c8b'; 

  Future<List<NewsArticle>> fetchTopHeadlines({int page = 1}) async {
    // category=general, lang=ta (Tamil), country=in (India)
    final url = Uri.parse('$_baseUrl/top-headlines?category=general&lang=ta&country=in&page=$page&apikey=$_apiKey');
    
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> articles = data['articles'];
        return articles.map((json) => NewsArticle.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load news');
      }
    } catch (e) {
      throw Exception('Error fetching news: $e');
    }
  }

  Future<List<NewsArticle>> fetchNewsByCategory(String category, {int page = 1}) async {
    // Category mapping: politics -> nation, sports -> sports, etc.
    // GNews Categories: general, world, nation, business, technology, entertainment, sports, science, health
    
    String gnewsCategory = 'general';
    if (category == 'அரசியல்') gnewsCategory = 'nation';
    if (category == 'விளையாட்டு') gnewsCategory = 'sports';
    if (category == 'சினிமா') gnewsCategory = 'entertainment';
    if (category == 'தொழில்நுட்பம்') gnewsCategory = 'technology';

    final url = Uri.parse('$_baseUrl/top-headlines?category=$gnewsCategory&lang=ta&country=in&page=$page&apikey=$_apiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> articles = data['articles'];
        return articles.map((json) => NewsArticle.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load news');
      }
    } catch (e) {
      throw Exception('Error fetching news: $e');
    }
  }

  Future<List<NewsArticle>> searchNews(String query) async {
    final url = Uri.parse('$_baseUrl/search?q=$query&lang=ta&country=in&apikey=$_apiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> articles = data['articles'];
        return articles.map((json) => NewsArticle.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load news');
      }
    } catch (e) {
      throw Exception('Error fetching news: $e');
    }
  }
}
