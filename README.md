# HelpCrunch SDK for iOS

The HelpCrunch chat widget for iOS apps: live chat, the knowledge base and push notifications, with a Swift
and an Objective-C API. The methods and events have the names of the web widget's
[JS API](https://docs.helpcrunch.com/en/developers/methods) and of the Android SDK: see the
[name map](#name-map).

## Install

Requirements: iOS 17 or newer (Mac Catalyst 17 or newer), Xcode 26.6 or newer.

### Swift Package Manager

In Xcode, choose **File → Add Package Dependencies…**, enter

```text
https://github.com/helpcrunch/helpcrunchsdk-ios
```

and pick the version rule **Up to Next Major Version** from `5.0.0`. In `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/helpcrunch/helpcrunchsdk-ios", from: "5.0.0"),
],
```

### Manual installation

Take `HelpCrunchSDK.xcframework` from the tag of the version you need in this repository (for example,
download the tag's source archive) and drag it into your target's **Frameworks, Libraries, and Embedded
Content**. It is a static framework: choose **Do Not Embed**.

### CocoaPods

CocoaPods no longer publishes new versions: its central repository became read-only in December 2026. The last
version there is 4.5.7. Use Swift Package Manager for 5.0 and newer.

### Info.plist

To let visitors send photos and files from the chat, add `NSCameraUsageDescription`,
`NSPhotoLibraryUsageDescription` and `NSPhotoLibraryAddUsageDescription` with your own texts. iOS asks the
visitor only when they use the camera or the photo library.

## Setup

Call `initialize` once, at app start or later, with the organization's subdomain and the app ID of the
organization's iOS app (HelpCrunch settings → Channels → Mobile SDK). It returns at once; the widget loads in
the background.

```swift
import HelpCrunchSDK

var options = HCOptions(organization: "acme", appId: "YOUR_APP_ID")
options.localization = "de"                 // the widget language; nil follows the organization's settings
options.knowledgeBaseLocalization = "de"    // the knowledge base language
options.widgetColor = .systemIndigo         // nil keeps the color of the widget settings
options.widgetLogo = URL(string: "https://example.com/logo.png")
options.chatViewType = .kbFirst             // nil keeps the account's setting
options.logLevel = .warning

HelpCrunch.initialize(with: options, user: nil)
```

```objc
HCOptions *options = [[HCOptions alloc] initWithOrganization:@"acme" appId:@"YOUR_APP_ID"];
options.chatViewType = HCChatViewTypeKbFirst;
[HelpCrunch initializeWithOptions:options user:nil];
```

`HelpCrunch.state` (`.idle`, `.loading`, `.ready`, `.error`, `.contactBlocked`) and `HelpCrunch.lastError`
tell how it goes; observe `HelpCrunch.stateUpdates` or `.HCStateChanged`. A failure is not thrown: `state`
becomes `.error` and `lastError` tells why. Calls made before the widget is ready wait for it. A widget the
organization turned off ends the start with `WidgetDisabled` (the SDK tries again on the next return to the
app, the network coming back or the chat opening), an `appId` with no channel with `ChannelNotFound` (only
another `initialize` helps).

## User

Pass the signed-in person to `initialize`, or change it later. With identity verification on, pass the
`signature` your backend computes for this user.

```swift
var user = HCUser()
user.userId = "42"
user.name = "Ann"
user.email = "ann@example.com"
user.customData = ["plan": "pro", "seats": 5]
user.signature = signatureFromYourBackend

try await HelpCrunch.userAuth(user)             // the person signs in to your app
try await HelpCrunch.updateUser(user)           // change the fields of the current user
try await HelpCrunch.updateUserData(["plan": "team"])   // add to the custom data
try await HelpCrunch.logout()                   // the person signs out
```

Each key of `customData` needs a custom attribute of the same type, created first in HelpCrunch settings →
Contacts → Custom attributes. With an unknown key (`UnknownKey`) or a value of another type (e.g.
`InvalidInteger`) nothing of the user is saved, the other fields included, but the person is still signed in.
`userAuth`, `updateUser` and `updateUserData` throw `InvalidCustomData` with the refused keys in `errors`;
`initialize` does not throw: `lastError` is `InvalidCustomData` (`method` `"initialize"`).

`userAuth` needs a `userId`; another `userId` is another person with their own chats. `updateUser` keeps the
fields that are `nil`. An invalid user throws `InvalidProfile` (`InvalidCustomData` for the custom data) and
nothing is sent. The user of `initialize` with an `email` that is not an address starts without it:
`lastError` is `InvalidProfile` (`method` `"initialize"`, `errors` `["email": "InvalidType"]`). A signed user
is sent as given, with the email, since any other field would break its signature: only `lastError` tells.

`updateUser`, `userAuth` and `updateUserData` return once the widget ended the call, and throw its refusal as
the web widget's `onError` gives it (`InvalidProfile`, `InvalidCustomData`, `InvalidSignature`,
`InvalidRequest`, `AnotherIdentity`, ... with the refused fields in `errors`); the refused fields are not kept
for the next loads of the widget. A call can also return while the backend does not have the data yet (no
network): don't take it for a confirmation that the data is saved.

For a signed user pass `updateUserData` the signature of its data (`{"custom_data": data}`). The SDK keeps the
last 5 signed calls the widget took (each up to 4,096 characters of JSON) while the app runs, and sends them
again on every load of the widget while the same signed user stands (the same fields and signature). Any
`updateUser` or `userAuth` the widget takes, another signed user in `initialize`, a logout, another
organization or the widget's refusal drops them. A signed call that throws `Timeout`, `LoadFailed` or
`NetworkUnavailable` is kept too: the next load brings it. They are in memory only, never on disk: pass the
data again after each launch, or include it in the signed user of `initialize`, whose custom data each launch
writes again.

`logout` returns once the backend's answer is known and throws when the logout failed, as the callback of the
web widget's `logout` reports it (`HCError` with `method` `"logout"`: `LogoutFailed` when the backend did not
confirm it, the widget's refusal, `Timeout` while the widget is not ready or without an answer in 60 seconds,
`UserChanged` when `initialize` came first). The widget forgets the person in the app at once either way, and
the calls made after `logout` do not wait for the backend's answer. From the call on, the next loads of the
widget name nobody, also when it fails, until `updateUser`, `userAuth` or an `initialize` with a user. Before
the first `initialize`, `logout` returns at once: that `initialize` logs out the visitor the widget kept,
unless its user has a `userId`. In Objective-C, `logoutWithCompletion:` gets the `NSError`.

## Chat

```swift
await HelpCrunch.openChat(from: self)                        // the chat screen
try await HelpCrunch.openChatById(chatUuid, from: self)      // one chat, e.g. of a push
try await HelpCrunch.typeUserMessage("Hi, I need help with")  // a draft in a new chat, not opened
try await HelpCrunch.typeUserMessage()                       // a new chat, without a draft
await HelpCrunch.closeChat()
let isOpen = HelpCrunch.isChatVisible
```

`from:` is optional: without it the chat is presented from the top-most view controller. As on the web,
`typeUserMessage` only puts the draft in the message field: it shows in the chat open now, or in the one
`openChat(from:)` opens next. It returns once the widget took the draft, and throws when the widget typed
nothing (`WidgetDisabled`, `ContactBlocked`, `ChannelNotFound`, `WidgetUnavailable`, `FeatureUnavailable`).
`openChatById` returns once the widget opened the chat, and throws the same codes when it did not; the chat
screen closes then.

## Knowledge base

```swift
try await HelpCrunch.openKBArticle(articleId: 123, lang: "de", from: self)
try await HelpCrunch.openKBArticle(articleId: "123")         // the id as text, as the web widget takes it
```

## Messages

```swift
try await HelpCrunch.sendUserMessage("I can't sign in")        // returns once the widget sent it
try await HelpCrunch.trackEvent("purchase_completed", data: ["plan": "pro", "items": ["sku-1", "sku-2"]])
try await HelpCrunch.sendProactiveChatAutoMessage(autoMessageId: 17)
let unread = try await HelpCrunch.getUnreadChatsNumber()
```

`trackEvent` data is any JSON, as on the web: text, numbers, booleans, `nil`, arrays and dictionaries, also
nested, up to 4,096 characters.

`sendUserMessage` throws the widget's reason when it does not send the message: `ChatLimitReached`,
`EmptyText`, `FirstMessagePending`, `WidgetDisabled`, `ContactBlocked`, `ChannelNotFound`. The SDK knows its
message by the text: a message with the same text that the visitor sends in a chat at the same moment also
ends it, even if the SDK's message is not sent yet. `getUnreadChatsNumber` waits up to 30 seconds for the
widget's first count; `initialize` with another organization, app or `userId` fails the waiting calls with
`UserChanged`. `HelpCrunch.unreadChats` is an `AsyncStream` of every change.

## Events

The web widget's events are notifications of `NotificationCenter.default`:

| Notification           | Objective-C                     | `userInfo`                                    |
| ---------------------- | ------------------------------- | --------------------------------------------- |
| `.HCChatOpen`          | `chatOpenNotification`          | none                                          |
| `.HCChatClose`         | `chatCloseNotification`         | none                                          |
| `.HCNewUnreadChat`     | `newUnreadChatNotification`     | `HelpCrunch.unreadChatsKey` (`"unreadChats"`) |
| `.HCContactBlocked`    | `contactBlockedNotification`    | `HelpCrunch.blockedKey` (`"blocked"`)         |
| `.HCAgentMessage`      | `agentMessageNotification`      | `HelpCrunch.messageKey`: `HCChatMessage`      |
| `.HCCustomerMessage`   | `customerMessageNotification`   | `HelpCrunch.messageKey`: `HCChatMessage`      |
| `.HCPreChatFormSubmit` | `preChatFormSubmitNotification` | `HelpCrunch.userDataKey`: the form's fields   |
| `.HCStateChanged`      | `stateChangedNotification`      | `HelpCrunch.stateKey`: `HCState.rawValue`     |

`HCChatMessage` has the fields of `message` of the web events, by the same names: `chat`, `id`, `cid`,
`authorName` (`author_name`), `text`, `time` (a `Date`) and `file`. In Objective-C `id` is `messageId`.

```swift
NotificationCenter.default.addObserver(forName: .HCNewUnreadChat, object: nil, queue: .main) { note in
    let unread = note.userInfo?[HelpCrunch.unreadChatsKey] as? Int ?? 0
    // update a badge
}
```

## Push

In HelpCrunch settings → Channels → Mobile SDK → your iOS app, upload the app's APNs push certificate as a
`.p12` file (with its passphrase, if it has one) and enter the app's Bundle ID. The settings take only a
`.p12` certificate, not an APNs authentication key (`.p8`). Then:

```swift
// application(_:didFinishLaunchingWithOptions:)
HelpCrunch.setUseHelpCrunchPushNotificationDelegate(true)  // the SDK opens the chat of a tapped push
try await HelpCrunch.registerForRemoteNotifications()

// application(_:didRegisterForRemoteNotificationsWithDeviceToken:)
HelpCrunch.setPushToken(deviceToken)
```

With a notification delegate of your own, pass HelpCrunch pushes on:
`if HelpCrunch.isHelpCrunchNotification(userInfo) { HelpCrunch.didReceiveRemoteNotification(userInfo) }`. Pass
the APNs token, not a Firebase (FCM) token; `setPushToken(_:)` also takes it as a hex string.

## Settings after setup

Each setter replaces its `HCOptions` value until the next `initialize`, which takes every value from its
options again. A widget that is not ready yet gets the value when it is.

```swift
HelpCrunch.setLocalization("uk")            // "": the language the widget picks itself, as on the web
HelpCrunch.setKnowledgeBaseLocalization("uk")
HelpCrunch.setWidgetColor(.systemTeal)
HelpCrunch.setWidgetLogo(logoURL)
HelpCrunch.setChatViewType(.chatFirst)
try HelpCrunch.setOperatingHours(HCOperatingHours(timezone: "Europe/Kyiv", hours: [
    .monday: HCWorkingDay(from: "09:00", to: "18:00"),
], switcherType: .team))                    // .chat: the hours enable the widget itself
HelpCrunch.muteNotificationSound(true)      // also before initialize; kept across initialize
```

## Errors

The SDK throws `HCError`, as the web widget's `onError` reports an error:

- `method`: the call that failed, by its web name (`"updateUser"`, `"sendUserMessage"`, `"initialize"`).
- `code`: the web widget's code (`InvalidProfile`, `InvalidCustomData`, `ProfileNotWritten`, `ContactBlocked`,
  `SessionClosed`, `AnotherIdentity`, `InvalidSignature`, `InvalidRequest`, `WidgetDisabled`,
  `ChannelNotFound`, `WidgetUnavailable`, `FeatureUnavailable`, `ChatLimitReached`, `EmptyText`,
  `FirstMessagePending`, `LogoutFailed`), or the SDK's own
  (`InvalidArguments`, `NotInitialized`, `InvalidConfiguration`, `Timeout`, `NetworkUnavailable`,
  `LoadFailed`, `SdkUnsupported`, `CommandRejected`, `JavaScriptFailed`, `UserChanged`, `PresentationFailed`).
  A refusal of the widget without a code is `CommandRejected`, with the cause in `reason`.
