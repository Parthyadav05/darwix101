import 'package:flutter/material.dart';

class TokenUsageChip extends StatelessWidget {
  final int promptTokens;
  final int completionTokens;

  const TokenUsageChip({
    super.key,
    required this.promptTokens,
    required this.completionTokens,
  });

  @override
  Widget build(BuildContext context) {
    if (promptTokens == 0 && completionTokens == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.token_outlined, size: 12, color: Colors.white70),
          const SizedBox(width: 4),
          Text(
            '$promptTokens / $completionTokens',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
