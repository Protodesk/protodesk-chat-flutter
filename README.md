# Protodesk Chat for Flutter

[![pub.dev](https://img.shields.io/pub/v/protodesk_chat.svg)](https://pub.dev/packages/protodesk_chat)
[![pub points](https://img.shields.io/pub/points/protodesk_chat)](https://pub.dev/packages/protodesk_chat/score)
[![Downloads](https://img.shields.io/pub/dm/protodesk_chat)](https://pub.dev/packages/protodesk_chat)
[![SDK checks](https://github.com/Protodesk/protodesk-chat-flutter/actions/workflows/checks.yml/badge.svg)](https://github.com/Protodesk/protodesk-chat-flutter/actions/workflows/checks.yml)
[![Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/LICENSE)

Customers can ask a question, look up an answer and return to a conversation inside your Flutter app. Your team replies from the same Protodesk inbox as website chat.

![Protodesk Chat for Flutter showing a support conversation, two attachments, image preview and rating](https://raw.githubusercontent.com/Protodesk/protodesk-chat-flutter/18f57dfe1140cf30cc7183a7f955855817dc4a30/docs/images/showcase.webp)

[Watch the 41-second walkthrough (1080p MP4)](https://cdn.jsdelivr.net/gh/Protodesk/protodesk-chat-flutter@18f57dfe1140cf30cc7183a7f955855817dc4a30/docs/images/showcase.mp4) · [Run the demo](#try-the-demo) · [Install](#add-chat-to-your-app) · [Integration recipes](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/recipes.md) · [API reference](https://pub.dev/documentation/protodesk_chat/latest/)

## What customers can do

| In the messenger | In your app |
| --- | --- |
| Resume conversations, keep drafts and load older messages | Open Home, Messages, Help or a specific conversation |
| Send text offline and retry when the connection returns | Enable secure persistence to recover queued text after restart |
| Send several files together and zoom into photos | Offer camera, gallery, recent files and a host viewer |
| Switch Help languages, search articles and rate resolved chats | Configure Help and feedback in your workspace |
| Read replies in a branded, accessible interface | Choose light or dark mode, English or Indonesian, and custom colors |
| Follow a notification back to a conversation | Integrate FCM, APNs or OneSignal with the sample adapters |

## Try the demo

Run the sample on Android or iOS with Flutter 3.38.1 or later. The demo runs in memory and needs no account, API key or backend.

```sh
git clone https://github.com/Protodesk/protodesk-chat-flutter.git
cd protodesk-chat-flutter/example
flutter pub get
flutter run -t lib/main_demo.dart
```

The walkthrough follows a customer whose Unlimited upgrade hasn’t appeared. In the example, open **Messages → Unlimited plan sync**. Ask Alex about the missing upgrade, then use the paperclip to select the sample screenshot and PDF. Send them together to receive a reply and rate the conversation.

To try offline delivery, tap the Wi-Fi control, send a text and reconnect. The toolbar also changes the brand color, theme and interface language.

[Explore the screenshot gallery](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/gallery.md) · [Run against a workspace](https://github.com/Protodesk/protodesk-chat-flutter/tree/main/example#connect-to-a-workspace)

## Conversations and feedback

<p>
  <img src="https://raw.githubusercontent.com/Protodesk/protodesk-chat-flutter/main/screenshots/picker.png?v=011" width="31%" alt="Selecting a screenshot and receipt PDF">
  <img src="https://raw.githubusercontent.com/Protodesk/protodesk-chat-flutter/main/screenshots/attachments.png?v=011" width="31%" alt="Photo preview and PDF with a caption">
  <img src="https://raw.githubusercontent.com/Protodesk/protodesk-chat-flutter/main/screenshots/rating.png?v=011" width="31%" alt="Rating a resolved conversation">
</p>

The example supplies sample files and native pickers. Your app controls which sources appear, whether customers can save photos, and how to open PDFs, audio and video. [Configure attachment sources](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md#foreground-attachments)

## Help Center

Switch between English and Indonesian on Home or Help. Explore five collections and 15 articles in each language. Open **Quota & billing → Plan not updated after purchase** for troubleshooting steps and related answers.

<p>
  <img src="https://raw.githubusercontent.com/Protodesk/protodesk-chat-flutter/main/screenshots/languages.png?v=011" width="31%" alt="Article languages on Home">
  <img src="https://raw.githubusercontent.com/Protodesk/protodesk-chat-flutter/main/screenshots/help.png?v=011" width="31%" alt="Five Help Center collections with article counts">
  <img src="https://raw.githubusercontent.com/Protodesk/protodesk-chat-flutter/main/screenshots/article.png?v=011" width="31%" alt="Guide to an upgrade that hasn’t appeared">
</p>

## Add chat to your app

```sh
flutter pub add protodesk_chat
```

Requires Dart 3.10 or later in the 3.x series, Flutter 3.38.1+, Android API 24+ or iOS 13+. Declare `android.permission.INTERNET` in your main Android manifest. For secure persistence, configure Android backup exclusions and iOS Keychain entitlements. [Native host configuration](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md#native-host-configuration)

### Open chat for a visitor

Create one client for the current visitor and reuse it across support buttons. This minimal example keeps the session in memory. Use [secure storage and recovery](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md#secure-persistence-and-recovery) for returning visitors.

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:protodesk_chat/protodesk_chat_ui.dart';

Future<ProtodeskChatClient> connectVisitor(String publicChatAppId) {
  return initializeChat(ChatClientOptions(
    baseUrl: Uri.parse('https://api.protodesk.io'),
    publicChatAppId: publicChatAppId,
    platform: Platform.operatingSystem,
  ));
}

Widget supportButton(BuildContext context, ProtodeskChatClient client) {
  return FilledButton(
    onPressed: () => client.openChat(context),
    child: const Text('Contact support'),
  );
}
```

### Customize the messenger

The messenger follows your workspace branding by default. To override the theme and language for one launch, pass them to `openChat`.

```dart
await client.openChat(
  context,
  initialSection: ChatMessengerSection.home,
  theme: ChatTheme.light(brandColor: const Color(0xFF00A5D1)),
  localizations: ChatLocalizations(const Locale('en')),
);
```

### Connect a signed-in customer

Once your app restores the customer’s login, create a chat client on their
first tap on Support. Use your existing authenticated HTTP client to call your
backend. The backend derives the customer’s stable account ID from their login
and uses the Chat App secret to mint a fresh token for each SDK callback. The
customer can open chat without signing in again.
[Example backend contract](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/example/README.md#verified-host-integration)

```dart
import 'dart:io';

import 'package:protodesk_chat/protodesk_chat_ui.dart';

Future<ProtodeskChatClient> connectSupport({
  required String publicChatAppId,
  required String accountId,
  required ChatIdentityTokenProvider fetchToken,
}) {
  return initializeChat(ChatClientOptions(
    baseUrl: Uri.parse('https://api.protodesk.io'),
    publicChatAppId: publicChatAppId,
    platform: Platform.operatingSystem,
    storage: const PlatformChatStorage(),
    identityKey: accountId,
    identityTokenProvider: fetchToken,
  ));
}
```

For anonymous visitors, omit the account ID and token provider from the options.
With secure storage enabled, pass `allowNewAnonymousIdentity: true` when the
visitor first chooses to start a new identity. [Anonymous sessions and recovery](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md#secure-persistence-and-recovery)

### Open the messenger

Use the SDK launcher as a `Scaffold.floatingActionButton` inside your app’s
navigator. You can also call `client.openChat(context)` from an existing button.

```dart
ChatLauncherButton(
  label: 'Open support chat',
  onPressed: () => client.openChat(context),
)
```

To open Help directly, call `client.openHelpCenter(context)`. Reusing the same
client and navigator lets customers close and reopen chat with their screen and
unsent draft intact, or return to the Help article they were reading.
Keep one client per signed-in account and share any in-flight initialization
between callers.

When the customer signs out, their app login expires, or they switch accounts,
stop opening chat with the old client. Await `client.logout()` and dispose it in
a `finally` block. Use a new client and token callback for the next account.
If the first client is still initializing when the login changes, discard and
clean up that client before showing Support to the next customer.

## Integration guides

Start with the [Flutter recipes](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/recipes.md) for navigation, unread badges, customer identity, push and custom interfaces.

| Task | Guide |
| --- | --- |
| Queue messages offline and recover sends after restart | [Offline sending](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md#optimistic-text-sends-and-bounded-offline-queue) |
| Add a file picker and handle attachment previews | [Attachments](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md#foreground-attachments) |
| Open a conversation from an FCM, APNs, or OneSignal notification | [Push adapters](https://github.com/Protodesk/protodesk-chat-flutter/tree/main/examples/push_adapters) |
| Set the theme or use English and Indonesian UI strings | [Appearance and localization](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md#themes-language-and-accessibility) |
| Build a custom interface with `protodesk_chat.dart` | [Client integration guide](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/guide.md) |

## Support and development

[Report a bug](https://github.com/Protodesk/protodesk-chat-flutter/issues/new/choose) or [request a feature](https://github.com/Protodesk/protodesk-chat-flutter/issues/new/choose). Include a minimal reproduction with sample data. Remove tokens, customer messages and personal information.

For local checks, screenshot updates, and release validation, see
[Contributing](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/CONTRIBUTING.md).
The SDK has Android emulator and iOS simulator coverage. Physical-device
qualification is still pending. [Test coverage](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/docs/testing.md)

## License

[Apache License 2.0](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/LICENSE). Bundled Inter fonts are distributed under the
[SIL Open Font License](https://github.com/Protodesk/protodesk-chat-flutter/blob/main/assets/fonts/OFL.txt).
