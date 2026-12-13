import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat_ui.dart';

import '../support/fake_transport.dart';
import 'attachments_test.dart' as fixtures;
import 'attachment_persistence_test.dart' show PrivateFiles;
import 'persistence_test.dart' show SecureMemory;

void main() {
  testWidgets(
    'composer waits for validation, freezes lost-response retry, and shows attachment history',
    (tester) async {
      final transport = FakeTransport();
      final binary = fixtures.BinaryTransport()..barrier = Completer();
      var sends = 0;
      transport.handler = (call) async {
        if (call.uri.path.endsWith('/uploads')) {
          return ChatResponse(201, fixtures.capability());
        }
        if (call.uri.path.endsWith('/complete')) {
          return ChatResponse(200, fixtures.readyAttachment());
        }
        if (call.uri.path.endsWith('/messages') && call.method == 'POST') {
          if (++sends == 1) {
            throw const ProtodeskChatException(
              'chat.network_unavailable',
              retryable: true,
            );
          }
          return ChatResponse(201, {
            ...message(
              text: call.body!['body'] as String,
              clientId: call.body!['clientMessageId'] as String,
            ),
            'attachments': [fixtures.readyAttachment()],
          });
        }
        return transport.respond(call);
      };
      final client = await initializeChat(
        ChatClientOptions(
          publicChatAppId: appId,
          baseUrl: Uri.parse('https://api.example.test'),
          transport: transport,
          attachmentTransport: binary,
          attachmentStorageOrigins: {Uri.parse('https://storage.example.test')},
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            initialSection: ChatMessengerSection.messages,
            client: client,
            attachmentPicker: () async => fixtures.source(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      transport.sockets.single.emit('realtime.ready', {'cursor': 'boundary'});
      await tester.pumpAndSettle();
      expect(client.connectionState, ChatConnectionState.connected);
      await tester.tap(find.byKey(const ValueKey('conv_test')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'With a file');
      await tester.tap(find.byTooltip('Attach file'));
      await tester.pump();
      await tester.pump();
      expect(find.text('note.txt'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byTooltip('Send'),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed,
        isNull,
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      binary.barrier!.complete();
      await tester.pumpAndSettle();
      expect(find.text('3 B'), findsOneWidget);
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
      expect(find.text('Discard attachment draft'), findsOneWidget);
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      final posts = transport.calls
          .where((c) => c.method == 'POST' && c.uri.path.endsWith('/messages'))
          .toList();
      expect(posts, hasLength(2));
      expect(posts[0].body, posts[1].body);
      expect(posts[1].body!['attachmentIds'], ['att_1']);
      expect(find.bySemanticsLabel('Open note.txt, 3 B'), findsOneWidget);
      expect(client.attachments.uploads, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await client.dispose();
    },
  );
  testWidgets('late picker result after logout cannot initiate upload', (
    tester,
  ) async {
    final transport = FakeTransport();
    final client = await makeClient(transport);
    final picker = Completer<ChatAttachmentSource?>();
    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(
          initialSection: ChatMessengerSection.messages,
          client: client,
          attachmentPicker: () => picker.future,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conv_test')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Attach file'));
    await tester.pump();
    await client.logout();
    await tester.pumpAndSettle();
    picker.complete(fixtures.source());
    await tester.pumpAndSettle();
    expect(
      transport.calls.where((c) => c.uri.path.endsWith('/uploads')),
      isEmpty,
    );
    expect(find.text('note.txt'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await client.dispose();
  });
  testWidgets('a ready image shows inline and opens without a second download', (
    tester,
  ) async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
    );
    final transport = FakeTransport();
    var downloads = 0;
    final attachment = {
      ...fixtures.readyAttachment(),
      'contentType': 'image/png',
      'filename': 'photo.png',
      'sizeBytes': png.length,
    };
    transport.handler = (call) async {
      if (call.uri.path.endsWith('/download')) {
        downloads++;
        return ChatResponse(200, fixtures.capability());
      }
      if (call.method == 'GET' && call.uri.path.endsWith('/messages')) {
        return ChatResponse(200, {
          'data': [
            {
              ...message(),
              'attachments': [attachment],
            },
          ],
          'hasMore': false,
        });
      }
      return transport.respond(call);
    };
    final client = await initializeChat(
      ChatClientOptions(
        publicChatAppId: appId,
        baseUrl: Uri.parse('https://api.example.test'),
        transport: transport,
        attachmentTransport: _PngTransport(png),
        attachmentStorageOrigins: {Uri.parse('https://storage.example.test')},
      ),
    );
    final saved = <Uint8List>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(
          initialSection: ChatMessengerSection.messages,
          client: client,
          attachmentOptions: ChatAttachmentOptions(
            onSaveImage: (file, bytes) async {
              if (file.filename == 'photo.png') saved.add(bytes);
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    transport.sockets.single.emit('realtime.ready', {'cursor': 'boundary'});
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conv_test')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('attachment-image-att_1')),
      findsOneWidget,
    );
    expect(find.textContaining('photo.png ·'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('attachment-image-att_1')));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(saved, isEmpty);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved.single, orderedEquals(png));
    expect(find.text('Saved'), findsOneWidget);
    expect(downloads, 1);
    await client.logout();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('attachment-image-att_1')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await client.dispose();
  });
  testWidgets('a team video is a play card that downloads only when tapped', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final transport = FakeTransport();
    final bytes = Completer<Uint8List>();
    var downloads = 0;
    final video = {
      ...fixtures.readyAttachment(),
      'contentType': 'video/quicktime',
      'filename': 'image_picker_524EF43C-AA13-473F-9A57-1C2D3E4F5A6B.mov',
      'sizeBytes': 3355443,
    };
    transport.handler = (call) async {
      if (call.uri.path.endsWith('/download')) {
        downloads++;
        return ChatResponse(200, fixtures.capability());
      }
      if (call.method == 'GET' && call.uri.path.endsWith('/messages')) {
        return ChatResponse(200, {
          'data': [
            {
              ...message(text: ''),
              'sender': 'agent',
              'attachments': [video],
            },
          ],
          'hasMore': false,
        });
      }
      return transport.respond(call);
    };
    final client = await initializeChat(
      ChatClientOptions(
        publicChatAppId: appId,
        baseUrl: Uri.parse('https://api.example.test'),
        transport: transport,
        attachmentTransport: _HeldTransport(bytes.future),
        attachmentStorageOrigins: {Uri.parse('https://storage.example.test')},
      ),
    );
    final opened = <(String, int)>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: ChatLocalizations.localizationsDelegates,
        supportedLocales: ChatLocalizations.supportedLocales,
        home: ChatScreen(
          initialSection: ChatMessengerSection.messages,
          client: client,
          onOpenAttachment: (attachment, data) async =>
              opened.add((attachment.id, data.length)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    transport.sockets.single.emit('realtime.ready', {'cursor': 'boundary'});
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conv_test')));
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('attachment-video-att_1'));
    expect(card, findsOneWidget);
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('3,2 MB'), findsOneWidget);
    expect(find.textContaining('image_picker'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp(r'^Putar video, 3,2 MB')),
      findsOneWidget,
    );
    expect(downloads, 0);

    await tester.tap(card);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('attachment-opening-att_1')),
      findsOneWidget,
    );
    await tester.tap(card);
    await tester.pump();
    expect(downloads, 1);

    bytes.complete(Uint8List(3355443));
    await tester.pumpAndSettle();
    expect(opened, [('att_1', 3355443)]);
    expect(
      find.byKey(const ValueKey('attachment-opening-att_1')),
      findsNothing,
    );
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
    await client.dispose();
  });
  testWidgets('without a host player a team video stays visible but inert', (
    tester,
  ) async {
    final transport = FakeTransport();
    transport.handler = (call) async {
      if (call.method == 'GET' && call.uri.path.endsWith('/messages')) {
        return ChatResponse(200, {
          'data': [
            {
              ...message(text: ''),
              'sender': 'agent',
              'attachments': [
                {
                  ...fixtures.readyAttachment(),
                  'contentType': 'video/mp4',
                  'filename': 'cara.mp4',
                },
              ],
            },
          ],
          'hasMore': false,
        });
      }
      return transport.respond(call);
    };
    final client = await initializeChat(
      ChatClientOptions(
        publicChatAppId: appId,
        baseUrl: Uri.parse('https://api.example.test'),
        transport: transport,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(
          initialSection: ChatMessengerSection.messages,
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    transport.sockets.single.emit('realtime.ready', {'cursor': 'boundary'});
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conv_test')));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('attachment-video-att_1'));
    expect(card, findsOneWidget);
    await tester.tap(card);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('attachment-opening-att_1')),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
    await client.dispose();
  });
  testWidgets('downloaded image preview closes and clears on logout', (
    tester,
  ) async {
    final transport = FakeTransport();
    final binary = fixtures.BinaryTransport();
    final attachment = {
      ...fixtures.readyAttachment(),
      'contentType': 'image/png',
      'filename': 'image.png',
    };
    transport.handler = (call) async {
      if (call.uri.path.endsWith('/download')) {
        return ChatResponse(200, fixtures.capability());
      }
      if (call.method == 'GET' && call.uri.path.endsWith('/messages')) {
        return ChatResponse(200, {
          'data': [
            {
              ...message(),
              'attachments': [attachment],
            },
          ],
          'hasMore': false,
        });
      }
      return transport.respond(call);
    };
    final client = await initializeChat(
      ChatClientOptions(
        publicChatAppId: appId,
        baseUrl: Uri.parse('https://api.example.test'),
        transport: transport,
        attachmentTransport: binary,
        attachmentStorageOrigins: {Uri.parse('https://storage.example.test')},
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(
          initialSection: ChatMessengerSection.messages,
          client: client,
        ),
      ),
    );
    await tester.pumpAndSettle();
    transport.sockets.single.emit('realtime.ready', {'cursor': 'boundary'});
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conv_test')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('image.png'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await client.logout();
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.text('image.png'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await client.dispose();
  });
  testWidgets(
    'offline attachment selection survives screen disposal and process restart',
    (tester) async {
      final files = PrivateFiles(), storage = SecureMemory();
      final transports = <FakeTransport>[];
      Future<ProtodeskChatClient> start() {
        final transport = FakeTransport();
        transports.add(transport);
        return initializeChat(
          ChatClientOptions(
            publicChatAppId: appId,
            baseUrl: Uri.parse('https://api.example.test'),
            transport: transport,
            storage: storage,
            identityKey: 'account',
            identityTokenProvider: () async => 'token',
            attachmentPersistence:
                ChatAttachmentPersistencePolicy.managedPrivateCopy,
            attachmentFileStore: files,
            attachmentStorageOrigins: {
              Uri.parse('https://storage.example.test'),
            },
          ),
        );
      }

      var client = await start();
      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            initialSection: ChatMessengerSection.messages,
            client: client,
            attachmentPicker: () async => fixtures.source(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('conv_test')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Attach file'));
      await tester.pumpAndSettle();
      expect(find.text('note.txt'), findsOneWidget);
      expect(find.text('Queued'), findsOneWidget);
      expect(files.files, hasLength(1));
      await tester.pumpWidget(const SizedBox());
      await client.dispose();
      client = await start();
      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            initialSection: ChatMessengerSection.messages,
            client: client,
            attachmentPicker: () async => fixtures.source(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('conv_test')));
      await tester.pumpAndSettle();
      expect(find.text('note.txt'), findsOneWidget);
      expect(
        transports
            .expand((t) => t.calls)
            .where((c) => c.uri.path.endsWith('/uploads')),
        isEmpty,
      );
      await tester.tap(find.byTooltip('Remove attachment'));
      await tester.pumpAndSettle();
      expect(find.text('note.txt'), findsNothing);
      expect(files.files, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await client.dispose();
    },
  );
}

class _PngTransport extends fixtures.BinaryTransport {
  _PngTransport(this.png);
  final Uint8List png;
  @override
  Future<Uint8List> download(
    Uri url,
    int maxBytes,
    ChatTransferCancellation cancel,
  ) async => png;
}

class _HeldTransport extends fixtures.BinaryTransport {
  _HeldTransport(this.bytes);
  final Future<Uint8List> bytes;
  @override
  Future<Uint8List> download(
    Uri url,
    int maxBytes,
    ChatTransferCancellation cancel,
  ) => bytes;
}
