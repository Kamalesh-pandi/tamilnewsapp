import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news_model.dart';

class BookmarkController extends GetxController {
  var bookmarkedArticles = <NewsArticle>[].obs;
  final String _storageKey = 'bookmarks';

  @override
  void onInit() {
    super.onInit();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? storedString = prefs.getString(_storageKey);

    if (storedString != null) {
      final List<dynamic> decoded = json.decode(storedString);
      bookmarkedArticles.value =
          decoded.map((e) => NewsArticle.fromJson(e)).toList();
    }
  }

  Future<void> toggleBookmark(NewsArticle article) async {
    if (isBookmarked(article)) {
      bookmarkedArticles.removeWhere((element) => element.url == article.url);
    } else {
      bookmarkedArticles.add(article);
    }
    await saveBookmarks();
  }

  bool isBookmarked(NewsArticle article) {
    return bookmarkedArticles.any((element) => element.url == article.url);
  }

  Future<void> saveBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> encoded =
        bookmarkedArticles.map((e) => {
              'title': e.title,
              'description': e.description,
              'content': e.content,
              'url': e.url,
              'image': e.image,
              'publishedAt': e.publishedAt,
              'source': {'name': e.source.name, 'url': e.source.url}
            }).toList();
            
    await prefs.setString(_storageKey, json.encode(encoded));
  }
}
