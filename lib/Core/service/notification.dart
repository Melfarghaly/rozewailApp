

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:zewail_community/Core/Constant/links.dart';
import 'package:zewail_community/Core/Function/Api.dart';
import 'package:zewail_community/data/repo/Authrepo.dart';
import 'package:zewail_community/main.dart';

  

  void fetchFCMToken() async {
  try {
    // Request permission
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      print('User declined permission');
      return;
    }

    // Get token
    String? fcmToken = await FirebaseMessaging.instance.getToken();
    print("FCM Token: $fcmToken");

    if (fcmToken != null) {
      await sendFcmToken(fcmToken);
    }

    // لو الـ token اتغير ابعته تاني
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      sendFcmToken(newToken);
    });

  } catch (e) {
    print('Error: $e');
  }
}
  Future<void> sendFcmToken(
    String fcmtoken,
  ) async {
    try {
      var response = await Api().post(
        url:
            "$baseurl/student/updateDeviceToken?token=${prefs!.getString("token")}",
        body: {
          "device_token": fcmtoken,
        },
      );

      // print(prefs!.getInt("stid"));
    } on Exception catch (e) {
      print(e.toString());
    }
  }
