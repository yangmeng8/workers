// 应用是全屏 WebView 壳，WebView 依赖原生平台实现（WKWebView / WebView2），
// 在 flutter test 的虚拟环境中不可用，因此不能直接 pumpWidget(MyApp)。
// 这里只验证应用入口能正常编译和常量构造。

import 'package:flutter_test/flutter_test.dart';

import 'package:workers/main.dart';

void main() {
  test('MyApp 可正常构造', () {
    const app = MyApp();
    expect(app, isA<MyApp>());
  });
}
