import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'services/ad_service.dart';
import 'services/notification_service.dart';
import 'package:app_links/app_links.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Initialize Notification Service (OneSignal)
  // This handles data-payloads ("post_id") from direct notification clicks
  await NotificationService.initialize();

  // 2. Handle Native Deep Links (AppLinks)
  // This handles:
  //  a) Shared URLs (e.g. WhatsApp -> App)
  //  b) Notification Launch URLs (if OneSignal fails to fire listener)
  await initNativeDeepLinks();
  
  // 3. Initialize Ads (Non-blocking)
  AdService.instance.initialize(); 
  
  runApp(const NewsApp());
}

Future<void> initNativeDeepLinks() async {
  try {
    final _appLinks = AppLinks();

    // Handler for incoming link
    void handleLink(Uri uri) {
      debugPrint("🔗 Native Deep Link Caught: $uri");
      // Populate Pending Data with the URL
      PendingNotification.data = {
        'launchUrl': uri.toString(),
      };
      // Trigger resolution if UI is ready
      PendingNotification.onReady?.call();
    }

    // A. Stream (Background/Resume)
    _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) handleLink(uri);
    }, onError: (err) {
      debugPrint("🔗 Link Stream Error: $err");
    });
    
    // B. Cold Start (Get Initial Link)
    final Uri? initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      handleLink(initialUri);
    }
  } catch (e) {
    debugPrint("🔗 Failed to init AppLinks: $e");
  }
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Metro Journal',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      builder: null,
      home: const SplashScreen(),
    );
  }
}
