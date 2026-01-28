import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import 'categories_screen.dart';
import '../services/notification_service.dart';
import '../services/api_service.dart';
import 'article_detail_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Robust URL Parser (Handles trailing slash)
  int? extractPostIdFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      
      // 1. Remove empty segments (fixes trailing slash /archives/3104/)
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

      // 2. Case: /archives/3104
      if (segments.length >= 2 && segments[segments.length - 2] == 'archives') {
        return int.tryParse(segments.last);
      }

      // 3. Case: ?p=3104
      if (uri.queryParameters.containsKey('p')) {
        return int.tryParse(uri.queryParameters['p']!);
      }
    } catch (e) {
      debugPrint("❌ Error parsing URL: $e");
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    
    // ✅ Deferred Notification Resolution
    PendingNotification.onReady = _resolvePendingNotification;

    // 1. Immediate check after frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolvePendingNotification();
    });

    // 2. SAFETY NET: Poll for 5 seconds (fix for slow cold starts)
    Future.delayed(const Duration(seconds: 1), () => _resolvePendingNotification());
    Future.delayed(const Duration(seconds: 2), () => _resolvePendingNotification());
    Future.delayed(const Duration(seconds: 5), () => _resolvePendingNotification());
  }



  Future<void> _resolvePendingNotification() async {
    if (!mounted) return;

    final pending = PendingNotification.data;
    if (pending == null) return;

    PendingNotification.data = null; // clear immediately
    debugPrint("📦 Resolving notification: $pending");

    final api = WordPressService();
    dynamic post;

    // 1. Check for Launch URL (from AppLinks or OneSignal)
    final String? url = pending['launchUrl'] ?? pending['custom_url'] ?? pending['wp_mobile_url'];
    
    // 2. Check for Direct ID (from OneSignal Data)
    final rawId = pending['post_id'] ?? pending['id'];

    try {
      if (url != null) {
          debugPrint("🔍 Processing URL: $url");
          final extractedId = extractPostIdFromUrl(url);
          
          if (extractedId != null) {
             debugPrint("📦 Extracted Post ID from URL: $extractedId");
             post = await api.fetchPostById(extractedId);
          }
      }

      // Fallback to explicit ID if URL parsing failed or no URL
      if (post == null && rawId != null) {
         debugPrint("🔍 Processing Raw ID: $rawId");
         final postId = int.tryParse(rawId.toString());
         post = postId != null
             ? await api.fetchPostById(postId)
             : await api.fetchPostBySlug(rawId.toString());
      }

      if (post != null && mounted) {
        debugPrint("✅ Pending post fetched. Navigating...");
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ArticleDetailScreen(post: post),
          ),
        );
      } else {
         debugPrint("⚠️ No Post fetched from pending data.");
      }
    } catch (e) {
      debugPrint("❌ Error resolving pending notification: $e");
    }
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoriesScreen(),
    const FavoritesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: Colors.red[50], // Light pinkish/red pill color
          labelTextStyle: MaterialStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.brown),
          ),
          iconTheme: MaterialStateProperty.resolveWith((states) {
             if (states.contains(MaterialState.selected)) {
               return const IconThemeData(color: Colors.brown);
             }
             return const IconThemeData(color: Colors.grey);
          }),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: Colors.white,
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: Colors.brown), // Color handled by theme usually, but explicit here often safe
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view), 
              label: 'Categories', 
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favorites',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
