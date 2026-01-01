import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/news_controller.dart';
import 'home_screen.dart';
import '../utils/responsive.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final NewsController _newsController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'தேடுங்கள்...', // Search...
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey),
          ),
          style:
              TextStyle(color: Theme.of(context).appBarTheme.foregroundColor),
          onSubmitted: (query) {
            _newsController.searchNews(query);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              _newsController.searchNews(_searchController.text);
              FocusScope.of(context).unfocus();
            },
          )
        ],
      ),
      body: Obx(() {
        if (_newsController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Show something else if searching or empty
        if (_newsController.newsList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64.sp, color: Colors.grey),
                SizedBox(height: 16.h),
                Text('முடிவுகள் இல்லை',
                    style: TextStyle(
                        fontSize: 18.sp, color: Colors.grey)), // No results
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _newsController.newsList.length,
          itemBuilder: (context, index) {
            return NewsCard(
              article: _newsController.newsList[index],
              heroTag: '${_newsController.newsList[index].url}_search',
            );
          },
        );
      }),
    );
  }
}