- `errors`: the refused fields of a user, e.g. `["email": "InvalidType"]`.
- `reason`: an explanation for the log.

`updateUser`, `userAuth` and `updateUserData` throw the widget's refusal of the user (the codes above with
`errors`). The SDK adds `Timeout` when the widget does not tell the end of the call in 60 seconds,
`LoadFailed` when the widget page loads again first (the load carries the update) and `UserChanged` when
`initialize` came first.

A call waits 30 seconds for a widget that is not ready, then throws `Timeout`, or why the widget failed to
load: `NetworkUnavailable`, `LoadFailed` or `WidgetDisabled`. `ChannelNotFound`, `SdkUnsupported` and
`InvalidConfiguration` come at once: only another `initialize` helps.

```swift
do {
    try await HelpCrunch.sendUserMessage(text)
} catch let error as HCError where error.code == .chatLimitReached {
    // try again later
}
```

In Objective-C the `NSError` (domain `HelpCrunch.errorDomain`) carries them in `userInfo` under
`HelpCrunch.errorCodeKey`, `errorMethodKey` and `errorFieldsKey`.

## Migration from 4.x

Version 5 shows the HelpCrunch widget instead of native chat screens, so its look is set in the HelpCrunch
admin panel; there is no application secret and no theme. The main changes:

