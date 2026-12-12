import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:protodesk_chat/protodesk_chat.dart';

const _appId = 'chat_test_abcdefghijklmnopqrstuvwxyz';
final _origin = Uri.parse('https://demo.invalid');
const _receipt = 'Order #2291\nOak shelf × 1\nTotal paid: \$48.00';
const _articles = {
  'tracking': (
    'Track your order',
    'Open **Orders**, select your order and tap **Track shipment**. Tracking can take up to 24 hours to appear.',
  ),
  'returns': (
    'Return an item',
    'Open **Orders** and choose **Start a return** within 30 days of delivery. We’ll email you a shipping label.',
  ),
  'billing': (
    'Download a receipt',
    'Choose an order and tap **Download receipt**. You can also ask our team for a copy in Messages.',
  ),
};
typedef _Json = Map<String, dynamic>;

Future<ProtodeskChatClient> createDemoClient() {
  final transport = DemoTransport();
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
  DemoTransport() {
    _addChat('returns', 'Returning a lamp', 3);
    _addMessage('returns', 'Can I return a lamp I ordered last week?');
    _addMessage(
      'returns',
      'Yes, you have 30 days. I just emailed your return label.',
      agent: true,
    );
    _addMessage('returns', 'Got it. Thank you!');
    _chats['returns']!.addAll({'status': 'resolved', 'ratingAvailable': true});
    _addChat('receipt', 'Receipt for order #2291', 1);
    _addMessage('receipt', 'Could I get a copy of my receipt?');
    _addMessage(
      'receipt',
      'Of course! Here’s your receipt for the oak shelf.',
      agent: true,
      files: [_file('receipt')],
    );
    _addChat('order', 'Where is my order?', 0);
    _addMessage('order', 'I placed an order on Monday.');
    _addMessage(
      'order',
      'I can check that for you. Could you send me the order number?',
      agent: true,
    );
    _addMessage(
      'order',
      'Thanks! Has my oak shelf shipped yet? My order number is #2291.',
    );
    _addMessage(
      'order',
      'Hi Sam! Your shelf shipped yesterday afternoon.',
      agent: true,
    );
    _addMessage(
      'order',
      'It should arrive on Friday. You can track it under **Orders**.',
      agent: true,
    );
    _chats['order']!['unreadCount'] = 2;
  }
  final _chats = <String, _Json>{};
  final _history = <String, List<_Json>>{};
  final _files = <String, Uint8List>{'receipt': utf8.encode(_receipt)};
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
    'filename': 'Receipt-2291.txt',
    'contentType': 'text/plain',
    ...?_metadata[id],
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
      'preview': text.isEmpty ? 'Attachment' : text,
      'updatedAt': at,
    });
    return message;
  }

  void _reply(String id) {
    late final Timer timer;
    timer = Timer(const Duration(seconds: 1), () {
      _pending.remove(timer);
      final reply = _addMessage(
        id,
        'Thanks for your message! Is there anything else I can help with?',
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
    });
    _pending.add(timer);
  }

  ChatResponse _page(Iterable<_Json> rows) => ChatResponse(200, {
    'data': rows.map((row) => Map.of(row)).toList(),
    'hasMore': false,
    'nextCursor': null,
  });
  ChatResponse _help(Uri uri) {
    final locale = uri.queryParameters['locale'] ?? 'en';
    const topic = {
      'id': 'orders',
      'slug': 'orders',
      'name': 'Orders and returns',
    };
    final articles = [
      for (final entry in _articles.entries)
        <String, dynamic>{
          'id': entry.key,
          'slug': entry.key,
          'title': entry.value.$1,
          'excerpt': entry.value.$2.replaceAll('**', ''),
          'collection': topic,
          'locale': 'en',
          'updatedAt': '2026-10-25T00:00:00Z',
          'position': 0,
        },
    ];
    final last = uri.pathSegments.last;
    if (last == 'help-center') {
      return ChatResponse(200, {
        'name': 'Acme Help',
        'description': 'Find answers about your orders, delivery and returns.',
        'defaultLocale': 'en',
        'activeLocale': locale,
        'availableLocales': ['en', 'id'],
        'collections': [
          {
            ...topic,
            'position': 0,
            'articleCount': articles.length,
            'description': 'Shipping, returns and receipts',
          },
        ],
        'featuredArticles': articles,
      });
    }
    if (last == 'articles') {
      final query = (uri.queryParameters['query'] ?? '').toLowerCase();
      return _page(
        articles.where(
          (a) => '${a['title']} ${a['excerpt']}'.toLowerCase().contains(query),
        ),
      );
    }
    return ChatResponse(200, {
      ...articles.firstWhere((a) => a['id'] == last),
      'bodyMarkdown': _articles[last]!.$2,
      'relatedArticles': [],
    });
  }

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
    if (parts.contains('help-center')) return _help(uri);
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
            'name': 'Acme',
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
        _reply(id);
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
    }
  }

  @override
  Future<void> close() async {
    unawaited(_frames.close());
  }
}
