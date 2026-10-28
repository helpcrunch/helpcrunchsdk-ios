#import <UIKit/UIKit.h>

#import "HCSConfiguration.h"
#import "HCSTheme.h"
#import "HCSUser.h"

#pragma mark - SDK Notification Events

/**
 Called on tap on corresponding data type. URL will be in userInfo[@"data"]
 */
FOUNDATION_EXTERN NSString * _Nonnull const HCSURLNotification;
FOUNDATION_EXTERN NSString * _Nonnull const HCSImageURLNotification;
FOUNDATION_EXTERN NSString * _Nonnull const HCSFileURLNotification;

/**
 Will be called when SDK state is changed
 */
FOUNDATION_EXTERN NSString * _Nonnull const HCSStateChangedNotification;

/**
 Will be called on user's first sent message
 */
FOUNDATION_EXTERN NSString * _Nonnull const HCSUserStartedChatNotification;

/**
 Will be called from both Prechat Form and Chat screens
 */
FOUNDATION_EXTERN NSString * _Nonnull const HCSUserClosedChatNotification;

/**
 Will be called each time number of unread chats changes. Could be called outside of main thread.
 */
FOUNDATION_EXTERN NSString * _Nonnull const HCSUnreadChatsNotification;

/**
 HelpCrunch SDK State
 
 - HCSUnknownState: Default state
 
 - HCSReadyState: SDK completed initialization and ready to use
 
 - HCSLoadingState: SDK is initializating
 
 - HCSUserIsBlockedState: Current user is blocked
 
 - HCSErrorState: SDK has failed to initialize
 
 - HCSHiddenState: Chat widget was hidden from the service
 */
typedef NS_ENUM(NSUInteger, HCSState) {
    /// Default state
    HCSIdleState,
    /// SDK completed initialization and ready to use
    HCSReadyState,
    /// SDK is initializating
    HCSLoadingState,
    /// Current user is blocked
    HCSUserIsBlockedState,
    /// SDK has failed to initialize
    HCSErrorState,
    /// Chat widget was hidden from the service
    HCSHiddenState
};

static NSString * _Nonnull const HCSSDKVersion = @"4.5.7";

typedef void (^HCSCompletionHandler)(NSError * _Nullable error);

@interface HelpCrunch : NSObject

#pragma mark - State of the SDK

/**
 Initialize HelpCrunch sdk. You must call this method before any other SDK methods (except Theme methods)
 
 @param configuration Organization, ApplicationId and ApplicationSecret are required parameters. Everything else - optional.
 @param user You can apply user from beginning. If needed, use updateUser:completion method
 @param completion Will be called when HelpCrunch SDK completed initializtion
 */
+ (void)initWithConfiguration:(HCSConfiguration * _Nonnull)configuration
                         user:(HCSUser * _Nullable)user
                   completion:(HCSCompletionHandler _Nullable)completion;

+ (void)bindConfiguration:(HCSConfiguration * _Nonnull)configuration;
+ (HCSConfiguration * _Nonnull)configuration;

/**
 Actual state of SDK
 
 @return HCSState
 */
+ (HCSState)state;

/**
 Logout current user and remove current chat.
 If you require some user attributes, user will be prompted with Prechat Form screen on next showFromController:completion: call
 @param completion will be executed on successfull logout
 */
+ (void)logoutWithCompletion:(HCSCompletionHandler _Nullable)completion;

+ (void)updateUser:(HCSUser * _Nullable)user completion:(HCSCompletionHandler _Nullable)completion;

#pragma mark - Theming

+ (HCSTheme * _Nonnull)darkTheme;
+ (HCSTheme * _Nonnull)lightTheme;
+ (HCSTheme * _Nonnull)currentTheme;

+ (void)bindTheme:(HCSTheme * _Nonnull)theme;

#pragma mark - View Controllers

/**
 Returns true if Prechat Form or Chat view controllers currently on the screen
 */
+ (BOOL)isVisible;

/**
 Returns state of "Widget is shown" property which you can change on web interface
 */
+ (BOOL)isWidgetVisible;

/**
 Shows Prechat Form or Chat view controller presented from given View Controller
 
 @param viewController - view controller to be presented from. If nil - SDK will try to find topmost View Controller in current hierarchy. 
 @param completion - block, that will be executed on completion of presenting animation
 */
+ (void)showFromController:(UIViewController * _Nullable)viewController completion:(HCSCompletionHandler _Nullable)completion;

+ (void)showFromController:(UIViewController * _Nullable)viewController
                  viewType:(HCSViewType)viewType
                completion:(HCSCompletionHandler _Nullable)completion;

+ (void)showKBFromController:(UIViewController * _Nullable)viewController
                      forURL:(NSURL * _Nonnull)url
        forceLanguageFromURL:(BOOL)forceLanguage
                  completion:(HCSCompletionHandler _Nullable)completion;

+ (void)showKBFromController:(UIViewController * _Nullable)viewController
                    viewType:(HCSViewType)viewType
                      forURL:(NSURL * _Nonnull)url
        forceLanguageFromURL:(BOOL)forceLanguage
                  completion:(HCSCompletionHandler _Nullable)completion;

+ (void)setKBLanguage:(NSString * _Nonnull)languageCode;

/**
 Will dismiss HelpCrunch screens if any presented.
 Completion block won't fire if no HelpCrunch screen presented. Use [isVisible] method to check.
 
 @param completion - block, that will be executed on completion of dismissing animation.
 */
+ (void)dismissChatWithCompletion:(HCSCompletionHandler _Nullable)completion;

#pragma mark - Push Notifications

/**
 Standard UserNotification permissions request.
 */
+ (void)registerForRemoteNotifications;

/**
 Use this method on app launch if you plan to use your own UNUserNotificationCenterDelegate
 */
+ (void)disablePushNotificationDelegate;

/**
 Method for using in your `UNUserNotificationCenterDelegate` class.
 Indicates whether should you show notification or not.
 For example you will not want to show notification for chat that is currently on the screen.
 */
+ (BOOL)userNotificationCenterShouldPresentNotification:(UNNotification * _Nonnull)notification;

/**
 Add your push notification device token to HelpCrunch
 
 @param deviceToken raw token data from AppDelegate's didRegisterForRemoteNotificationsWithDeviceToken: method
 */
+ (void)setDeviceToken:(NSData * _Nonnull)deviceToken;

+ (BOOL)didReceiveRemoteNotification:(NSDictionary * _Nonnull)userInfo;
+ (BOOL)isHelpCrunchNotification:(NSDictionary * _Nonnull)notification;

+ (void)trackEvent:(NSString * _Nonnull)event;
+ (void)trackEvent:(NSString * _Nonnull)event data:(NSDictionary * __nullable)data;

#pragma mark - Messages

/**
 Number of unread chats. Will be reduced after user clicks on chat
 */
+ (NSUInteger)numberOfUnreadChats;

/**
 Will send your text message to the current active chat. If none - it will create a new chat.
 If current active chat is chat with Automatic/Manual messages - it will create new chat with them.
 
 @param text - String
 @param completion - block, that will be executed on completion of message sending
 */
+ (void)sendMessageWithText:(NSString *_Nonnull)text completion:(HCSCompletionHandler _Nullable)completion NS_SWIFT_NAME(sendMessage(text:completion:));

@end

