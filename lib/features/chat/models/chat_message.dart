import 'package:flutter/material.dart';

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  bool hasFinishedTyping;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.hasFinishedTyping = false,
  }) : id = UniqueKey().toString();

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
        'hasFinishedTyping': hasFinishedTyping,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        text: json['text'],
        isUser: json['isUser'],
        timestamp: DateTime.parse(json['timestamp']),
        hasFinishedTyping: json['hasFinishedTyping'],
      );
}
