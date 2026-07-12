import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:zewail_community/main.dart';

final FlutterLocalNotificationsPlugin localNotifications =
    FlutterLocalNotificationsPlugin();

 
 void _handleNotification(String? postId) {
    notificationPageStream.add(null);

}

Future<void> initNotifications() async {
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  const ios = DarwinInitializationSettings();
  
  await localNotifications.initialize(
    settings: const InitializationSettings(android: android, iOS: ios), // ← أضف settings:
    onDidReceiveNotificationResponse: (details) {
      _handleNotification(details.payload);
    },
  );
    FirebaseMessaging.onMessage.listen((message) {
  print('======= data: ${message.data}'); // اطبع كل الـ data
  print('======= post_id: ${message.data['post_id']}');
});

  FirebaseMessaging.onMessage.listen((message) {
    final notification = message.notification;
  
    if (notification == null) return;

   localNotifications.show(
  id: notification.hashCode,
  title: notification.title,
  body: notification.body,
  notificationDetails: const NotificationDetails(
    android: AndroidNotificationDetails(
      'main_channel',
      'Main Channel',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  ),
  payload: message.data['post_id'],
);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
   _handleNotification(message.data['post_id']);
  });

  final initial = await FirebaseMessaging.instance.getInitialMessage();
  if (initial != null) {

     _handleNotification(initial.data['post_id']);
  }


}    
