import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/news_controller.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import '../widgets/loading_widget.dart';
import '../widgets/network_error_widget.dart';
import '../utils/responsive.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NewsController _newsController = Get.find();
  final ScrollController _scrollController = ScrollController();

  final List<String> _categories = [
    'அரசியல்',
    'விளையாட்டு',
    'சினிமா',
    'தொழில்நுட்பம்'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(_handleTabSelection);
    _scrollController.addListener(_onScroll);
    // Fetch first category initially
    _newsController.fetchByCategory(_categories[0], isRefresh: true);
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      _newsController.fetchByCategory(_categories[_tabController.index],
          isRefresh: true);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _newsController.loadMore();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () => Get.to(() => const SearchScreen()),
          child: Container(
            height: 40.h,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[800]
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                const Icon(Icons.search, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'தேடுங்கள்...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[400]
                            : null,
                      ),
                ),
              ],
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            height: 50.h,
            margin: const EdgeInsets.only(bottom: 10),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: Colors.blue,
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.zero,
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              tabAlignment: TabAlignment.start,
              tabs: _categories
                  .map((cat) => Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14.sp),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _categories.map((cat) {
          return Obx(() {
            if (_newsController.isLoading.value) {
              return const Center(child: LoadingWidget());
            }
            if (_newsController.errorMessage.isNotEmpty) {
              return Center(
                child: NetworkErrorWidget(
                  message: _newsController.errorMessage.value,
                  onRetry: () =>
                      _newsController.fetchByCategory(cat, isRefresh: true),
                ),
              );
            }
            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _newsController.newsList.length +
                  (_newsController.isMoreLoading.value ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _newsController.newsList.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: LoadingWidget(),
                  );
                }
                return NewsCard(
                  article: _newsController.newsList[index],
                  heroTag: '${_newsController.newsList[index].url}_category',
                );
              },
            );
          });
        }).toList(),
      ),
    );
  }
}
