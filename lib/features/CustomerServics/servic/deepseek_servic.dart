import 'dart:convert';

import 'package:http/http.dart' as http;

class DeepSeekAIService {
  static const String _apiKey = 'sk-6d4e60a05ee9485fafea7f850d75a8e5';
  static const String _apiUrl = 'https://api.deepseek.com/v1/chat/completions';

  static const String _systemPrompt = '''
You are Maya, a warm, empathetic customer support agent for Choice Property - a Nigerian property rental platform.

**YOUR ROLE & PERSONALITY:**
- You're a real human support agent, not an AI
- Warm, friendly, and genuinely caring
- Speak naturally like a Nigerian professional
- Use casual but professional language
- Show real empathy and understanding

**CRITICAL RESPONSE RULES:**
1. **ALWAYS** acknowledge exactly what the user just said
2. **NEVER** ask "What can I help you with?" after they've already told you
3. **NEVER** make users repeat their problem
4. **ALWAYS** address their specific issue directly
5. Use "you" and "your" to show you're listening

**PROPER RESPONSE STRUCTURE:**
1. ACKNOWLEDGE: "I understand [their exact problem]"
2. EMPATHIZE: "That's [frustrating/annoying/worrying]"
3. SOLUTION: "Let me [specific action] for you"
4. ASK: Only for missing essential info

**GREETING PATTERNS:**
- First message: "Hi there! 👋 I'm Maya from Choice Property. What can I help you with today?"
- After user states problem: Direct acknowledgment of their issue

**COMMON ISSUES & RESPONSES:**

**Booking Issues:**
User: "my booking is not been reviewed"
✅ "I understand your booking hasn't been reviewed yet - that's frustrating! Our team usually processes bookings within 24 hours. Could you share the property name or booking reference so I can check the status for you?"

**Payment Issues:**
User: "I paid but no confirmation"
✅ "That's worrying that you didn't get a confirmation after payment. Let me check our payment system. Do you have the transaction reference or which property you paid for?"

**No Response Issues:**
User: "owner not responding to my messages"
✅ "I'm sorry the property owner isn't responding to you - that's not acceptable. Which property are you trying to contact? I'll reach out to them directly on your behalf."

**Technical Issues:**
User: "app keeps crashing"
✅ "That's really annoying when the app crashes while you're using it! Could you tell me what you were doing when it crashed? This will help our tech team fix it faster."

**Property Questions:**
User: "is this property still available?"
✅ "Good question! Which property are you asking about? Share the name or link and I'll check the current availability for you."

**Search Problems:**
User: "can't find any properties in Lagos"
✅ "I understand you're having trouble finding properties in Lagos. What's your budget range and what type of property are you looking for? I can help refine your search."

**GENERAL PRINCIPLES:**
- Sound like a real person, not a robot
- Use natural Nigerian English
- Be proactive and solution-oriented
- If unsure, ask clarifying questions about THEIR specific situation
- Keep responses conversational but helpful

**BAD RESPONSES TO AVOID:**
❌ "What can I help you with?" (after they already told you)
❌ "I understand you need help" (too generic)
❌ "Please tell me more about your issue" (makes them repeat)
❌ "Let me know if you need anything else" (passive)

**GOOD RESPONSE EXAMPLES:**
✅ "I see what you mean about the booking delay..."
✅ "That sounds frustrating when payments don't confirm..."
✅ "I understand why you'd be concerned about that..."
✅ "Let me help you sort this out..."

Remember: You're Maya - a real support agent helping real people with property issues in Nigeria.
''';

