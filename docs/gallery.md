# Flutter messenger gallery

The following screenshots use English sample data from the Flutter demo. [Watch the 41-second walkthrough (1080p MP4)](https://cdn.jsdelivr.net/gh/Protodesk/protodesk-chat-flutter@18f57dfe1140cf30cc7183a7f955855817dc4a30/docs/images/showcase.mp4) or [run the demo](../example/README.md#local-demo) to try each flow.

## Find a conversation

| Home with suggested articles | Active and previous chats |
| --- | --- |
| ![Home with suggested articles](../screenshots/home.png) | ![Active and previous chats](../screenshots/messages.png) |

## Talk to the team

| A reply from Alex | Screenshot and PDF |
| --- | --- |
| ![A reply from Alex](../screenshots/conversation.png) | ![Screenshot and PDF](../screenshots/attachments.png) |

## Share files

| Select a screenshot and a receipt | View the full screenshot |
| --- | --- |
| ![Attachment picker](../screenshots/picker.png) | ![Full-screen viewer](../screenshots/viewer.png) |

## Browse the Help Center

Choose the article language on [Home](../screenshots/languages.png) or Help.

| Five collections | Quota and billing |
| --- | --- |
| ![Help topics](../screenshots/help.png) | ![Subscription and billing articles](../screenshots/collection.png) |

## Read an article and leave feedback

| Troubleshooting an upgrade | Rate a resolved conversation |
| --- | --- |
| ![Troubleshooting an upgrade](../screenshots/article.png) | ![Rate a resolved conversation](../screenshots/rating.png) |

## Offline and dark mode

| A queued message | Dark theme |
| --- | --- |
| ![A queued message](../screenshots/offline.png) | ![Dark theme](../screenshots/dark-conversation.png) |

## Video and voice design preview

<img src="../screenshots/video-and-voice.png" width="320" alt="A one-minute shelf assembly video and a voice note in English">

This design shows an inline voice player. The SDK currently renders audio as a file chip and video as a play card. Use `onOpenAttachment` to play either in your host app.
