import 'package:flutter/material.dart';

import '../../../core/widgets/custom_button.dart';

class ChatButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const ChatButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      label: 'Chat with seller',
      isLoading: isLoading,
      icon: const Icon(
        Icons.chat_bubble_outline,
        size: 18,
        color: Colors.white,
      ),
      onPressed: onPressed,
    );
  }
}