| 4.x                                       | 5.0                                                      |
| ----------------------------------------- | -------------------------------------------------------- |
| `HCSConfiguration(forOrganization:…)`     | `HCOptions(organization:appId:)`                         |
| `HelpCrunch.initWith(_:user:completion:)` | `HelpCrunch.initialize(with:user:)`                      |
| `HCSUser`                                 | `HCUser`                                                 |
| `HelpCrunch.show(from:completion:)`       | `HelpCrunch.openChat(from:)`                             |
| `HelpCrunch.isVisible()`                  | `HelpCrunch.isChatVisible`                               |
| `HelpCrunch.numberOfUnreadChats()`        | `try await HelpCrunch.getUnreadChatsNumber()`            |
| `HCSTheme.mainColor`, `bindTheme(_:)`     | `HCOptions.widgetColor`, `HelpCrunch.setWidgetColor(_:)` |
| `logout(completion:)`                     | `try await HelpCrunch.logout()`                          |

The 5.0 pre-releases had other names too (`setup(with:user:)`, `HCConfiguration`, `.HCChatIsOpened`,
`HCState.userBlocked`, ...); the raw strings of the notifications changed with them, and the unread count's
`userInfo` key is now `"unreadChats"`. See the changelog of the release.

## Name map

One name for one thing on the web, iOS and Android:

