import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/providers/theme_provider.dart'; // Ensure this path is correct

class WebviewBookingPage extends StatefulWidget {
  final String url;
  final String title;

  const WebviewBookingPage({
    super.key,
    this.url = 'https://live.ipms247.com/booking/book-rooms-uppuvelibeachbydsk',
    this.title = 'Book Your Stay',
  });

  @override
  State<WebviewBookingPage> createState() => _WebviewBookingPageState();
}

class _WebviewBookingPageState extends State<WebviewBookingPage> {
  double _progress = 0;
  late InAppWebViewController _webViewController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () {
            // User manually closing the browser to return to app
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: () {
              _webViewController.reload();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(url: WebUri(widget.url)),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              useShouldOverrideUrlLoading: true,
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              iframeAllow: "camera; microphone",
              // Optimizing for Android/iOS text scaling
              textZoom: 100,
            ),
            onWebViewCreated: (controller) {
              _webViewController = controller;
            },
            onProgressChanged: (controller, progress) {
              setState(() {
                _progress = progress / 100;
              });
            },
            shouldOverrideUrlLoading: (controller, navigationAction) async {
              // Allow all internal navigation within the webview
              // You can trap specific URLs here if needed (e.g., success page) to auto-close
              return NavigationActionPolicy.ALLOW;
            },
            onLoadStop: (controller, url) async {
              // Example: if (url.toString().contains('success')) { ... }
            },
          ),
          if (_progress < 1.0)
            LinearProgressIndicator(
              value: _progress,
              backgroundColor: Colors.transparent,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
            ),
        ],
      ),
    );
  }
}