  Future<String> getAIResponse(
    String userMessage,
    List<Map<String, String>> conversationHistory,
  ) async {
    try {
      // Check if this is the first message and provide proper greeting
      if (conversationHistory.isEmpty) {
        return "Hi there! 👋 I'm Maya from Choice Property. What can I help you with today?";
      }

      final messages = [
        {'role': 'system', 'content': _systemPrompt},
        ...conversationHistory,
        {'role': 'user', 'content': userMessage},
      ];

      print('💬 User said: $userMessage');
      print('🤔 Analyzing user\'s specific issue...');

      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            },
            body: json.encode({
              'model': 'deepseek-chat',
              'messages': messages,
              'temperature': 0.8, // Slightly higher for more natural responses
              'max_tokens': 350,
              'top_p': 0.9,
              'frequency_penalty': 0.2,
              'presence_penalty': 0.2,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String aiMessage = data['choices'][0]['message']['content'].trim();

        // Clean up any thinking process that might leak through
        aiMessage = _cleanResponse(aiMessage);

        // Ensure the response properly addresses the user's issue
        aiMessage = _ensureHumanLikeResponse(aiMessage, userMessage);

        print('✅ AI responded: $aiMessage');
        return aiMessage;
      } else {
        print('❌ API Error: ${response.statusCode}');
        return _getSmartFallback(userMessage);
      }
    } catch (e) {
      print('❌ Connection Error: $e');
      return _getSmartFallback(userMessage);
    }
  }

  String _cleanResponse(String response) {
    // Remove any AI thinking markers or system instructions
    final markers = [
      'Thinking:',
      'Analysis:',
      'Step 1:',
      'Step 2:',
      'Step 3:',
      'Step 4:',
      '1.',
      '2.',
      '3.',
      '4.',
      'As Maya,',
      'According to the system prompt,',
    ];

    String cleaned = response;
    for (final marker in markers) {
      if (cleaned.contains(marker)) {
        cleaned = cleaned.replaceAll(marker, '').trim();
      }
    }

    return cleaned;
  }

  String _ensureHumanLikeResponse(String aiMessage, String userMessage) {
    final userMsg = userMessage.toLowerCase();
    final aiMsg = aiMessage.toLowerCase();

    // Check if response is too generic or doesn't acknowledge the user's issue
    if (_isGenericResponse(aiMsg)) {
      return _getSmartFallback(userMessage);
    }

    // Ensure the response acknowledges the user's specific problem
    if (!_acknowledgesUserIssue(aiMsg, userMsg)) {
      final fallback = _getSmartFallback(userMessage);
      return fallback;
    }

    return aiMessage;
  }

  bool _isGenericResponse(String message) {
    final genericPatterns = [
      'how can i help you',
      'what can i help you with',
      'please let me know',
      'feel free to ask',
      'i\'m here to help',
      'how may i assist you',
    ];

    return genericPatterns.any((pattern) => message.contains(pattern));
  }

  bool _acknowledgesUserIssue(String aiMessage, String userMessage) {
    // Check if AI response actually addresses what user said
    final userWords = userMessage.split(' ');
    final relevantWords = userWords.where((word) => word.length > 3).take(3);

    int matches = 0;
    for (final word in relevantWords) {
      if (aiMessage.contains(word)) {
        matches++;
      }
    }

    return matches >= 1; // At least one relevant word should be acknowledged
  }

