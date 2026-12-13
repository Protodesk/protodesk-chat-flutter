import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat.dart';
import 'package:protodesk_chat_example/demo_transport.dart';
import 'package:protodesk_chat_example/main_demo.dart';

void main() {
  testWidgets('a quiet demo stays connected across receive timeouts', (
    tester,
  ) async {
    final client = await createDemoClient();
    await tester.pumpWidget(DemoApp(client: client));
    await tester.pumpAndSettle();
    expect(client.connectionState, ChatConnectionState.connected);

    final changes = <ChatConnectionState>[];
    final subscription = client.connectionStates.listen(changes.add);
    addTearDown(subscription.cancel);
    // Advance the widget test clock past two 75-second receive deadlines.
    await tester.pump(const Duration(seconds: 160));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(client.connectionState, ChatConnectionState.connected);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
