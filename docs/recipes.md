# Flutter integration recipes

Use `package:protodesk_chat/protodesk_chat_ui.dart` and Flutter Material for the widgets below. Start with a ready `client` from the [visitor or signed-in setup](../README.md#add-chat-to-your-app). Keep the client in the account scope so every entry point shares the same session.

## Open support from an existing button

```dart
IconButton(
  tooltip: 'Contact support',
  icon: const Icon(Icons.chat_bubble_outline),
  onPressed: () => client.openChat(context),
)
```

The route completes when dismissed. On the same navigator, opening it again resumes the previous screen and draft. Choose one of these calls for a specific destination.

```dart
// Your inbox tab
await client.openChat(context, initialSection: ChatMessengerSection.messages);

// Your Help button
await client.openHelpCenter(context);

// An article referenced in onboarding
await client.openHelpCenterArticle(context, articleId);
```

Help requires published content. Use the public article ID from the Help Center. [Presentation lifecycle](presentation-lifecycle.md)

## Show unread replies on a navigation icon

Create `final unread = ChatUnreadController(client)` once per account, outside `build`. The controller fetches the customer-wide count, including conversations outside the first page.

```dart
StreamBuilder<void>(
  stream: unread.changes,
  builder: (context, _) {
    final count = unread.count ?? 0;
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.support_agent),
    );
  },
)
```

Call `await unread.refresh()` on foreground return if your app keeps the messenger disconnected while hidden. Dispose the controller with `await unread.dispose()` before replacing the account. [Read reporting](guide.md#unread-counts-read-reporting-and-typing)

## Match your app’s theme

```dart
const brand = Color(0xFF00A5D1);
final dark = Theme.of(context).brightness == Brightness.dark;
await client.openChat(
  context,
  theme: dark ? ChatTheme.dark(brandColor: brand) : ChatTheme.light(brandColor: brand),
  localizations: ChatLocalizations(const Locale('id')),
);
```

Use `Locale('en')` for English. The language override applies to UI labels. Customer messages retain their original text. [Accessibility and copy overrides](guide.md#themes-language-and-accessibility)

## Identify a customer and handle sign-out

Restore the host login first. Pass the stable account ID as `identityKey` and a callback that requests a fresh token from your authenticated backend. The backend holds the Chat App secret. [Signed-in setup](../README.md#connect-a-signed-in-customer) · [Runnable verified example](../example/lib/main_verified.dart)

On logout or account change, block new launches, close the old route and dispose account-specific listeners. Then revoke the session and release the client even if revocation fails.

```dart
try {
  await client.logout();
} finally {
  await client.dispose();
}
```

Discard any initialization that finishes for the previous login. Create a new client for the next account. Use the [explicit identity merge flow](guide.md#explicit-anonymous-to-verified-merge) to carry guest history into a verified account.

## Open a notification safely

Use the [FCM](../examples/push_adapters/lib/fcm_adapter.dart), [APNs](../examples/push_adapters/lib/apns_adapter.dart) or [OneSignal](../examples/push_adapters/lib/onesignal_adapter.dart) adapter with the [navigation host](../examples/push_adapters/lib/navigation_host.dart). Wait for the active account and navigator. Inside the navigation callback, use the conversation returned by the SDK after it checks access.

```dart
await client.openChat(context, initialConversationId: conversation.id);
```

For a synchronous `onNavigate` callback, schedule the route and return the acceptance result immediately as in the navigation host. [Push setup and cold starts](../examples/push_adapters/README.md)

## Build a custom inbox

Import `package:protodesk_chat/protodesk_chat.dart` for the client without the messenger UI. Own the history controller alongside the screen.

```dart
final inbox = ChatHistoryController(client);
await inbox.refresh();
final firstPage = inbox.conversations;
```

Render `inbox.conversations` on `inbox.changes`. When the list approaches the end, call `await inbox.loadNext()` if `inbox.hasMore && !inbox.isLoading`. Show a retry action for `inbox.error` and call `await inbox.dispose()` when leaving. Pass `conversationId` to a separate controller to read its `messages`. [History pagination](guide.md#full-history-pagination)
