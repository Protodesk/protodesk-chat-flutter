import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat.dart';
import 'package:protodesk_chat_example/demo_transport.dart';
import 'package:protodesk_chat_example/main_demo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'sample Help, file downloads and ratings use the local transport',
    () async {
      final client = await createDemoClient();
      addTearDown(client.dispose);
      final ready = client.connectionStates.firstWhere(
        (state) => state == ChatConnectionState.connected,
      );
      await client.connect();
      await ready;
      final results = await client.listHelpArticles(query: 'receipt');
      final article = await client.getHelpArticle(results.data.single.id);
      expect(article.title, 'Download a receipt');
      final shipping = await client.listHelpArticles(collectionId: 'shipping');
      expect(shipping.data, hasLength(5));
      expect(
        (await client.getHelpArticle('tracking')).relatedArticles,
        hasLength(4),
      );
      final history = await client.listMessages('photo');
      final photo = history.data
          .expand((message) => message.attachments)
          .single;
      final bytes = await client.attachments.download(photo);
      expect(bytes.length, photo.sizeBytes);
      expect(await client.submitRating('returns', 5), 5);
      expect((await client.getConversation('returns')).rating, 5);
    },
  );

  testWidgets('sample messenger queues a message and receives a local reply', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final client = await createDemoClient();
    await tester.pumpWidget(DemoApp(client: client));
    await tester.pumpAndSettle();
    expect(find.text('Track your order'), findsOneWidget);
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Where is my order?'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Go offline'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Thanks Alex');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Queued'), findsOneWidget);
    await tester.tap(find.byTooltip('Reconnect'));
    // Let the previous socket finish closing outside the widget test clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Queued'), findsNothing);
    expect(
      find.textContaining('Thanks for your message!', findRichText: true),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
