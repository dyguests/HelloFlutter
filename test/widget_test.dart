import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'package:hello_flutter/main.dart';
import 'package:hello_flutter/web_view_page.dart';

import 'fake_webview_platform.dart';

void main() {
  setUp(() {
    WebViewPlatform.instance = FakeWebViewPlatform();
  });

  testWidgets('shows WebView page with Baidu app bar title', (tester) async {
    await tester.pumpWidget(const HelloFlutterApp());

    expect(find.byType(WebViewPage), findsOneWidget);
    expect(find.text('百度'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
