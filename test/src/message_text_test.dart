import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat_ui.dart';

import '../support/fake_transport.dart';

void main() {
  testWidgets('team replies render markdown; the customer text stays literal', (
    tester,
  ) async {
    final transport = FakeTransport();
    transport.messages.addAll([
      {
        ...message(
          text: '1. Ketuk tombol **+**.\n2. Ketuk *Cetak*.',
          id: 'msg_b',
        ),
        'sender': 'agent',
        'createdAt': '2026-12-11T18:05:00Z',
        'updatedAt': '2026-12-11T18:05:00Z',
      },
      {
        ...message(text: 'pakai **tebal** ya', id: 'msg_a'),
        'createdAt': '2026-12-11T18:03:40Z',
        'updatedAt': '2026-12-11T18:03:40Z',
      },
    ]);
    final client = await makeClient(transport);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (value) {
            context = value;
            return const Scaffold(body: Text('Host'));
          },
        ),
      ),
    );
    unawaited(client.openChat(context, initialConversationId: 'conv_test'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        '1. Ketuk tombol +.\n2. Ketuk Cetak.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.textContaining('**+**', findRichText: true), findsNothing);
    final reply = tester.widget<RichText>(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Ketuk tombol +'),
      ),
    );
    final bold = <String>[];
    reply.text.visitChildren((span) {
      if (span is TextSpan && span.style?.fontWeight == FontWeight.w700) {
        bold.add(span.text ?? '');
      }
      return true;
    });
    expect(bold, ['+']);
    expect(find.text('pakai **tebal** ya'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await client.dispose();
  });
}
