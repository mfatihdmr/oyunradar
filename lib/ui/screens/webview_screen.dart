import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../widgets/state_views.dart';

/// In-app viewer for the privacy policy, terms and other legal pages so the
/// user never has to leave OyunRadar for them.
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key, required this.url, required this.title});

  final String url;
  final String title;

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  var _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() {
            _loading = true;
            _error = null;
          }),
          onPageFinished: (_) => setState(() => _loading = false),
          onWebResourceError: (details) {
            // Sub-resource failures (images etc.) are noise; only a failed
            // main-frame navigation should replace the page.
            if (details.isForMainFrame ?? true) {
              setState(() {
                _loading = false;
                _error = details.description;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          if (_error != null)
            ErrorRetryView(
              error: _error!,
              onRetry: () {
                setState(() {
                  _error = null;
                  _loading = true;
                });
                _controller.reload();
              },
            )
          else
            WebViewWidget(controller: _controller),
          if (_loading && _error == null)
            const Align(
              alignment: Alignment.topCenter,
              child: LinearProgressIndicator(minHeight: 2),
            ),
        ],
      ),
    );
  }
}
