class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? senderName;
  final bool isAI;
  final bool isSystem;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.senderName,
    this.isAI = false,
    this.isSystem = false,
  });

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      final hour = timestamp.hour.toString().padLeft(2, '0');
      final minute = timestamp.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'senderName': senderName,
      'isAI': isAI,
      'isSystem': isSystem,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      text: json['text'] as String,
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
      senderName: json['senderName'] as String?,
      isAI: json['isAI'] as bool? ?? false,
      isSystem: json['isSystem'] as bool? ?? false,
    );
  }
}
