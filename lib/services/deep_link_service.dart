import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../screens/article_detail_screen.dart';

class DeepLinkService {
  final WordPressService _apiService = WordPressService();

  Future<void> initDeepLinks(BuildContext context) async {
    try {
      // 1. Get initial link
      final PendingDynamicLinkData? initialLink = await FirebaseDynamicLinks.instance.getInitialLink();
      if (initialLink != null) {
        if (context.mounted) {
           _handleDeepLink(context, initialLink.link);
        }
      }

      // 2. Listen to background/foreground links
      FirebaseDynamicLinks.instance.onLink.listen(
        (dynamicLinkData) {
           if (context.mounted) {
             _handleDeepLink(context, dynamicLinkData.link);
           }
        },
        onError: (e) async {
          debugPrint('Deep Link Error: ${e.message}');
        },
      );
    } catch (e) {
      debugPrint('DeepLink initialization failed (Firebase likely not configured): $e');
    }
  }

  Future<void> _handleDeepLink(BuildContext context, Uri deepLink) async {
    // Expected format: https://yournews.com/post-title/
    // or https://yourapp.page.link/XYZ -> resolves to deepLink
    
    // We assume the deepLink path contains the slug or post ID.
    // If WordPress structure is /post-title/, then the last segment is the slug.
    
    // Example: https://yournews.com/my-awesome-post/
    // Path segments: ['my-awesome-post']
    
    if (deepLink.pathSegments.isNotEmpty) {
      String slug = deepLink.pathSegments.last;
      
      // Remove trailing slash if needed happens automatically by pathSegments usually
      if(slug.isEmpty && deepLink.pathSegments.length > 1) {
          slug = deepLink.pathSegments[deepLink.pathSegments.length - 2];
      }

      try {
        final int? postId = int.tryParse(slug);
        
        dynamic post;
        if (postId != null) {
           // It's an ID (e.g. /archives/3050)
           debugPrint('DeepLink: Detected Post ID $postId');
           post = await _apiService.fetchPostById(postId);
        } else {
           // It's a slug
           debugPrint('DeepLink: Detected Post Slug $slug');
           post = await _apiService.fetchPostBySlug(slug);
        }
        
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ArticleDetailScreen(post: post)),
          );
        }
      } catch (e) {
        debugPrint('Failed to handle deep link: $e');
      }
    }
  }
}
