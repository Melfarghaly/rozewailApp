import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../main.dart';

class MyWebView extends StatefulWidget {
  const MyWebView({super.key});

  @override
  MyWebViewState createState() => MyWebViewState();
}

class MyWebViewState extends State<MyWebView> {
  late WebViewController controller;
  bool isLoading = true;
  bool? isteacher = prefs!.getBool('ist');

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) setState(() => isLoading = true);
          },
          onPageFinished: (String url) {
            if (mounted) setState(() => isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://youtube.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(
        isteacher == true
            ? 'https://rozewail.com/teacher/loginApp?token=${prefs!.getString("token")}&id=${prefs!.getInt("teacherid")}'
            : 'https://rozewail.com/student/loginFromApp?stid=${prefs!.getInt("stid")}&hash=${prefs!.getString("pass")}',
      ));
  }

  // الـ HomePage هيستدعي الـ method دي
  Future<bool> handleBackPress() async {
    if (await controller.canGoBack()) {
      controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: controller),
        if (isLoading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}