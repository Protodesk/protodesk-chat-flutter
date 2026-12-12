import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protodesk_chat/protodesk_chat_ui.dart';
import 'package:protodesk_chat/src/attachment_names.dart';

ChatAttachment _file(String filename, String contentType) =>
    ChatAttachment.fromJson({
      'id': 'att_1',
      'filename': filename,
      'contentType': contentType,
      'sizeBytes': 10,
      'status': 'ready',
    });

void main() {
  final id = ChatLocalizations(const Locale('id'));
  final en = ChatLocalizations(const Locale('en'));

  test('names a phone or picker made up show the file kind instead', () {
    for (final (filename, type, expected) in [
      (
        'image_picker_524EF43C-AA13-473F-9A57-1C2D3E4F5A6B.mov',
        'video/quicktime',
        'Video',
      ),
      ('IMG_1234.JPG', 'image/jpeg', 'Gambar'),
      ('VID_20261212_101530.mp4', 'video/mp4', 'Video'),
      ('PXL_20261212_031500123.jpg', 'image/jpeg', 'Gambar'),
      ('9f86d081884c7d659a2feaa0c55ad015.pdf', 'application/pdf', 'Dokumen'),
      ('20261212101530.m4a', 'audio/mp4', 'Audio'),
      ('3f2a9b1c-7d4e-4f5a-8b6c-9d0e1f2a3b4c', 'application/zip', 'File'),
      (
        'scaled_1000.xlsx',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'Dokumen',
      ),
      ('  ', 'video/mp4', 'Video'),
    ]) {
      expect(
        attachmentDisplayName(_file(filename, type), id),
        expected,
        reason: filename,
      );
    }
    expect(
      attachmentDisplayName(_file('IMG_1234.JPG', 'image/jpeg'), en),
      'Image',
    );
  });

  test('a name a person chose is kept', () {
    for (final filename in [
      'panduan-cetak-struk.pdf',
      'Cara sambung printer.mp4',
      'gambar-20261211-230509.jpg',
      'invoice_desember.pdf',
      'IMG trick.png',
    ]) {
      expect(
        attachmentDisplayName(_file(filename, 'application/pdf'), id),
        filename,
      );
    }
  });

  test('file sizes use the reader’s decimal mark', () {
    expect(id.fileSize(512), '512 B');
    expect(id.fileSize(12 * 1024), '12 KB');
    expect(id.fileSize(3355443), '3,2 MB');
    expect(en.fileSize(3355443), '3.2 MB');
    expect(id.fileSize(2000000000), '1907,3 MB');
  });
}
