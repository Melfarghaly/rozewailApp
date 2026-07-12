import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UpgradeService {
  
  static Future<void> checkUpdate(BuildContext context) async {
    final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;

    try {
      // 1. إعداد الإعدادات الافتراضية ووقت جلب البيانات (Fetch Timeout)
      await remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: const Duration(hours: 1), // كم مرة كحد أقصى يجلب البيانات في الساعة
      ));

      // 2. جلب البيانات الجديدة وتفعيلها
      await remoteConfig.fetchAndActivate();

      // 3. الحصول على رقم النسخة الإجبارية من الفايربيس
      String forceUpdateVersion = remoteConfig.getString('force_update_version');

      // 4. الحصول على رقم نسخة التطبيق الحالية على جهاز المستخدم
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version; // مثلاً "1.0.0"

      // 5. مقارنة النسخ
      if (_shouldUpdate(currentVersion, forceUpdateVersion)) {
        // إذا كانت نسخة المستخدم أقدم، اظهر له الـ Dialog الإجباري
        _showUpdateDialog(context);
      }
    } catch (e) {
      print("خطأ في جلب بيانات Remote Config: $e");
    }
  }

  // دالة لمقارنة نصوص أرقام الإصدارات (مثال: "1.2.0" مع "1.1.0")
  static bool _shouldUpdate(String currentVersion, String requiredVersion) {
    List<int> currentV = currentVersion.split('.').map(int.parse).toList();
    List<int> requiredV = requiredVersion.split('.').map(int.parse).toList();

    for (int i = 0; i < requiredV.length; i++) {
      if (i >= currentV.length) return true;
      if (currentV[i] < requiredV[i]) return true;
      if (currentV[i] > requiredV[i]) return false;
    }
    return false;
  }

  // عرض نافذة التحديث الإجباري للمستخدم
  static void _showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // يمنع إغلاق النافذة عند الضغط خارجها
      builder: (context) {
        return PopScope(
          canPop: false, // يمنع زر الرجوع في الأندرويد من إغلاق النافذة
          child: AlertDialog(
            title: const Text(
              "تحديث جديد متاح!",
              textDirection: TextDirection.rtl,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: const Text(
              "يرجى تحديث التطبيق للاستمرار في استخدامه والحصول على آخر الميزات والتحسينات الاستقراية.",
              textDirection: TextDirection.rtl,
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  // رابط تطبيقك على متجر جوجل بلاي
                  final Uri url = Uri.parse("https://play.google.com/store/apps/details?id=at.rozewail.rozewailapp");
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
                child: const Text("تحديث الآن", style: TextStyle(color: Colors.blue)),
              ),
            ],
          ),
        );
      },
    );
  }
}