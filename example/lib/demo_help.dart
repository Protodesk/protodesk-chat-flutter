import 'package:protodesk_chat/protodesk_chat.dart';

class _Article {
  const _Article(this.topic, this.title, this.excerpt, this.body);
  final String topic, title, excerpt, body;
}

const _enTopics = {
  'receipts': (
    'Receipts & scanning',
    'Scan payment proofs and edit thermal receipts.',
  ),
  'billing': (
    'Quota & billing',
    'Manage free receipts, Unlimited plans and billing.',
  ),
  'printers': (
    'Printers & paper',
    'Connect a printer and choose a paper width.',
  ),
  'store': ('Store profile', 'Customize your store logo, address and footer.'),
  'account': (
    'Account & sync',
    'Sign in and sync receipt history across devices.',
  ),
};

const _enArticles = {
  'scan': _Article(
    'receipts',
    'Scan a payment proof',
    'Turn a transfer screenshot into a receipt.',
    'Tap **+**, select a payment screenshot, then check the date and amount before printing.',
  ),
  'edit': _Article(
    'receipts',
    'Edit a receipt',
    'Correct details before printing.',
    'Open the preview, tap the amount or customer name, then choose **Save**.',
  ),
  'style': _Article(
    'receipts',
    'Choose a receipt style',
    'Change your printed layout.',
    'Open **Store profile**, select a style and print a test receipt.',
  ),
  'reprint': _Article(
    'receipts',
    'Reprint a receipt',
    'Make a copy from your history.',
    'Open **History**, choose the receipt and tap **Reprint**.',
  ),
  'quota': _Article(
    'billing',
    'Check your remaining quota',
    'See how many free receipts remain this month.',
    'Open **Store → Quota** to see your remaining prints and the reset date.',
  ),
  'plan': _Article(
    'billing',
    'Plan not updated after purchase',
    'What to do if Unlimited hasn’t appeared yet.',
    'If your **Unlimited** plan hasn’t appeared after **5 minutes**, open **Messages** and send support a screenshot of your **Store** screen and your **receipt PDF**. We’ll sync your account right away.',
  ),
  'manage': _Article(
    'billing',
    'Manage your subscription',
    'Change or cancel your plan.',
    'Open **Store → Subscription** and tap **Manage subscription** to review your renewal.',
  ),
  'restore': _Article(
    'billing',
    'Restore a purchase',
    'Sync an active plan to a new device.',
    'Sign in with the account used for the purchase, then choose **Restore purchase** on the subscription screen.',
  ),
  'connect': _Article(
    'printers',
    'Connect a Bluetooth printer',
    'Pair a thermal printer.',
    'Turn on the printer, open **Store → Printer** and choose its name. Tap **Test print**.',
  ),
  'paper': _Article(
    'printers',
    'Switch paper width',
    'Choose 58 mm or 80 mm paper.',
    'Open **Printer**, select your roll width and check the preview.',
  ),
  'logo': _Article(
    'store',
    'Add a store logo',
    'Print a logo on every receipt.',
    'Choose **Store profile → Logo**, upload a square image and check its contrast in the preview.',
  ),
  'address': _Article(
    'store',
    'Update store address',
    'Change your receipt header.',
    'Open **Store profile**, edit the address and tap **Save**.',
  ),
  'footer': _Article(
    'store',
    'Add a footer',
    'Include a thank-you note.',
    'In **Store profile**, enter a short note in **Footer** and check the receipt preview.',
  ),
  'sync': _Article(
    'account',
    'Sync across devices',
    'Keep your history up to date.',
    'Sign in with the same email on both devices. Open **History** while online to refresh it.',
  ),
  'email': _Article(
    'account',
    'Change account email',
    'Update your sign-in email.',
    'Choose **Account → Email**, enter your new address and follow the verification link.',
  ),
};

const _idTopics = {
  'receipts': ('Struk & pemindaian', 'Pindai bukti pembayaran dan edit struk.'),
  'billing': ('Kuota & tagihan', 'Kelola kuota gratis dan paket Unlimited.'),
  'printers': ('Printer & kertas', 'Hubungkan printer dan atur lebar kertas.'),
  'store': ('Profil toko', 'Sesuaikan logo, alamat, dan catatan kaki.'),
  'account': (
    'Akun & sinkronisasi',
    'Sinkronkan riwayat struk antarperangkat.',
  ),
};

