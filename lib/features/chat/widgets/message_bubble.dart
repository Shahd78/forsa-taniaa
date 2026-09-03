import 'package:flutter/material.dart';

import '../../../core/styles/app_colors.dart';
import '../../../core/styles/app_text_styles.dart';

class MessageBubble extends StatelessWidget {
  final String text;
  final bool isMine;

  const MessageBubble({
    super.key,
    required this.text,
    required this.isMine,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    
    final mineColor = AppColors.primary;

    
    final otherColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1E8E8);

    final otherTextColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    return Align(
      alignment: isMine
          ? Alignment.centerRight
          : Alignment.centerLeft,

      child: Container(
        margin: const EdgeInsets.symmetric(
          vertical: 4,
          horizontal: 12,
        ),

        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),

        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width * 0.7,
        ),

        decoration: BoxDecoration(
          color: isMine
              ? mineColor
              : otherColor,

          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),

            bottomLeft:
                Radius.circular(isMine ? 16 : 4),

            bottomRight:
                Radius.circular(isMine ? 4 : 16),
          ),
        ),

        child: Text(
          text,

          style: AppTextStyles.body.copyWith(
            color: isMine
                ? Colors.white
                : otherTextColor,
          ),
        ),
      ),
    );
  }
}