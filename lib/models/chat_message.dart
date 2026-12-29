class ChatMessage {
  final int id;
  final String sender;
  final String message;
  final String? language;
  final String? emotion;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.message,
    this.language,
    this.emotion,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as int,
        sender: json['sender'] as String,
        message: json['message'] as String,
        language: json['language'] as String?,
        emotion: json['emotion'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  bool get isUser => sender.toLowerCase() == 'user';
}
