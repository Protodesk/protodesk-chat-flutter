import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat_ui.dart';

void main() {
  test('customer bubbles use the brand colour unless the theme softens them', () {
    final theme = ChatTheme.light(brandColor: const Color(0xFFF5B800));
    expect(ChatBrandColors.customerBubbleOf(theme), (
      theme.colorScheme.primary,
      theme.colorScheme.onPrimary,
    ));

    final brand = theme.extension<ChatBrandColors>()!;
    final soft = theme.copyWith(
      extensions: [
        brand.copyWith(
          customerBubble: const Color(0xFFFCE6A6),
          onCustomerBubble: const Color(0xFF1F1F24),
        ),
      ],
    );
    expect(ChatBrandColors.customerBubbleOf(soft), (
      const Color(0xFFFCE6A6),
      const Color(0xFF1F1F24),
    ));
    // Buttons keep the full brand colour.
    expect(soft.colorScheme.primary, const Color(0xFFF5B800));
  });
}
