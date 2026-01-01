import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../controllers/news_controller.dart';
import '../models/news_model.dart';
import 'news_details_screen.dart';
import '../widgets/loading_widget.dart';
import '../widgets/network_error_widget.dart';

import '../controllers/navigation_controller.dart';
import '../utils/responsive.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NewsController newsController = Get.find();
  final ScrollController _scrollController = ScrollController();
  final NavigationController navigationController = Get.find();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      newsController.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'செந்தமிழ் செய்திகள்',
                    // Tamil News
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  newsController.fetchTopHeadlines(isRefresh: true);
                },
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Breaking News Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'முக்கிய செய்திகள்', // Breaking News
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            TextButton(
                              onPressed: () => navigationController
                                  .changeIndex(1), // Go to Discover
                              child: const Text(
                                'அனைத்தும்',
                                style:
                                    TextStyle(color: Colors.blue, fontSize: 15),
                              ), // View all
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Carousel
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0),
                        child: SizedBox(
                          height: 220.h,
                          child: Obx(() {
                            if (newsController.isLoading.value) {
                              return _buildCarouselShimmer(context);
                            }
                            if (newsController.errorMessage.isNotEmpty) {
                              return Center(
                                child: NetworkErrorWidget(
                                  message: newsController.errorMessage.value,
                                  onRetry: () => newsController
                                      .fetchTopHeadlines(isRefresh: true),
                                ),
                              );
                            }
                            if (newsController.newsList.isEmpty)
                              return Container();

                            // Take top 5 for carousel
                            var carouselItems =
                                newsController.newsList.take(5).toList();

                            return PageView.builder(
                              controller:
                                  PageController(viewportFraction: 0.85),
                              padEnds: false,
                              itemCount: carouselItems.length,
                              itemBuilder: (context, index) {
                                return BreakingNewsCard(
                                    article: carouselItems[index]);
                              },
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Recommendation Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'பரிந்துரைக்கப்பட்டவை', // Recommendation
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            TextButton(
                              onPressed: () => navigationController
                                  .changeIndex(1), // Go to Discover
                              child: const Text(
                                'அனைத்தும்',
                                style:
                                    TextStyle(color: Colors.blue, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // List
                      Obx(() {
                        if (newsController.isLoading.value) {
                          return _buildListShimmer(context);
                        }

                        if (newsController.errorMessage.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 50.0),
                            child: NetworkErrorWidget(
                              message: newsController.errorMessage.value,
                              onRetry: () => newsController.fetchTopHeadlines(
                                  isRefresh: true),
                            ),
                          );
                        }

                        // Skip top 5 if existing
                        var listItems = newsController.newsList.length > 5
                            ? newsController.newsList.sublist(5)
                            : newsController.newsList;

                        return ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: listItems.length +
                              (newsController.isMoreLoading.value ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == listItems.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: LoadingWidget(),
                              );
                            }
                            return NewsCard(
                              article: listItems[index],
                              heroTag: '${listItems[index].url}_list',
                            );
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselShimmer(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildListShimmer(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.builder(
      shrinkWrap: true,
      itemCount: 3,
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Shimmer.fromColors(
          baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
          highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
          child: Container(
            height: 100.h,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[900] : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

class BreakingNewsCard extends StatelessWidget {
  final NewsArticle article;
  const BreakingNewsCard({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => NewsDetailsScreen(
            article: article,
            heroTag: '${article.url}_breaking',
          )),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Stack(
          children: [
            Positioned.fill(
              child: Hero(
                tag: '${article.url}_breaking',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CachedNetworkImage(
                    imageUrl: article.image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[300],
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.error),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  article.source.name,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.publishedAt.split('T')[0], // Simple date
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  final NewsArticle article;
  final String? heroTag;

  const NewsCard({super.key, required this.article, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final String tag = heroTag ?? article.url;
    return GestureDetector(
      onTap: () => Get.to(() => NewsDetailsScreen(
            article: article,
            heroTag: tag,
          )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Hero(
                tag: tag,
                child: CachedNetworkImage(
                  imageUrl: article.image,
                  width: 100.w,
                  height: 100.h,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => Container(
                      width: 100.w, height: 100.h, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[800]
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      article.source.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey[300]
                                    : Colors.grey[800],
                          ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 8,
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[700]
                                : Colors.grey[300],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        article.publishedAt.split('T')[0],
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 11.sp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
