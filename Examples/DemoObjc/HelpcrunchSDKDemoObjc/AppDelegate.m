#import "AppDelegate.h"

@import HelpCrunchSDK;

// HelpCrunch settings → Channels → Mobile SDK → your iOS app
static NSString * const Organization = @""; // the subdomain: @"acme" for acme.helpcrunch.com
static NSString * const AppId = @"";

@implementation AppDelegate

+ (HCUser *)testUser {
    HCUser *user = [HCUser new];
    user.userId = @"testId";
    user.name = @"SDK Test User";
    user.company = @"Company LTD";
    // Create the attributes first: HelpCrunch settings → Contacts → Custom attributes. With a key that has none,
    // or a value of another type, no field of the user is saved (InvalidCustomData).
    // user.customData = @{@"plan": @"pro", @"seats": @5};
    // With identity verification on, the signature your backend computes for this user:
    // user.signature = signatureFromYourBackend;

    return user;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [self setupHelpCrunch];
    [self setupPushNotifications];

    return YES;
}

- (void)setupHelpCrunch {
    HCOptions *options = [[HCOptions alloc] initWithOrganization:Organization appId:AppId];
    options.logLevel = HCLogLevelWarning;
    // The look and the pre-chat form come from the HelpCrunch settings; the app can change some of them:
    // options.chatViewType = HCChatViewTypeKbFirst;
    // options.localization = @"de";

    // Returns at once, the widget loads in the background. Pass nil for an anonymous visitor.
    [HelpCrunch initializeWithOptions:options user:[AppDelegate testUser]];
}

- (void)setupPushNotifications {
    // The SDK opens the chat of a tapped HelpCrunch push. Set your own UNUserNotificationCenterDelegate
    // before this line: it keeps getting the other notifications.
    [HelpCrunch setUseHelpCrunchPushNotificationDelegate:YES];

    [HelpCrunch registerForRemoteNotificationsWithCompletion:^(NSError * _Nullable error) {
        if (error) {
            NSLog(@"HelpCrunch: no push notifications: %@", error.localizedDescription);
        }
    }];
}

- (void)application:(UIApplication *)application
didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [HelpCrunch setPushToken:deviceToken];
}

- (void)application:(UIApplication *)application
didFailToRegisterForRemoteNotificationsWithError:(NSError *)error {
    NSLog(@"HelpCrunch: no push token: %@", error.localizedDescription);
}

@end
