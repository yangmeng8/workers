import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_win_floating/webview_win_floating.dart'
    show WindowsWebViewControllerCreationParams;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Bet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const WebViewPage(),
    );
  }
}

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  static const _initialUrl = 'https://auto-bet-frontend.oneu7111.workers.dev';

  late final WebViewController _controller;

  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    // 安装到 Program Files 等只读目录时，WebView2 无法在 exe 旁创建数据目录，
    // Windows 上需显式指定到用户可写的 APPDATA 下
    if (!kIsWeb && Platform.isWindows) {
      final userDataFolder =
          '${Platform.environment['APPDATA']}${Platform.pathSeparator}workers'
          '${Platform.pathSeparator}WebView2';
      _controller = WebViewController.fromPlatformCreationParams(
        WindowsWebViewControllerCreationParams(userDataFolder: userDataFolder),
      );
    } else {
      _controller = WebViewController();
    }
    _controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (progress) {
          setState(() => _progress = progress / 100);
        },
        onWebResourceError: (error) {
          // 只有主文档加载失败才显示错误页，子资源失败忽略
          if (error.isForMainFrame == true) {
            setState(() => _error = '${error.errorCode}: ${error.description}');
            // Windows 上原生 WebView 无法被 Flutter 控件遮挡，需显式隐藏
            _setWebviewVisible(false);
          }
        },
      ))
      ..loadRequest(Uri.parse(_initialUrl));
  }

  // Windows 的 webview_win_floating 用原生窗口叠加渲染，Flutter 控件在其下方，
  // 显示错误页时必须把原生 WebView 隐藏掉
  void _setWebviewVisible(bool visible) {
    if (!kIsWeb && Platform.isWindows) {
      try {
        (_controller.platform as dynamic).setVisibility(visible);
      } catch (_) {
        // 非 Windows 实现没有该接口，忽略
      }
    }
  }

  void _retry() {
    setState(() {
      _error = null;
      _progress = 0;
    });
    _setWebviewVisible(true);
    _controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_error != null) _buildErrorView(),
          // 进度条无法显示在 Windows 原生 WebView 之上，只在其他平台生效
          if (_progress < 1.0 && _error == null)
            LinearProgressIndicator(value: _progress, minHeight: 2),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text('页面加载失败', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _retry,
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }
}
