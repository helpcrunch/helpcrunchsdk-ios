# HelpCrunch SDK Swift example

A small app that shows how to add HelpCrunch SDK 5 to an app: the setup, a signed-in user, the chat, the
unread count, events, logout and push notifications.

## Requirements

- Xcode 26.6 or newer, iOS 17 or newer
- An iOS app in HelpCrunch (settings → Channels → Mobile SDK): its app ID and your organization's subdomain

## Run

1. Clone this repository and open `Examples/DemoSwift/HelpcrunchSDKDemoSwift.xcodeproj`. There is nothing to
   install: the project takes the SDK of this repository with Swift Package Manager.
2. In `AppDelegate.swift`, fill in the organization (the subdomain only, `acme` for `acme.helpcrunch.com`) and
   the app ID.
3. Run the app. The state under the list becomes `Ready`; `InvalidConfiguration` means that one of the two is
   still empty.

In your own project, add the package by its URL instead, see [Install](../../README.md#install).

## What to look at

- `AppDelegate.swift`: the setup, the signed-in user and push notifications.
- `ViewController.swift`: opening the chat, the unread count, the SDK state, sign-in, logout, an event and the
  widget color.

The app signs in the test user at every start. To see an anonymous visitor, pass `nil` as the user of
`HelpCrunch.initialize(with:user:)`.

The pre-chat form, the theme and the texts of the widget are set in HelpCrunch, not in the app.

## Push notifications

Pushes need a real device, your own bundle identifier and team, and the **Push Notifications** capability
(target → Signing & Capabilities). Upload the APNs certificate as described in [Push](../../README.md#push).

## Moving from 4.x

See [Migration from 4.x](../../README.md#migration-from-4x).
