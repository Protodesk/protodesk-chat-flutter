import 'package:protodesk_chat/protodesk_chat.dart';

const _topics = {
  'shipping': (
    'Orders and delivery',
    'Track a package, change an order or get help with delivery.',
  ),
  'returns': (
    'Returns and exchanges',
    'Start a return, exchange sizes or check a refund.',
  ),
  'fit': (
    'Sizing and shoe care',
    'Find your fit and keep your sneakers looking new.',
  ),
  'payments': (
    'Payments and billing',
    'Payment methods, gift cards and receipts.',
  ),
  'account': (
    'Your account',
    'Manage your profile, password and saved addresses.',
  ),
};

class _Article {
  const _Article(this.topic, this.title, this.excerpt, this.body);
  final String topic, title, excerpt, body;
}

const _articles = {
  'tracking': _Article(
    'shipping',
    'Track your order',
    'Find your tracking number and see when your shoes will arrive.',
    '''We’ll send you a shipping confirmation as soon as your parcel leaves our warehouse.

## Find your tracking link

1. Open **Account** and choose **Orders**.
2. Select the order you want to check.
3. Tap **Track shipment** to see the latest scan and delivery estimate.

## Tracking hasn’t updated?

It can take **24 hours** for a carrier to scan a new parcel. If the link is still blank after that, send us your order number in Messages.

> Ordered more than one pair? Each parcel has its own tracking link.''',
  ),
  'address': _Article(
    'shipping',
    'Change a delivery address',
    'Update the destination before your parcel ships.',
    'Open **Orders**, select your order and tap **Edit address**. Save your changes before packing begins. If the parcel has shipped, open the tracking link to check the carrier’s redirect options.',
  ),
  'timing': _Article(
    'shipping',
    'Delivery times and costs',
    'Compare standard and express shipping at checkout.',
    'Standard delivery takes **3–5 business days**. Express takes **1–2 business days**. Enter your postcode at checkout to see the delivery date and cost before you pay.',
  ),
  'missing': _Article(
    'shipping',
    'My package says delivered',
    'What to check when your parcel hasn’t arrived.',
    'Check the delivery photo, your front desk and any safe place listed in your delivery preferences. If you still can’t find it, send your order number to our team so we can contact the carrier.',
  ),
  'cancel': _Article(
    'shipping',
    'Cancel an order',
    'See whether your order can still be cancelled.',
    'Choose **Cancel order** on the order details page before packing begins. If packing has started, wait for delivery and request a return instead.',
  ),
  'returns': _Article(
    'returns',
    'Return an item',
    'Request a prepaid label within 30 days of delivery.',
    'Choose **Orders → Start a return**, select the pair and tell us why you’re returning it. Pack unworn shoes in the original box, attach the emailed label and drop the parcel at the carrier.',
  ),
  'exchange': _Article(
    'returns',
    'Exchange for a different size',
    'Reserve a replacement pair in your preferred size.',
    'Select **Exchange** on the order page and pick an available size. We’ll reserve the replacement and email a label. Your new pair ships after the carrier scans your return.',
  ),
  'refund': _Article(
    'returns',
    'Check a refund',
    'Follow your return from inspection to payment.',
    'Open **Orders → Returns** to check the latest status. Once approved, refunds generally appear on your original payment method within 5–10 business days.',
  ),
  'fit': _Article(
    'fit',
    'Find your shoe size',
    'Measure your feet and use the size guide.',
    'Stand on paper against a wall and mark your longest toe. Measure both feet from heel to toe, then use the longer measurement in the **Size guide** on the product page.',
  ),
  'care': _Article(
    'fit',
    'Clean canvas sneakers',
    'Remove dirt without fading the fabric.',
    'Remove the laces and brush away loose dirt. Use mild soap and a damp cloth on the canvas. Stuff with paper and let the shoes air dry away from direct heat.',
  ),
  'payment': _Article(
    'payments',
    'Accepted payment methods',
    'Check which cards and wallets you can use.',
    'Choose your shipping country at checkout to see available cards and mobile wallets. Select a method and confirm the final total before paying.',
  ),
  'billing': _Article(
    'payments',
    'Download a receipt',
    'Save a copy of your order for your records.',
    'Open **Orders**, choose a paid order and tap **Download receipt**. If you checked out as a guest, follow the order link in your confirmation email.',
  ),
  'gift': _Article(
    'payments',
    'Use a gift card',
    'Apply store credit to your next purchase.',
    'Enter the gift card code at checkout and tap **Apply**. Your balance appears above the order total. Pay any remaining amount with a card or wallet.',
  ),
  'password': _Article(
    'account',
    'Reset your password',
    'Recover access using your email address.',
    'Choose **Forgot password** on the sign-in page. Enter the email used for your order and follow the newest link in your inbox to choose a new password.',
  ),
  'profile': _Article(
    'account',
    'Manage saved addresses',
    'Set a default address for new orders.',
    'Open **Account → Addresses**. Add or edit an address and select **Make default**. For an existing order, change its delivery address separately.',
  ),
};

Map<String, dynamic> _summary(String id) {
  final item = _articles[id]!;
  return {
    'id': id,
    'slug': id,
    'title': item.title,
    'excerpt': item.excerpt,
    'collection': {
      'id': item.topic,
      'slug': item.topic,
      'name': _topics[item.topic]!.$1,
    },
    'locale': 'en',
    'updatedAt': '2026-12-01T00:00:00Z',
  };
}

ChatResponse demoHelp(Uri uri) {
  final last = uri.pathSegments.last;
  if (last == 'help-center') {
    return ChatResponse(200, {
      'name': 'Acme Help',
      'description': 'Find answers about your orders, delivery and returns.',
      'defaultLocale': 'en',
      'activeLocale': 'en',
      'availableLocales': ['en'],
      'collections': [
        for (final entry in _topics.entries.indexed)
          {
            'id': entry.$2.key,
            'slug': entry.$2.key,
            'name': entry.$2.value.$1,
            'description': entry.$2.value.$2,
            'position': entry.$1,
            'articleCount': _articles.values
                .where((a) => a.topic == entry.$2.key)
                .length,
          },
      ],
      'featuredArticles': [
        'tracking',
        'exchange',
        'fit',
      ].map(_summary).toList(),
    });
  }
  if (last == 'articles') {
    final query = (uri.queryParameters['query'] ?? '').toLowerCase();
    final topic = uri.queryParameters['collectionId'];
    final matches = _articles.entries.where((entry) {
      final item = entry.value;
      return (topic == null || item.topic == topic) &&
          '${item.title} ${item.excerpt} ${item.body}'.toLowerCase().contains(
            query,
          );
    });
    return ChatResponse(200, {
      'data': matches.map((e) => _summary(e.key)).toList(),
      'hasMore': false,
      'nextCursor': null,
    });
  }
  final item = _articles[last];
  if (item == null)
    return const ChatResponse(404, {
      'error': {'code': 'chat.article_not_found'},
    });
  return ChatResponse(200, {
    ..._summary(last),
    'bodyMarkdown': item.body,
    'relatedArticles': [
      for (final entry in _articles.entries)
        if (entry.key != last && entry.value.topic == item.topic)
          _summary(entry.key),
    ],
  });
}
