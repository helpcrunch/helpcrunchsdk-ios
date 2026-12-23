#import "ViewController.h"
#import "AppDelegate.h"

@import HelpCrunchSDK;

@interface ViewController ()

@property (nonatomic, copy) NSArray<NSString *> *actions;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.actions = @[@"Sign in the test user", @"Track an event", @"Make the widget orange"];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(unreadChatsChanged:)
                                                 name:HelpCrunch.newUnreadChatNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(updateState)
                                                 name:HelpCrunch.stateChangedNotification
                                               object:nil];

    [self updateState];
}

#pragma mark - HelpCrunch events

- (void)unreadChatsChanged:(NSNotification *)notification {
    NSInteger unread = [notification.userInfo[HelpCrunch.unreadChatsKey] integerValue];
    NSString *title = unread > 0 ? [NSString stringWithFormat:@"Launch chat (%ld unread)", (long)unread] : @"Launch chat";

    [self.launchButton setTitle:title forState:UIControlStateNormal];
}

- (void)updateState {
    switch (HelpCrunch.state) {
        case HCStateIdle:
            self.sdkStateLabel.text = @"Idle";
            break;
        case HCStateLoading:
            self.sdkStateLabel.text = @"Loading";
            break;
        case HCStateReady:
            self.sdkStateLabel.text = @"Ready";
            break;
        case HCStateError:
            // InvalidConfiguration: the organization or the app ID in AppDelegate.m is empty
            self.sdkStateLabel.text = HelpCrunch.lastError.userInfo[HelpCrunch.errorCodeKey] ?: @"Error";
            break;
        case HCStateContactBlocked:
            self.sdkStateLabel.text = @"Contact is blocked";
            break;
    }
}

#pragma mark - IBActions

- (IBAction)buttonLaunchTouched:(id)sender {
    // No need to wait for the Ready state: the chat screen waits for the widget itself
    [HelpCrunch openChatFromViewController:self completion:nil];
}

- (IBAction)buttonLogoutTouched:(id)sender {
    self.logoutButton.enabled = NO;

    [HelpCrunch logoutWithCompletion:^(NSError * _Nullable error) {
        self.logoutButton.enabled = YES;
        [self showError:error];
    }];
}

#pragma mark - Actions

- (void)signIn {
    [HelpCrunch userAuth:[AppDelegate testUser] completion:^(NSError * _Nullable error) {
        [self showError:error];
    }];
}

- (void)trackEvent {
    [HelpCrunch trackEvent:@"demo_event"
                      data:@{@"screen": @"main", @"items": @[@1, @2]}
                completion:^(NSError * _Nullable error) {
        [self showError:error];
    }];
}

- (void)setWidgetColor {
    [HelpCrunch setWidgetColor:[UIColor colorWithRed:0.90 green:0.51 blue:0.15 alpha:1.00]];
}

/// Shows why an SDK call failed; nothing without an error.
- (void)showError:(nullable NSError *)error {
    if (!error) {
        return;
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"HelpCrunch"
                                                                   message:error.localizedDescription
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - UITableView delegate and source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.actions.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"actionCell";

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];

    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
    }

    cell.textLabel.text = self.actions[indexPath.row];

    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    switch (indexPath.row) {
        case 0:
            [self signIn];
            break;
        case 1:
            [self trackEvent];
            break;
        default:
            [self setWidgetColor];
            break;
    }
}

@end
