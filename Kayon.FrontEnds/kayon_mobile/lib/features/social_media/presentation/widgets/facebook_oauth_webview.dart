import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// WebView in-app pour le flow OAuth Facebook.
/// Retourne le code d'autorisation via Navigator.pop(context, code).
class FacebookOAuthWebView extends StatefulWidget {
  final String authUrl;
  final String redirectUri;

  const FacebookOAuthWebView({
    super.key,
    required this.authUrl,
    required this.redirectUri,
  });

  @override
  State<FacebookOAuthWebView> createState() => _FacebookOAuthWebViewState();
}

class _FacebookOAuthWebViewState extends State<FacebookOAuthWebView> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => _loading = true),
        onPageFinished: (_) => setState(() => _loading = false),
        onNavigationRequest: (request) {
          if (request.url.startsWith(widget.redirectUri)) {
            final uri = Uri.parse(request.url);
            final code = uri.queryParameters['code'];
            final error = uri.queryParameters['error'];
            if (code != null) {
              Navigator.of(context).pop(code);
            } else {
              Navigator.of(context).pop(null);
              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('OAuth annulé: $error')),
                );
              }
            }
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(widget.authUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion Facebook'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(null),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
