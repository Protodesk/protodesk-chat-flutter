import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat.dart';
import 'package:protodesk_chat_example/demo_transport.dart';

void main() {
  testWidgets('a quiet demo stays connected across receive timeouts', (
    tester,
  ) async {
    final client = await createDemoClient();
    final changes = <ChatConnectionState>[];
    final subscription = client.connectionStates.listen(changes.add);
    try {
      await client.connect();
      await tester.pump();
      expect(client.connectionState, ChatConnectionState.connected);
      changes.clear();
      // Advance the widget test clock past two 75-second receive deadlines.
      await tester.pump(const Duration(seconds: 160));
      expect(changes, isEmpty);
      expect(client.connectionState, ChatConnectionState.connected);
      await client.disconnect();
      await tester.pump();
      expect(client.connectionState, ChatConnectionState.disconnected);
    } finally {
      await subscription.cancel();
      await client.dispose();
    }
  });
}
