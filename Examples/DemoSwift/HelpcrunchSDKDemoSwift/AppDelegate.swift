import UIKit
import HelpCrunchSDK

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    // HelpCrunch settings → Channels → Mobile SDK → your iOS app
    private let organization = "" // the subdomain: "acme" for acme.helpcrunch.com
    private let appId = ""

    /// The person signed in to your app.
    static var testUser: HCUser {
        var user = HCUser()
        user.userId = "testId"
        user.name = "SDK Test User"
        user.company = "Company LTD"
        // Create the attributes first: HelpCrunch settings → Contacts → Custom attributes. With a key that has none,
        // or a value of another type, no field of the user is saved (InvalidCustomData).
        // user.customData = ["plan": "pro", "seats": 5]
        // With identity verification on, the signature your backend computes for this user:
        // user.signature = signatureFromYourBackend

        return user
    }

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        setupHelpCrunch()
        setupPushNotifications()

        return true
    }

    private func setupHelpCrunch() {
        var options = HCOptions(organization: organization, appId: appId)
        options.logLevel = .warning
        // The look and the pre-chat form come from the HelpCrunch settings; the app can change some of them:
        // options.chatViewType = .kbFirst
        // options.localization = "de"

        // Returns at once, the widget loads in the background. Pass nil for an anonymous visitor.
        HelpCrunch.initialize(with: options, user: Self.testUser)
    }

    private func setupPushNotifications() {
        // The SDK opens the chat of a tapped HelpCrunch push. Set your own UNUserNotificationCenterDelegate
        // before this line: it keeps getting the other notifications.
        HelpCrunch.setUseHelpCrunchPushNotificationDelegate(true)

        Task {
            do {
                try await HelpCrunch.registerForRemoteNotifications()
            } catch {
                print("HelpCrunch: no push notifications: \(error.localizedDescription)")
            }
        }
    }

    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        HelpCrunch.setPushToken(deviceToken)
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("HelpCrunch: no push token: \(error.localizedDescription)")
    }
}
