import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // إضافة ملاحظة لمنع تسجيل الشاشة
    NotificationCenter.default.addObserver(
      forName: UIScreen.capturedDidChangeNotification,
      object: nil,
      queue: .main
    ) { _ in
        if UIScreen.main.isCaptured {
    // مثال: إخفاء نافذة التطبيق أو عرض شاشة فارغة
               UIApplication.shared.windows.first?.isHidden = true
           } 
        else {
            UIApplication.shared.windows.first?.isHidden = false
        }

    }

    // منع لقط الشاشة
    let window = UIApplication.shared.windows.first
    window?.layer.cornerRadius = 8.0
    window?.clipsToBounds = true

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
