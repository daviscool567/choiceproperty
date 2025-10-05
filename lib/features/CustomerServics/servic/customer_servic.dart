import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class LiveChatService {
  static const String licenseId = "18493152"; // Your LiveChat License ID
  static const String groupId = "0"; // Your group ID (0 for default)

  WebViewController? _webViewController;
  bool _isInitialized = false;

  // Callbacks
  Function(String message, bool isAgent)? onMessageReceived;
  Function(bool connected)? onConnectionStatusChanged;
  Function(String error)? onError;

  bool get isInitialized => _isInitialized;

  WebViewController createWebViewController({
    required Function(String, bool) onMessageReceived,
    required Function(bool) onConnectionStatusChanged,
    required Function(String) onError,
  }) {
    this.onMessageReceived = onMessageReceived;
    this.onConnectionStatusChanged = onConnectionStatusChanged;
    this.onError = onError;

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            print('🌐 LiveChat page started loading: $url');
          },
          onPageFinished: (String url) {
            print('✅ LiveChat page finished loading');
            _isInitialized = true;
            onConnectionStatusChanged(true);
            _injectMessageListener();
          },
          onWebResourceError: (WebResourceError error) {
            print('❌ LiveChat error: ${error.description}');
            onError('Failed to load LiveChat: ${error.description}');
            onConnectionStatusChanged(false);
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          print('📨 Received from LiveChat: ${message.message}');
          // Parse message and callback
          try {
            final data = message.message.split('|');
            if (data.length >= 2) {
              final type = data[0];
              final text = data[1];
              final isAgent = type == 'agent';
              onMessageReceived(text, isAgent);
            }
          } catch (e) {
            print('Error parsing message: $e');
          }
        },
      )
      ..loadRequest(
        Uri.parse(_buildLiveChatUrl()),
      );

    return _webViewController!;
  }

  String _buildLiveChatUrl() {
    // Build LiveChat widget URL with customization
    final params = {
      'license': licenseId,
      'group': groupId,
      'mobile': 'true',
    };

    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return 'https://cdn.livechatinc.com/tracking.js?$queryString';
  }

  void _injectMessageListener() {
    // Inject JavaScript to listen for messages
    final script = '''
      (function() {
        console.log('Injecting LiveChat listener...');
        
        // Listen for LiveChat events
        if (window.LiveChatWidget) {
          window.LiveChatWidget.on('new_event', function(event) {
            if (event.type === 'message') {
              const sender = event.author_id === 'agent' ? 'agent' : 'customer';
              FlutterChannel.postMessage(sender + '|' + event.text);
            }
          });
          
          window.LiveChatWidget.on('ready', function() {
            console.log('LiveChat widget ready');
            FlutterChannel.postMessage('system|LiveChat connected successfully');
          });
        }
      })();
    ''';

    _webViewController?.runJavaScript(script);
  }

  Future<void> sendMessage(String text) async {
    if (!_isInitialized) {
      onError?.call('LiveChat not initialized');
      return;
    }

    // Send message via JavaScript
    final script = '''
      if (window.LiveChatWidget) {
        window.LiveChatWidget.call('send_message', {
          text: "${text.replaceAll('"', '\\"')}"
        });
      }
    ''';

    try {
      await _webViewController?.runJavaScript(script);
      print('✅ Message sent to LiveChat: $text');
    } catch (e) {
      print('❌ Error sending message: $e');
      onError?.call('Failed to send message');
    }
  }

  void disconnect() {
    _isInitialized = false;
    onConnectionStatusChanged?.call(false);
  }
}
