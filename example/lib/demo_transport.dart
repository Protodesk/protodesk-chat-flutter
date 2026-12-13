import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:protodesk_chat/protodesk_chat.dart';

import 'demo_help.dart';

const _appId = 'chat_test_abcdefghijklmnopqrstuvwxyz';
final _origin = Uri.parse('https://demo.invalid');
typedef _Json = Map<String, dynamic>;

Future<ProtodeskChatClient> createDemoClient() async {
  final photo = await rootBundle.load('assets/store.png');
  final receipt = await rootBundle.load('assets/receipt.pdf');
  final transport = DemoTransport([
    ChatAttachmentSource(
      filename: 'Store screenshot.png',
      contentType: 'image/png',
      bytes: Uint8List.sublistView(photo),
    ),
    ChatAttachmentSource(
      filename: 'Receipt-Dec-13.pdf',
      contentType: 'application/pdf',
      bytes: Uint8List.sublistView(receipt),
    ),
  ]);
  return initializeChat(
    ChatClientOptions(
      publicChatAppId: _appId,
      baseUrl: _origin,
      transport: transport,
      attachmentTransport: transport,
      attachmentStorageOrigins: {_origin},
    ),
  );
}

/// All requests, file transfers and realtime events stay in this process.
class DemoTransport implements ChatTransport, ChatAttachmentTransport {
  final List<ChatAttachmentSource> samples;
  DemoTransport(this.samples) {
    for (final (id, subject, question, answer, days) in [
      (
        'sync',
        'Sync receipt history',
        'Can I see receipts on my other phone?',
        'Your receipts sync automatically to your account.',
        14,
      ),
      (
        'bluetooth',
        'Bluetooth pairing',
        'Why is my printer offline?',
        'Keep your RPP02N printer powered on nearby.',
        10,
      ),
      (
        'logo',
        'Add a store logo',
        'How can I put a logo on receipts?',
        'Upload a logo image under Store profile.',
        7,
      ),
      (
        'width',
        'Printer paper width',
        'Can I use a wider roll?',
        'Choose 58 mm or 80 mm under Printer.',
        5,
      ),
    ]) {
      _addChat(id, subject, days);
      _addMessage(id, question);
      _addMessage(id, answer, agent: true);
      _chats[id]!.addAll({'status': 'resolved', 'ratingAvailable': true});
    }
    _addChat('plan', 'Unlimited plan sync', 0);
    _addMessage('plan', 'Can I use two devices?');
    _addMessage('plan', 'Yes, sign in with the same email.', agent: true);
  }
  final _chats = <String, _Json>{};
  final _history = <String, List<_Json>>{};
  final _files = <String, Uint8List>{};
  final _metadata = <String, _Json>{};
  final _pending = <Timer>{};
  _DemoSocket? _socket;
  int _sequence = 0;
  void _addChat(String id, String subject, int days) {
    final at = DateTime.now()
        .toUtc()
        .subtract(Duration(days: days, minutes: 10))
        .toIso8601String();
    _chats[id] = {
      'id': id,
      'subject': subject,
      'status': 'open',
      'unreadCount': 0,
      'createdAt': at,
      'updatedAt': at,
    };
    _history[id] = [];
  }

  _Json _file(String id) => {
    'id': id,
    ..._metadata[id]!,
    'sizeBytes': _files[id]!.length,
    'status': 'ready',
  };
  _Json _addMessage(
    String id,
    String text, {
    bool agent = false,
    String? clientId,
    List<_Json> files = const [],
  }) {
    final chat = _chats[id]!;
    final at = clientId == null && _socket == null
        ? DateTime.parse(
            chat['updatedAt'],
          ).add(const Duration(minutes: 1)).toIso8601String()
        : DateTime.now().toUtc().toIso8601String();
    final message = <String, dynamic>{
      'id': 'msg_${++_sequence}',
      'conversationId': id,
      'body': text,
      'sender': agent ? 'agent' : 'endUser',
      if (agent) 'agentName': 'Alex',
      'status': 'delivered',
      'createdAt': at,
      'updatedAt': at,
      'clientMessageId': clientId,
      'attachments': files,
    };
    _history[id]!.add(message);
    chat.addAll({
      'preview': text.isEmpty ? 'Attachment' : text.replaceAll('**', ''),
      'updatedAt': at,
    });
    return message;
  }