| Web (`HelpCrunch('…')`)        | iOS                                                    | Android                              |
| ------------------------------ | ------------------------------------------------------ | ------------------------------------ |
| `init`                         | `HelpCrunch.initialize(with:user:)`, `HCOptions`       | `HelpCrunch.initialize`, `HCOptions` |
| `openChat`                     | `openChat(from:)`                                      | `openChat`                           |
| `openChatById`                 | `openChatById(_:from:)`                                | `openChatById`                       |
| `closeChat`                    | `closeChat()`                                          | `closeChat`                          |
| `openKBArticle`                | `openKBArticle(articleId:lang:from:)`                  | `openKBArticle`                      |
| `sendUserMessage`              | `sendUserMessage(_:)`                                  | `sendUserMessage`                    |
| `typeUserMessage`              | `typeUserMessage(_:)`                                  | `typeUserMessage`                    |
| `trackEvent`                   | `trackEvent(_:data:)`                                  | `trackEvent`                         |
| `sendProactiveChatAutoMessage` | `sendProactiveChatAutoMessage(autoMessageId:isMuted:)` | `sendProactiveChatAutoMessage`       |
| `updateUser`                   | `updateUser(_:)`                                       | `updateUser`                         |
| `userAuth`                     | `userAuth(_:)`                                         | `userAuth`                           |
| `updateUserData`               | `updateUserData(_:signature:)`                         | `updateUserData`                     |
| `logout`                       | `logout()`                                             | `logout`                             |
| `setLocalization`              | `setLocalization(_:)`                                  | `setLocalization`                    |
| `setKnowledgeBaseLocalization` | `setKnowledgeBaseLocalization(_:)`                     | `setKnowledgeBaseLocalization`       |
| `setWidgetColor`               | `setWidgetColor(_:)`                                   | `setWidgetColor`                     |
| `setWidgetLogo`                | `setWidgetLogo(_:)`                                    | `setWidgetLogo`                      |
| `setChatViewType`              | `setChatViewType(_:)`                                  | `setChatViewType`                    |
| `setOperatingHours`            | `setOperatingHours(_:)`                                | `setOperatingHours`                  |
| `muteNotificationSound`        | `muteNotificationSound(_:)`                            | `muteNotificationSound`              |
| `setPushToken`                 | `setPushToken(_:)`                                     | `setPushToken`                       |
| `getUnreadChatsNumber`         | `getUnreadChatsNumber()`                               | `getUnreadChatsNumber`               |
| `onChatOpen`                   | `.HCChatOpen`                                          | `ON_CHAT_OPEN`                       |
| `onChatClose`                  | `.HCChatClose`                                         | `ON_CHAT_CLOSE`                      |
| `onNewUnreadChat`              | `.HCNewUnreadChat`                                     | `ON_NEW_UNREAD_CHAT`                 |
| `onContactBlocked`             | `.HCContactBlocked`                                    | `ON_CONTACT_BLOCKED`                 |
| `onAgentMessage`               | `.HCAgentMessage`                                      | `ON_AGENT_MESSAGE`                   |
| `onCustomerMessage`            | `.HCCustomerMessage`                                   | `ON_CUSTOMER_MESSAGE`                |
| `onPreChatFormSubmit`          | `.HCPreChatFormSubmit`                                 | `ON_PRE_CHAT_FORM_SUBMIT`            |
| `onError`                      | a thrown `HCError` (`method`, `code`, `errors`)        | the callback's `onError`             |

Arguments and fields keep the web names too, in Swift style: `articleId` and `lang` of `openKBArticle`,
`autoMessageId` of `sendProactiveChatAutoMessage`, `switcherType` of `setOperatingHours`, `authorName` for
`author_name` of the message events.

## Examples

Small apps that use the SDK of this repository: [Swift](Examples/DemoSwift) and
[Objective-C](Examples/DemoObjc).

## Documentation

- [Mobile SDKs](https://docs.helpcrunch.com/en/mobile-sdks)
- [JS API methods](https://docs.helpcrunch.com/en/developers/methods) and
  [events](https://docs.helpcrunch.com/en/developers/events) of the web widget, which the SDK follows

## License

Apache License 2.0, see [LICENSE](LICENSE).
