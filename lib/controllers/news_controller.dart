import 'package:get/get.dart';
import '../models/news_model.dart';
import '../services/api_service.dart';

class NewsController extends GetxController {
  final ApiService _apiService = ApiService();
  
  var newsList = <NewsArticle>[].obs;
  var isLoading = true.obs;
  var isMoreLoading = false.obs; // For pagination
  var errorMessage = ''.obs;
  var currentCategory = 'Top Headlines'.obs;
  
  int _currentPage = 1;
  bool _hasMore = true;

  @override
  void onInit() {
    super.onInit();
    fetchTopHeadlines();
  }

  void fetchTopHeadlines({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        isLoading(true);
        _currentPage = 1;
        _hasMore = true;
        newsList.clear();
      }
      
      errorMessage('');
      currentCategory.value = 'Top Headlines';
      
      var news = await _apiService.fetchTopHeadlines(page: _currentPage);
      
      if (news.isEmpty) {
        _hasMore = false;
      } else {
        newsList.addAll(news);
      }
    } catch (e) {
      errorMessage(e.toString());
    } finally {
      isLoading(false);
    }
  }

  void fetchByCategory(String category, {bool isRefresh = false}) async {
    try {
      if (isRefresh || currentCategory.value != category) {
        isLoading(true);
        _currentPage = 1;
        _hasMore = true;
        newsList.clear();
      }

      errorMessage('');
      currentCategory.value = category;
      
      var news = await _apiService.fetchNewsByCategory(category, page: _currentPage);
      
      if (news.isEmpty) {
        _hasMore = false;
      } else {
        newsList.addAll(news);
      }
    } catch (e) {
      errorMessage(e.toString());
    } finally {
      isLoading(false);
    }
  }
  
  void loadMore() async {
    if (isLoading.value || isMoreLoading.value || !_hasMore) return;
    
    isMoreLoading(true);
    _currentPage++;
    
    try {
      List<NewsArticle> news = [];
      if (currentCategory.value == 'Top Headlines') {
         news = await _apiService.fetchTopHeadlines(page: _currentPage);
      } else if (!currentCategory.value.startsWith('Results for')) {
         news = await _apiService.fetchNewsByCategory(currentCategory.value, page: _currentPage);
      }
      
      if (news.isEmpty) {
        _hasMore = false;
      } else {
        newsList.addAll(news);
      }
    } catch (e) {
       // Silent error on load more or show snackbar
       Get.snackbar('Error', 'Failed to load more news');
    } finally {
      isMoreLoading(false);
    }
  }

  void searchNews(String query) async {
    if (query.isEmpty) return;
    try {
      isLoading(true);
      errorMessage('');
      currentCategory.value = 'Results for "$query"';
      _hasMore = false; // Disable pagination for search for simplicity or implement similar logic
      var news = await _apiService.searchNews(query);
      newsList.assignAll(news);
    } catch (e) {
      errorMessage(e.toString());
    } finally {
      isLoading(false);
    }
  }
}
