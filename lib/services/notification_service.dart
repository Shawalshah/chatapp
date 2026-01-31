import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permission for iOS
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('FCM: User granted permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      debugPrint('FCM: User granted provisional permission');
    } else {
      debugPrint('FCM: User declined or has not accepted permission');
    }

    // Get FCM token
    String? token = await getToken();
    debugPrint('FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Check if app was opened from a terminated state via notification
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleInitialMessage(initialMessage);
    }
  }

  Future<String?> getToken() async {
    try {
      String? token = await _messaging.getToken();
      return token;
    } catch (e) {
      debugPrint('FCM: Error getting token: $e');
      return null;
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('FCM: Foreground message received');
    debugPrint('FCM: Title: ${message.notification?.title}');
    debugPrint('FCM: Body: ${message.notification?.body}');
    debugPrint('FCM: Data: ${message.data}');

    // Handle different notification types
    if (message.data.containsKey('type')) {
      _handleNotificationType(message.data['type'], message.data);
    }
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('FCM: App opened from notification');
    debugPrint('FCM: Data: ${message.data}');

    if (message.data.containsKey('type')) {
      _handleNotificationType(message.data['type'], message.data);
    }
  }

  void _handleInitialMessage(RemoteMessage message) {
    debugPrint('FCM: App opened from terminated state');
    debugPrint('FCM: Data: ${message.data}');

    if (message.data.containsKey('type')) {
      _handleNotificationType(message.data['type'], message.data);
    }
  }

  void _handleNotificationType(String type, Map<String, dynamic> data) {
    switch (type) {
      case 'bet_won':
        debugPrint('FCM: Bet won notification - Event: ${data['eventId']}');
        break;
      case 'bet_returned':
        debugPrint('FCM: Bet returned notification - Event: ${data['eventId']}');
        break;
      case 'event_live':
        debugPrint('FCM: Event is now live - Event: ${data['eventId']}');
        break;
      case 'team_update':
        debugPrint('FCM: Team update - Team: ${data['teamId']}');
        break;
      case 'stream_live':
        debugPrint('FCM: Stream is live - Stream: ${data['streamId']}');
        break;
      default:
        debugPrint('FCM: Unknown notification type: $type');
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('FCM: Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    debugPrint('FCM: Unsubscribed from topic: $topic');
  }

  // Subscribe to team notifications
  Future<void> subscribeToTeam(String teamId) async {
    await subscribeToTopic('team_$teamId');
  }

  Future<void> unsubscribeFromTeam(String teamId) async {
    await unsubscribeFromTopic('team_$teamId');
  }

  // Subscribe to event notifications
  Future<void> subscribeToEvent(String eventId) async {
    await subscribeToTopic('event_$eventId');
  }

  Future<void> unsubscribeFromEvent(String eventId) async {
    await unsubscribeFromTopic('event_$eventId');
  }
}

// Background message handler - must be top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM: Background message received');
  debugPrint('FCM: Title: ${message.notification?.title}');
  debugPrint('FCM: Body: ${message.notification?.body}');
}
