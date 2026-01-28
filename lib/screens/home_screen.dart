import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import '../widgets/post_list.dart';
import '../services/deep_link_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WordPressService _apiService = WordPressService();
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    // Init Deep Links
    // Post frame callback to ensure context is valid
    WidgetsBinding.instance.addPostFrameCallback((_) {
       DeepLinkService().initDeepLinks(context);
    });
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await _apiService.fetchCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoading = false;
        });
      }
    } catch (e) {
      // If categories fail, we can still show Latest
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      debugPrint('Error fetching categories: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // "Latest" tab + Category tabs
    final tabs = [const Tab(text: 'Latest'), ..._categories.map((c) => Tab(text: c.name))];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Image.asset(
            'assets/horizontal_logo.png',
            height: 30, 
            fit: BoxFit.contain,
          ),
          bottom: TabBar(
            isScrollable: true,
            tabs: tabs,
          ),
          actions: [
            IconButton(icon: const Icon(Icons.search), onPressed: () {}),
            IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
          ],
        ),
        body: TabBarView(
          children: [
            // Latest posts
            const PostList(categoryId: null, label: 'LATEST NEWS'),
            // Category posts
            ..._categories.map((c) => PostList(categoryId: c.id, label: c.name)),
          ],
        ),
      ),
    );
  }
}
