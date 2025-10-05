import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/customer_servic_model.dart';
import 'deepseek_servic.dart';

class HybridChatService extends ChangeNotifier {
  final DeepSeekAIService _aiService = DeepSeekAIService();
  final List<ChatMessage> _messages = [];
  final List<Map<String, String>> _conversationHistory = [];

  bool _isTyping = false;
  bool _isAIActive = true;
  bool _isInitialized = false;

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;
  bool get isAIActive => _isAIActive;

  void initialize({
    required Function(ChatMessage) onMessageReceived,
    required Function(bool) onResponderChanged,
    required Function(String) onError,
    Function(bool)? onTypingStatusChanged,
  }) {
    if (_isInitialized) return;
    _isInitialized = true;

    print(' Initializing hybrid chat service...');

    // Send welcome message
    final welcomeMessage = ChatMessage(
      text: "Hey! 👋 I'm  your support agent. What brings you here today?",
      isUser: false,
      timestamp: DateTime.now(),
      senderName: 'Maya',
      isAI: true,
    );
    _messages.add(welcomeMessage);
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    print('💬 User message: $text');

    // Add user message
    final userMessage = ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    notifyListeners();

    // Add to conversation history for context
    _conversationHistory.add({'role': 'user', 'content': text});

    // Show typing indicator
    _isTyping = true;
    notifyListeners();

    // Realistic delay based on message complexity
    final wordCount = text.split(' ').length;
    final typingDelay = Duration(milliseconds: 800 + (wordCount * 120));
    await Future.delayed(typingDelay);

    try {
      // Get AI response
      final aiResponse = await _aiService.getAIResponse(
        text,
        _conversationHistory,
      );

      // Add AI message to history
      _conversationHistory.add({'role': 'assistant', 'content': aiResponse});

      // Keep history manageable (last 20 exchanges)
      if (_conversationHistory.length > 40) {
        _conversationHistory.removeRange(0, _conversationHistory.length - 40);
      }

      // Hide typing and show response
      _isTyping = false;

      final aiMessage = ChatMessage(
        text: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
        senderName: 'Maya',
        isAI: true,
      );
      _messages.add(aiMessage);
      notifyListeners();

      print('✅ AI response sent: $aiResponse');
    } catch (e) {
      print('❌ Error getting AI response: $e');
      _isTyping = false;

      final errorMessage = ChatMessage(
        text:
            "I'm having connection issues right now. Can you try again in a moment?",
        isUser: false,
        timestamp: DateTime.now(),
        senderName: 'Maya',
        isAI: true,
      );
      _messages.add(errorMessage);
      notifyListeners();
    }
  }

  void addMessage(ChatMessage message) {
    _messages.add(message);
    notifyListeners();
  }

  void clearHistory() {
    _messages.clear();
    _conversationHistory.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _messages.clear();
    _conversationHistory.clear();
    super.dispose();
  }
}
