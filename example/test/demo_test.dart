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
      final id = await client.getHelpCenter(locale: 'id');
      expect(id.featuredArticles.first.title, 'Pindai bukti pembayaran');
      final results = await client.listHelpArticles(query: 'Unlimited');
      expect(results.data.any((article) => article.id == 'plan'), isTrue);
      final billing = await client.listHelpArticles(collectionId: 'billing');
      expect(billing.data, hasLength(4));
      expect(
        (await client.getHelpArticle('plan')).relatedArticles,
        hasLength(3),
      );
      expect(await client.submitRating('width', 5), 5);
      expect((await client.getConversation('width')).rating, 5);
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
    expect(find.text('Scan a payment proof'), findsOneWidget);
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlimited plan sync'));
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
      find.textContaining(
        'Could you send your Store screenshot',
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets(
    'attach two recent files, open the image and rate the resolved chat',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = await createDemoClient();
      await tester.pumpWidget(DemoApp(client: client));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Messages'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlimited plan sync'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Attach file'));
      await tester.pumpAndSettle();
      expect(find.text('Select files'), findsOneWidget);
      await tester.tap(find.text('Store screenshot.png'));
      await tester.pumpAndSettle();
      expect(find.text('Attach 1 file'), findsOneWidget);
      await tester.tap(find.text('Receipt-Dec-13.pdf'));
      await tester.pumpAndSettle();
      expect(client.attachments.uploads, isEmpty);
      await tester.tap(find.text('Attach 2 files'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 14; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(client.attachments.uploads, hasLength(2));
      await tester.enterText(
        find.byType(TextField),
        'My Store screen and receipt.',
      );
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      final sent = (await client.listMessages(
        'plan',
      )).data.firstWhere((m) => m.attachments.isNotEmpty);
      expect(sent.attachments.map((file) => file.contentType), [
        'image/png',
        'application/pdf',
      ]);
      final photo = sent.attachments.first;
      await tester.tap(find.byKey(ValueKey('attachment-image-${photo.id}')));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      await tester.tap(find.byTooltip('Close').hitTestable());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('How was your experience?'), findsOneWidget);
      await tester.tap(find.byTooltip('5/5'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit rating'));
      await tester.pumpAndSettle();
      expect((await client.getConversation('plan')).rating, 5);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
}