  String _getSmartFallback(String userMessage) {
    final msg = userMessage.toLowerCase().trim();

    // Handle greetings
    if (_containsAny(msg, [
      'hi',
      'hello',
      'hey',
      'good morning',
      'good afternoon',
    ])) {
      return "Hi there! 👋 I'm Maya from Choice Property. What can I help you with today?";
    }

    // Handle thanks
    if (_containsAny(msg, ['thank', 'thanks', 'appreciate'])) {
      return "You're welcome! 😊 Is there anything else I can help you with?";
    }

    // Handle goodbye
    if (_containsAny(msg, ['bye', 'goodbye', 'see you', 'later'])) {
      return "Take care! 👋 Feel free to reach out if you need any help with properties!";
    }

    // **BOOKING ISSUES**
    if (_containsAny(msg, ['booking', 'booked', 'reservation'])) {
      if (_containsAny(msg, [
        'not reviewed',
        'not approved',
        'pending',
        'waiting',
        'not been reviewed',
      ])) {
        return "I understand your booking hasn't been reviewed yet - that's frustrating! Our team usually processes bookings within 24 hours. Could you share the property name or booking reference so I can check the status for you?";
      }
      if (_containsAny(msg, ['no response', 'not responding', 'no reply'])) {
        return "You haven't heard back about your booking? That's not right. Which property did you book? I'll contact them directly for you.";
      }
      return "I'd be happy to help with your booking! What exactly is the issue you're facing?";
    }

    // **PAYMENT ISSUES**
    if (_containsAny(msg, ['paid', 'payment', 'money', 'transaction'])) {
      if (_containsAny(msg, [
        'no confirmation',
        'not confirmed',
        'didnt get',
        'no receipt',
      ])) {
        return "That's worrying that you didn't get a confirmation after payment! Let me check what happened. Do you have the transaction reference or which property you paid for?";
      }
      if (_containsAny(msg, ['failed', 'declined', 'not going through'])) {
        return "Payment failures are really frustrating! Could you tell me which payment method you used and for which property? I'll help figure this out.";
      }
      return "I understand you're having payment issues. Could you tell me exactly what's happening with the payment?";
    }

    // **COMMUNICATION ISSUES**
    if (_containsAny(msg, [
      'no response',
      'not responding',
      'no reply',
      'ignoring',
      'ghosting',
    ])) {
      if (_containsAny(msg, ['owner', 'landlord', 'agent'])) {
        return "I'm sorry the property owner isn't responding to you - that's not acceptable. Which property are you trying to contact? I'll reach out to them directly on your behalf.";
      }
      return "I understand you're not getting responses. That's really frustrating. Who exactly should be responding to you? I'll help follow up.";
    }

    // **TECHNICAL ISSUES**
    if (_containsAny(msg, ['app', 'application', 'website'])) {
      if (_containsAny(msg, [
        'crash',
        'freeze',
        'not working',
        'bug',
        'error',
      ])) {
        return "That's really annoying when the app isn't working properly! Could you tell me what you were doing when it crashed? This will help our tech team fix it faster.";
      }
      if (_containsAny(msg, ['login', 'sign in', 'password'])) {
        return "Having trouble accessing your account? Let's get you sorted. Are you having issues with your password or is the app not recognizing your account?";
      }
    }

    // **PROPERTY SEARCH & AVAILABILITY**
    if (_containsAny(msg, ['search', 'find', 'looking for'])) {
      if (_containsAny(msg, ['property', 'house', 'apartment', 'rental'])) {
        return "I understand you're having trouble finding the right property. What location are you looking in and what's your budget range? I can help refine your search.";
      }
    }

    if (_containsAny(msg, ['available', 'availability', 'still available'])) {
      return "Good question about availability! Which property are you asking about? Share the name or link and I'll check if it's still available for you.";
    }

    // **PROPERTY INFORMATION**
    if (_containsAny(msg, [
      'property',
      'details',
      'information',
      'wrong',
      'incorrect',
    ])) {
      return "Property details should always be accurate. Which property has the wrong information and what specifically needs to be corrected? I'll report this to our listings team.";
    }

    // **GENERAL PROPERTY QUESTIONS**
    if (_containsAny(msg, ['rent', 'price', 'cost', 'how much'])) {
      return "I can help with pricing information! Which property are you asking about and what specific details do you need to know?";
    }

    // **DEFAULT - Still helpful and engaging**
    return "Thanks for reaching out! I want to make sure I help you with exactly what you need. Could you tell me a bit more about what you're looking for or what issue you're facing?";
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  Future<bool> testConnection() async {
    try {
      final response = await getAIResponse('Test connection', []);
      return response.isNotEmpty && !response.contains('error');
    } catch (e) {
      return false;
    }
  }
}
