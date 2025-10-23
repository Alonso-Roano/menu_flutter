import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:menuchat/features/chat/models/chat_message.dart';
import 'package:menuchat/features/chat/services/chat_api_service.dart';
import 'package:menuchat/features/chat/widgets/chat_input_bar.dart';
import 'package:menuchat/features/chat/widgets/loading_bubble.dart';
import 'package:menuchat/features/chat/widgets/message_bubble.dart';
import 'package:menuchat/features/chat/widgets/typing_message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const ChatScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ChatApiService _apiService = ChatApiService();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  static const String _storageKey = 'chat_messages';

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final storedData = prefs.getStringList(_storageKey);

    if (storedData != null && storedData.isNotEmpty) {
      final loadedMessages = storedData
          .map((jsonString) => ChatMessage.fromJson(json.decode(jsonString)))
          .toList();

      setState(() {
        _messages.addAll(loadedMessages);
      });
    } else {
      _addBotMessage(
        "¡Hola! Soy el asistente del menú. ¿Qué te gustaría saber?",
        markAsFinished: true,
      );
    }
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedMessages =
        _messages.map((msg) => json.encode(msg.toJson())).toList();
    await prefs.setStringList(_storageKey, encodedMessages);
  }

  void _addBotMessage(String text, {bool markAsFinished = false}) {
    setState(() {
      _messages.insert(
        0,
        ChatMessage(
          text: text,
          isUser: false,
          timestamp: DateTime.now(),
          hasFinishedTyping: markAsFinished,
        ),
      );
    });
    _saveMessages();
  }

  void _markMessageAsTyped(String messageId) {
    final index = _messages.indexWhere((msg) => msg.id == messageId);
    if (index != -1) {
      setState(() {
        _messages[index].hasFinishedTyping = true;
      });
      _saveMessages();
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.insert(
        0,
        ChatMessage(
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
          hasFinishedTyping: true,
        ),
      );
      _isLoading = true;
    });
    _controller.clear();
    _saveMessages();

    try {
      final botResponse = await _apiService.askQuestion(text);
      setState(() => _isLoading = false);
      _addBotMessage(botResponse);
    } catch (e) {
      setState(() => _isLoading = false);
      _addBotMessage(
        "Lo siento, algo salió mal al procesar tu solicitud.",
        markAsFinished: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente de Menú'),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.wb_sunny_outlined
                  : Icons.nightlight_round,
            ),
            tooltip: widget.isDarkMode ? 'Modo claro' : 'Modo oscuro',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(16.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                if (message.isUser) {
                  return MessageBubble(message: message);
                }
                if (message.hasFinishedTyping) {
                  return MessageBubble(message: message);
                } else {
                  return TypingMessageBubble(
                    key: Key(message.id),
                    fullText: message.text,
                    onTypingComplete: () => _markMessageAsTyped(message.id),
                  );
                }
              },
            ),
          ),
          if (_isLoading) const LoadingBubble(),
          ChatInputBar(
            controller: _controller,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}
