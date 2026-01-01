import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/bookmark_controller.dart';
import 'home_screen.dart';
import '../utils/responsive.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BookmarkController bookmarkController = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('சேமிக்கப்பட்டவை'), // Saved/Bookmarks
      ),
      body: Obx(() {
        if (bookmarkController.bookmarkedArticles.isEmpty) {
          return Center(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bookmark_border, size: 64.sp, color: Colors.grey),
              SizedBox(height: 16.h),
              Text('சேமிக்கப்பட்ட செய்திகள் இல்லை',
                  style: TextStyle(
                      fontSize: 16.sp, color: Colors.grey)), // No saved news
            ],
          ));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bookmarkController.bookmarkedArticles.length,
          itemBuilder: (context, index) {
            final article = bookmarkController.bookmarkedArticles[index];
            return Dismissible(
              key: Key(article.url),
              direction: DismissDirection.endToStart,
              onDismissed: (_) {
                bookmarkController.toggleBookmark(article);
                Get.snackbar('Removed', 'Bookmark removed',
                    snackPosition: SnackPosition.BOTTOM);
              },
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: NewsCard(
                article: article,
                heroTag: '${article.url}_bookmark',
              ),
            );
          },
        );
      }),
    );
  }
}