  void _reply(String id, List<dynamic> files) {
    final types = files.map(
      (file) => _metadata[file]?['contentType'] as String?,
    );
    final resolved =
        id == 'plan' &&
        types.contains('application/pdf') &&
        types.any((type) => type?.startsWith('image/') == true);
    late final Timer timer;
    timer = Timer(Duration(seconds: resolved ? 4 : 1), () {
      _pending.remove(timer);
      final reply = _addMessage(
        id,
        resolved
            ? 'All synced! Unlimited is active.'
            : id == 'plan'
            ? 'Could you send your Store screenshot and receipt PDF?'
            : 'Thanks for your message! Is there anything else I can help with?',
        agent: true,
      );
      _socket?.emit({
        'type': 'realtime.event',
        'cursor': reply['id'],
        'event': {
          'id': reply['id'],
          'type': 'message.created',
          'data': {'schemaVersion': 1, 'message': reply},
        },
      });
      if (resolved) {
        final chat = _chats[id]!
          ..addAll({'status': 'resolved', 'ratingAvailable': true});
        final cursor = 'resolved_${++_sequence}';
        _socket?.emit({
          'type': 'realtime.event',
          'cursor': cursor,
          'event': {
            'id': cursor,
            'type': 'conversation.resolved',
            'data': {'schemaVersion': 1, 'conversation': chat},
          },
        });
      }
    });
    _pending.add(timer);
  }

