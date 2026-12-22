import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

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
  final URLRequest _initialRequest = URLRequest(
    url: WebUri('https://auto-bet-frontend.oneu7111.workers.dev'),
  );

  double _progress = 0;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (_error == null)
            InAppWebView(
              initialUrlRequest: _initialRequest,
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                // 窗口在视口内打开的链接仍在 WebView 中加载，避免跳出系统浏览器
                useOnLoadResource: false,
                transparentBackground: false,
              ),
              onProgressChanged: (controller, progress) {
                setState(() => _progress = progress / 100);
              },
              onLoadError: (controller, url, code, message) {
                // 主文档加载失败才显示错误页，子资源失败忽略
                setState(() => _error = '$code: $message');
              },
            )
          else
            _buildErrorView(),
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
            onPressed: () => setState(() {
              _error = null;
              _progress = 0;
            }),
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }
}