const _idArticles = {
  'scan': _Article(
    'receipts',
    'Pindai bukti pembayaran',
    'Buat struk dari tangkapan layar transfer.',
    'Ketuk **+**, pilih gambar bukti pembayaran, lalu periksa tanggal dan nominal sebelum mencetak.',
  ),
  'edit': _Article(
    'receipts',
    'Edit struk',
    'Perbaiki detail sebelum mencetak.',
    'Buka pratinjau, ketuk nominal atau nama pelanggan, lalu pilih **Simpan**.',
  ),
  'style': _Article(
    'receipts',
    'Pilih gaya struk',
    'Ubah tampilan cetakan.',
    'Buka **Profil toko**, pilih gaya, lalu cetak struk uji.',
  ),
  'reprint': _Article(
    'receipts',
    'Cetak ulang struk',
    'Buat salinan dari riwayat.',
    'Buka **Riwayat**, pilih struk lalu ketuk **Cetak ulang**.',
  ),
  'quota': _Article(
    'billing',
    'Cek sisa kuota',
    'Lihat sisa kuota gratis bulan ini.',
    'Buka **Toko → Kuota** untuk melihat sisa cetakan dan tanggal pengaturan ulang.',
  ),
  'plan': _Article(
    'billing',
    'Paket belum aktif setelah pembelian',
    'Apa yang harus dilakukan jika Unlimited belum aktif.',
    'Jika **Unlimited** belum aktif setelah **5 menit**, buka **Pesan** dan kirim tangkapan layar **Toko** serta **bukti pembelian PDF**. Tim kami akan menyinkronkan akun Anda.',
  ),
  'manage': _Article(
    'billing',
    'Kelola langganan',
    'Ubah atau batalkan paket Anda.',
    'Buka **Toko → Langganan** dan ketuk **Kelola langganan** untuk meninjau perpanjangan.',
  ),
  'restore': _Article(
    'billing',
    'Pulihkan pembelian',
    'Gunakan paket aktif di perangkat baru.',
    'Masuk dengan akun yang digunakan untuk membeli paket, lalu pilih **Pulihkan pembelian** pada halaman langganan.',
  ),
  'connect': _Article(
    'printers',
    'Hubungkan printer Bluetooth',
    'Pasangkan printer termal.',
    'Nyalakan printer, buka **Toko → Printer** lalu pilih nama printer. Ketuk **Cetak uji**.',
  ),
  'paper': _Article(
    'printers',
    'Ubah lebar kertas',
    'Pilih kertas 58 mm atau 80 mm.',
    'Buka **Printer**, pilih lebar gulungan lalu periksa pratinjau.',
  ),
  'logo': _Article(
    'store',
    'Tambahkan logo toko',
    'Cetak logo di setiap struk.',
    'Pilih **Profil toko → Logo**, unggah gambar persegi dan periksa kontrasnya.',
  ),
  'address': _Article(
    'store',
    'Ubah alamat toko',
    'Perbarui bagian atas struk.',
    'Buka **Profil toko**, ubah alamat lalu ketuk **Simpan**.',
  ),
  'footer': _Article(
    'store',
    'Tambahkan catatan kaki',
    'Sertakan ucapan terima kasih.',
    'Di **Profil toko**, isi **Catatan kaki** dan periksa pratinjau struk.',
  ),
  'sync': _Article(
    'account',
    'Sinkronkan antarperangkat',
    'Perbarui riwayat struk.',
    'Masuk dengan email yang sama di kedua perangkat. Buka **Riwayat** saat online untuk memperbaruinya.',
  ),
  'email': _Article(
    'account',
    'Ubah email akun',
    'Perbarui alamat email Anda.',
    'Pilih **Akun → Email**, masukkan alamat baru lalu buka tautan verifikasi.',
  ),
};

ChatResponse demoHelp(Uri uri) {
  final indonesian = uri.queryParameters['locale'] == 'id';
  final locale = indonesian ? 'id' : 'en';
  final topics = indonesian ? _idTopics : _enTopics;
  final articles = indonesian ? _idArticles : _enArticles;
  Map<String, dynamic> summary(String id) {
    final item = articles[id]!;
    return {
      'id': id,
      'slug': id,
      'title': item.title,
      'excerpt': item.excerpt,
      'collection': {
        'id': item.topic,
        'slug': item.topic,
        'name': topics[item.topic]!.$1,
      },
      'locale': locale,
      'updatedAt': '2026-12-01T00:00:00Z',
    };
  }

  final last = uri.pathSegments.last;
  if (last == 'help-center') {
    return ChatResponse(200, {
      'name': indonesian ? 'Bantuan Proto Print' : 'Proto Print Help',
      'description': indonesian
          ? 'Panduan dari tim kami'
          : 'Guides from our team',
      'defaultLocale': 'en',
      'activeLocale': locale,
      'availableLocales': ['en', 'id'],
      'collections': [
        for (final entry in topics.entries.indexed)
          {
            'id': entry.$2.key,
            'slug': entry.$2.key,
            'name': entry.$2.value.$1,
            'description': entry.$2.value.$2,
            'position': entry.$1,
            'articleCount': articles.values
                .where((a) => a.topic == entry.$2.key)
                .length,
          },
      ],
      'featuredArticles': ['scan', 'plan', 'connect'].map(summary).toList(),
    });
  }
  if (last == 'articles') {
    final query = (uri.queryParameters['query'] ?? '').toLowerCase();
    final topic = uri.queryParameters['collectionId'];
    final matches = articles.entries.where((entry) {
      final item = entry.value;
      return (topic == null || item.topic == topic) &&
          '${item.title} ${item.excerpt} ${item.body}'.toLowerCase().contains(
            query,
          );
    });
    return ChatResponse(200, {
      'data': matches.map((e) => summary(e.key)).toList(),
      'hasMore': false,
      'nextCursor': null,
    });
  }
  final item = articles[last];
  if (item == null)
    return const ChatResponse(404, {
      'error': {'code': 'chat.article_not_found'},
    });
  return ChatResponse(200, {
    ...summary(last),
    'bodyMarkdown': item.body,
    'relatedArticles': [
      for (final entry in articles.entries)
        if (entry.key != last && entry.value.topic == item.topic)
          summary(entry.key),
    ],
  });
}