  ChatResponse _page(Iterable<_Json> rows) => ChatResponse(200, {
    'data': rows.map((row) => Map.of(row)).toList(),
    'hasMore': false,
    'nextCursor': null,
  });
  @override
  Future<ChatResponse> request(
    String method,
    Uri uri,
    Map<String, String> headers,
    _Json? body,
  ) async {
    final parts = uri.pathSegments;
    final last = parts.last;
    final expiry = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 1))
        .toIso8601String();
    if (parts.contains('sessions')) {
      return ChatResponse(201, {
        'accessToken': 'demo',
        'refreshToken': 'demo',
        'accessExpiresAt': expiry,
      });
    }
    if (parts.contains('help-center')) return demoHelp(uri);
    if (parts.contains('attachments')) {
      if (last == 'uploads') {
        final id = 'file_${++_sequence}';
        _metadata[id] = {
          'filename': body!['filename'],
          'contentType': body['contentType'],
        };
        return ChatResponse(201, {
          'attachmentId': id,
          'uploadId': id,
          'url': '$_origin/$id',
          'method': 'PUT',
          'expiresAt': expiry,
          'headers': {'Content-Type': body['contentType']},
        });
      }
      final id = parts[parts.length - 2];
      if (last == 'complete') return ChatResponse(200, _file(id));
      if (last == 'download') {
        return ChatResponse(200, {'url': '$_origin/$id', 'expiresAt': expiry});
      }
    }
    final unread = _chats.values.fold<int>(
      0,
      (sum, c) => sum + (c['unreadCount'] as int),
    );
    switch (last) {
      case 'bootstrap':
        return ChatResponse(200, {
          'identity': {'kind': 'anonymous', 'locale': 'en'},
          'configuration': {
            'publicChatAppId': _appId,
            'name': 'Proto Print',
            'appearance': {'primaryColor': '#00A5D1'},
            'preChatForm': {'enabled': false, 'fields': []},
            'helpCenter': {
              'enabled': true,
              'name': 'Help',
              'defaultLocale': 'en',
            },
            'widget': {
              'headerTitle': 'How can we help?',
              'greeting': 'Hi Sam! How can we help?',
              'links': [],
              'routingChoices': [],
            },
          },
          'capabilities': {
            'attachments': true,
            'helpCenter': true,
            'multipleConversations': true,
          },
          'unreadCount': unread,
        });
      case 'ticket':
        return const ChatResponse(201, {'ticket': 'demo'});
      case 'contact':
        return const ChatResponse(200, {
          'email': '',
          'dismissed': true,
          'canRequest': false,
        });
      case 'conversations':
        if (method == 'POST') {
          final id = 'chat_${++_sequence}';
          _addChat(id, body?['subject'] ?? 'New conversation', 0);
          return ChatResponse(201, Map.of(_chats[id]!));
        }
        return _page(
          _chats.values.toList()
            ..sort((a, b) => b['updatedAt'].compareTo(a['updatedAt'])),
        );
    }
    if (_chats.containsKey(last)) {
      return ChatResponse(200, Map.of(_chats[last]!));
    }
    final id = parts[parts.length - 2];
    switch (last) {
      case 'messages':
        final history = _history[id]!;
        if (method == 'GET') return _page(history);
        final clientId = body!['clientMessageId'] as String;
        for (final message in history) {
          if (message['clientMessageId'] == clientId) {
            return ChatResponse(201, message);
          }
        }
        final message = _addMessage(
          id,
          body['body'] ?? '',
          clientId: clientId,
          files: [for (final file in body['attachmentIds'] ?? []) _file(file)],
        );
        _reply(id, body['attachmentIds'] ?? const []);
        return ChatResponse(201, message);
      case 'rating':
        final score = _chats[id]!['rating'] ??= body!['rating'];
        return ChatResponse(200, {'rating': score});
      case 'read':
        _chats[id]!['unreadCount'] = 0;
        return ChatResponse(200, {
          'conversationId': id,
          'unreadCount': 0,
          'throughMessageId': body?['throughMessageId'],
          'readAt': DateTime.now().toUtc().toIso8601String(),
        });
    }
    return const ChatResponse(204, {});
  }

  @override
  Future<ChatSocket> connect(Uri uri) async => _socket = _DemoSocket();
  @override
  Future<void> upload(
    Uri url,
    String contentType,
    Uint8List bytes,
    ChatTransferCancellation cancel,
    void Function(int) onProgress,
  ) async {
    cancel.check();
    // Make progress visible even though the demo never contacts a server.
    for (var i = 1; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 90));
      cancel.check();
      onProgress(bytes.length * i ~/ 6);
    }
    _files[url.pathSegments.last] = Uint8List.fromList(bytes);
    onProgress(bytes.length);
  }

  @override
  Future<Uint8List> download(
    Uri url,
    int maxBytes,
    ChatTransferCancellation cancel,
  ) async {
    cancel.check();
    return Uint8List.fromList(_files[url.pathSegments.last]!);
  }

  @override
  void close() {
    for (final timer in _pending) {
      timer.cancel();
    }
    _socket?.close();
    _files.clear();
  }
}

class _DemoSocket implements ChatSocket {
  final _frames = StreamController<Object?>();
  Timer? _heartbeat;

  @override
  Stream<Object?> get frames => _frames.stream;
  @override
  int? get closeCode => null;
  void emit(_Json data) {
    if (!_frames.isClosed) {
      _frames.add(jsonEncode({'protocolVersion': 1, ...data}));
    }
  }

  @override
  void send(String frame) {
    if (jsonDecode(frame)['type'] == 'realtime.resume') {
      emit({'type': 'realtime.ready', 'cursor': 'demo'});
      // Match the server's keepalive so quiet chats don't hit the SDK's
      // 75-second receive timeout during a walkthrough.
      _heartbeat ??= Timer.periodic(const Duration(seconds: 30), (_) {
        emit({'type': 'realtime.heartbeat'});
      });
    }
  }

  @override
  Future<void> close() async {
    _heartbeat?.cancel();
    unawaited(_frames.close());
  }
}
