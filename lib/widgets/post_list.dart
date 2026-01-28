import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';
import '../services/ad_service.dart';
import 'post_card.dart';
import 'featured_post_card.dart';
import '../screens/article_detail_screen.dart';

class PostList extends StatefulWidget {
  final int? categoryId;
  final String label;

  const PostList({super.key, this.categoryId, this.label = 'LATEST NEWS'});

  @override
  State<PostList> createState() => _PostListState();
}

class _PostListState extends State<PostList> with AutomaticKeepAliveClientMixin {
  final WordPressService _apiService = WordPressService();
  final ScrollController _scrollController = ScrollController();
  final List<Post> _posts = [];
  bool _isLoading = false;
  int _page = 1;
  bool _hasMore = true;
  bool _isError = false;
  String _errorMessage = '';

  @override
  bool get wantKeepAlive => true; // Keep tab state

  @override
  void initState() {
    super.initState();
    _fetchPosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _fetchPosts();
    }
  }

  Future<void> _fetchPosts() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _isError = false;
    });

    try {
      final newPosts = await _apiService.fetchPosts(page: _page, categoryId: widget.categoryId);
      if (mounted) {
        setState(() {
          _posts.addAll(newPosts);
          _isLoading = false;
          if (newPosts.isEmpty) {
            _hasMore = false;
          } else {
            _page++;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _posts.clear();
      _page = 1;
      _hasMore = true;
      _isError = false;
      _errorMessage = '';
    });
    await _fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    
    if (_posts.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_posts.isEmpty && !_isLoading && !_isError) {
      return const Center(child: Text('No posts found.'));
    }
    
    if (_posts.isEmpty && _isError) {
       return Center(
         child: Padding(
           padding: const EdgeInsets.all(16.0),
           child: Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               const Text('Failed to load posts.'),
               const SizedBox(height: 8),
               Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
               const SizedBox(height: 16),
               ElevatedButton(onPressed: _fetchPosts, child: const Text('Retry'))
             ],
           ),
         ),
       );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        controller: _scrollController,
        // Calculate items: Posts + Ads (1 ad for every 3 posts) + Loading Indicator
        // Example: 10 posts. 3, 6, 9 -> 3 ads. Total 13 items + 1 loader = 14.
        itemCount: _posts.length + (_posts.length ~/ 3) + (_hasMore ? 1 : 0),
        separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.transparent),
        itemBuilder: (context, index) {
          // 1. Check for loading indicator (last item)
          if (index == (_posts.length + (_posts.length ~/ 3))) {
             return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          // 2. Logic to determine if this is an Ad slot or a Post slot
          // Pattern: P, P, P, Ad, P, P, P, Ad...
          // Indices: 0, 1, 2, 3,  4, 5, 6, 7
          // (index + 1) % 4 == 0  -> Ad?
          // 3 + 1 = 4 (Ad). 7 + 1 = 8 (Ad). Yes.
          
          if ((index + 1) % 4 == 0) {
             return Container(
               margin: const EdgeInsets.symmetric(vertical: 8),
               alignment: Alignment.center,
               child: AdService.instance.getBannerAdWidget(),
             );
          }

          // 3. Calculate actual post index
          // Ads before this index: index ~/ 4
          final postIndex = index - (index ~/ 4);
          
          // Safety check
          if (postIndex >= _posts.length) return const SizedBox.shrink();

          final post = _posts[postIndex];
          
          void navigate() {
             AdService.instance.showInterstitialIfReady();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ArticleDetailScreen(post: post),
                ),
              );
          }

          if (postIndex == 0) {
            return FeaturedPostCard(
              post: post,
              label: widget.label == 'LATEST NEWS' ? 'LATEST NEWS AROUND US' : widget.label,
              onTap: navigate,
            );
          }

          return PostCard(
            post: post,
            onTap: navigate,
          );
        },
      ),
    );
  }
}
