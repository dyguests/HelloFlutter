import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// 内嵌 WebView，默认打开百度首页。
class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  static const String initialUrl = 'https://www.baidu.com';

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onSslAuthError: (SslAuthError error) {
            // Debug + Charles：子域(t10.baidu.com 等)也会走 SSL 错误，必须 await proceed
            if (kDebugMode) {
              unawaited(_trustSslErrorForDebug(error));
            } else {
              unawaited(error.cancel());
            }
          },
          onWebResourceError: (WebResourceError error) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('页面加载失败')),
            );
          },
        ),
      )
      ..loadRequest(Uri.parse(WebViewPage.initialUrl));
  }

  /// Charles 抓包时忽略证书错误（仅 Debug；Release 走 cancel）
  static Future<void> _trustSslErrorForDebug(SslAuthError error) async {
    await error.proceed();
  }

  Future<void> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('百度'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _controller.reload(),
            ),
          ],
        ),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}
