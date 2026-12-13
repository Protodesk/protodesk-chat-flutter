import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:protodesk_chat/protodesk_chat_ui.dart';

import 'attachment_picker.dart';
import 'demo_transport.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(DemoApp(client: await createDemoClient()));
}

class DemoApp extends StatefulWidget {
  const DemoApp({super.key, required this.client});
  final ProtodeskChatClient client;
  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  bool dark = false, indonesian = false, offline = false, alternate = false;
  @override
  void dispose() {
    unawaited(widget.client.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brand = alternate
        ? const Color(0xff6841ce)
        : ChatTheme.protodeskPrimary;
    final theme = dark
        ? ChatTheme.dark(brandColor: brand)
        : ChatTheme.light(brandColor: brand);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      locale: Locale(indonesian ? 'id' : 'en'),
      supportedLocales: ChatLocalizations.supportedLocales,
      localizationsDelegates: ChatLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: ChatMessenger(
            client: widget.client,
            theme: theme,
            initialSection: ChatMessengerSection.home,
            attachmentPicker: pickChatAttachment,
            attachmentOptions: ChatAttachmentOptions(
              camera: takePhoto,
              photos: choosePhoto,
              recentFiles:
                  (widget.client.options.transport as DemoTransport).samples,
            ),
            onOpenAttachment: (file, bytes) => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(file.filename),
                content: SingleChildScrollView(
                  child: Text(
                    file.contentType == 'text/plain'
                        ? utf8.decode(bytes, allowMalformed: true)
                        : '${file.contentType} · ${bytes.length} bytes',
                  ),
                ),
                actions: [CloseButton(onPressed: () => Navigator.pop(context))],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const Text('Demo'),
                IconButton(
                  tooltip: dark ? 'Light mode' : 'Dark mode',
                  icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => setState(() => dark = !dark),
                ),
                IconButton(
                  tooltip: 'Change brand color',
                  icon: const Icon(Icons.palette_outlined),
                  onPressed: () => setState(() => alternate = !alternate),
                ),
                TextButton(
                  onPressed: () => setState(() => indonesian = !indonesian),
                  child: Text(indonesian ? 'EN' : 'ID'),
                ),
                IconButton(
                  tooltip: offline ? 'Reconnect' : 'Go offline',
                  icon: Icon(offline ? Icons.wifi_off : Icons.wifi),
                  onPressed: () async {
                    setState(() => offline = !offline);
                    if (offline) {
                      await widget.client.disconnect();
                    } else {
                      await widget.client.connect();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
