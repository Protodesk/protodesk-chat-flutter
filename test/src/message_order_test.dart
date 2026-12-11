import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat_ui.dart';

import '../support/fake_transport.dart';

void main() {
  testWidgets(
    'a reply that arrived while the messenger was closed shows below the question',
    (tester) async {
      final transport = FakeTransport();
      transport.messages.add({
        ...message(text: 'gimana cara bikin struk', id: 'msg_question'),
        'createdAt': '2026-12-11T18:03:40Z',
        'updatedAt': '2026-12-11T18:03:40Z',
      });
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
      expect(find.text('gimana cara bikin struk'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      // The team answers while the messenger is closed and disconnected.
      transport.messages.insert(0, {
        ...message(text: 'Ketuk tombol +', id: 'msg_answer'),
        'sender': 'agent',
        'createdAt': '2026-12-11T18:05:00Z',
        'updatedAt': '2026-12-11T18:05:00Z',
      });

      unawaited(client.openChat(context, initialConversationId: 'conv_test'));
      await tester.pumpAndSettle();
      final question = tester.getTopLeft(find.text('gimana cara bikin struk'));
      final answer = tester.getTopLeft(find.text('Ketuk tombol +'));
      expect(answer.dy, greaterThan(question.dy));
      expect(
        find.text('Pesan diterima. Balasan akan muncul di sini.'),
        findsNothing,
      );
      expect(
        find.text('Message received. Replies will appear here.'),
        findsNothing,
      );

      await tester.pumpWidget(const SizedBox());
      await client.dispose();
    },
  );
}
