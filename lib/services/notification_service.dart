import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../main.dart';

class PendingNotification {
  static Map<String, dynamic>? data;
  static VoidCallback? onReady;
}

class NotificationService {
  // TODO: Replace with your actual OneSignal App ID
  static const String _oneSignalAppId = '39698f68-229c-4fe6-a1f9-5bb015ac05a6';

  static Future<void> initialize() async {
    // Remove this method to stop OneSignal Debugging
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

    OneSignal.initialize(_oneSignalAppId);

    // The promptForPushNotificationsWithUserResponse function will show the iOS or Android push notification prompt. 
    // We recommend removing the following code and instead using an In-App Message to prompt for notification permission
    OneSignal.Notifications.requestPermission(true);

    OneSignal.Notifications.addPermissionObserver((state) {
      debugPrint("Has permission: $state");
    });

    OneSignal.Notifications.addClickListener((event) {
      debugPrint("🔔 Notification clicked");
      debugPrint("🔍 Full Event: ${event.notification.jsonRepresentation()}");

      // SOLUTION A: Pure Data-Driven Navigation
      // We rely ONLY on 'post_id' in additionalData.
      // We ignore launchUrl because it doesn't map to a real Intent.
      final data = event.notification.additionalData;
      
      if (data != null) {
         debugPrint("📦 Payload found: $data");
         PendingNotification.data = data;
         PendingNotification.onReady?.call();
      } else {
         debugPrint("⚠️ No additional data (post_id) found in notification.");
      }
    });

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
        debugPrint("NOTIFICATION WILL DISPLAY LISTENER CALLED WITH: ${event.notification.jsonRepresentation()}");
        
        /// Display Notification, send null to not display
        event.preventDefault();

        /// Do async work

        /// notification.display() to display after preventing default
        event.notification.display();
    });
  }
}
