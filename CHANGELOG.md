## 0.1.11

- Switch published Help languages from Home or Help. Long article titles stay on one line in the header.
- Offer Camera, Photos and selectable recent files through `ChatAttachmentOptions`. Existing single-file pickers continue to open directly.
- Show taller image previews, a compact upload tray and a full-screen viewer with pinch to zoom and optional host-provided Save.
- Ask for an optional comment after the customer selects a rating.
- Try the subscription support walkthrough with two sample files and English and Indonesian Help articles.

## 0.1.10

- Run `flutter run -t lib/main_demo.dart` from the example directory to explore sample chats and Help without credentials.
- Simulate replies and offline recovery, try attachments and ratings, and switch languages, themes and brand colors.
- Show a photo conversation, five Help collections and 15 articles in the demo. Add a gallery with an English video and voice design preview and integration recipes for navigation, unread badges, identity and notifications.

## 0.1.9

- Group active and previous chats, show previews and unread replies, and load older pages automatically.
- Add a floating New chat action, illustrated empty and recovery screens, and editable pre-chat details.
- Preserve text drafts while switching chats and show specific attachment validation errors.
- Display workspace hours, public agent profiles, and satisfaction ratings when the server supplies them.
- Add English and Indonesian copy, high-contrast styling, and example shortcuts to Home and Messages.

## 0.1.8

- A video in the conversation is a play card with its size; nothing downloads until it is tapped, and the host's `onOpenAttachment` then plays it. Without that callback the card stays visible but inert.
- Files show a name people can read: one a phone or picker generated (`image_picker_…`, `IMG_1234`, a UUID or long id) shows its kind instead, such as "Video" or "Dokumen". The size sits at the end of the chip and no longer gets cut off by a long name.
- A tapped file or video shows a spinner while it downloads.
- File sizes use the reader's decimal mark (3,2 MB in Indonesian). New `ChatText` keys: `fileImage`, `fileVideo`, `fileAudio`, `fileDocument`, `fileOther`, `playVideo`, `openFile`.

## 0.1.7

- Team and automated replies render the website widget's inline markdown: bold, italic, code and https links. The customer's own text stays as typed.
- Messages always show in time order, including a reply that arrived while the messenger was closed, so "Message received" no longer sits below an answer.

## 0.1.6

- Show image attachments inline as thumbnails in the conversation; tap one to see it full size. Other files keep the download chip.
- `ChatBrandColors.customerBubble` and `onCustomerBubble` let the customer's own bubbles use a softer colour than the brand buttons.

## 0.1.5

- Support Flutter 3.38.1 and Dart 3.10.0 or later in the Dart 3.x series.
- Document how to open Support from an existing login and clear chat on sign-out, session expiry, or account switch.

## 0.1.4

- Fix the four screenshots in the pub.dev README gallery and its license links.

## 0.1.3

- Reopen chat and Help on the same screen, including an unsent message or an open article.
- Add a floating chat launcher and align the messenger, conversation composer and Help Center with the website widget.
- Refresh the integration instructions and package screenshots with native Android captures.

## 0.1.2

- Signed-in users are greeted by name on Home, with their avatar when the
  host's backend supplied one.
- A pre-chat form whose fields the server already filled (name and email for
  verified sessions) is no longer shown. Needs a Protodesk backend that omits
  identity fields for verified sessions; older servers still show the form.

## 0.1.1

- Upgrade `flutter_secure_storage` to 11. Android now needs API 24, same as
  Flutter itself. Sessions saved by 0.1.0 are still read correctly.
- Shorter README with screenshots and sequence diagrams; the full reference
  moved to `docs/guide.md`.
- Enable the Flutter recommended lints (no behaviour change).

## 0.1.0

Initial release.

- `ChatMessenger` with Home, Messages and Help tabs
- Signed-in and anonymous sessions, optionally kept in Keychain/Keystore
- Realtime messaging with reconnect and replay
- Offline send queue, attachments, unread counts and typing
- Push notifications through FCM, APNs or OneSignal
- English and Indonesian, light and dark themes
- iOS via Swift Package Manager or CocoaPods
