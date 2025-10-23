import 'dart:async';
import 'package:flutter/material.dart';

class TypingMessageBubble extends StatefulWidget {
  final String fullText;
  final VoidCallback onTypingComplete;

  const TypingMessageBubble({
    super.key,
    required this.fullText,
    required this.onTypingComplete,
  });

  @override
  State<TypingMessageBubble> createState() => _TypingMessageBubbleState();
}

class _TypingMessageBubbleState extends State<TypingMessageBubble> {
  String _displayedText = "";
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    const typingSpeed = Duration(milliseconds: 30); 

    _timer = Timer.periodic(typingSpeed, (timer) {
      if (_currentIndex < widget.fullText.length) {
        setState(() {
          _currentIndex++;
          _displayedText = widget.fullText.substring(0, _currentIndex);
        });
      } else {
        _timer?.cancel();
        widget.onTypingComplete();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: RichText(
          text: TextSpan(
            text: _displayedText,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w400,
              fontSize: 15,
              fontFamily: 'Roboto',
            ),
            children: const [
              TextSpan(
                text: "▍",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}