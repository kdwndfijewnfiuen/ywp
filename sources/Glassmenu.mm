
#import "GlassMenu.h"
#import <UIKit/UIKit.h>
#import <stdlib.h>
#import <math.h>

@interface YWPGlassMenu ()

@property (nonatomic, strong) UIButton *launcher;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) NSMutableArray *accounts;
@property (nonatomic, assign) NSInteger selectedSlot;
@property (nonatomic, assign) BOOL isOpen;

@end

@implementation YWPGlassMenu

#pragma mark - Singleton

+ (instancetype)shared {
    static YWPGlassMenu *instance;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        instance = [[YWPGlassMenu alloc] init];
        [instance loadAccounts];
    });

    return instance;
}

#pragma mark - Installation

+ (void)installIfNeeded {
    YWPGlassMenu *m = [self shared];

    UIWindow *window = nil;

    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive)
            continue;

        if (![scene isKindOfClass:[UIWindowScene class]])
            continue;

        UIWindowScene *ws = (UIWindowScene *)scene;

        for (UIWindow *candidate in ws.windows) {
            if (candidate.isKeyWindow) {
                window = candidate;
                break;
            }
        }

        if (window) break;
    }

    if (!window || m.launcher.superview) return;

    [m buildOn:window];
}

#pragma mark - Account Storage

- (void)loadAccounts {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;

    NSArray *saved = [defaults arrayForKey:@"YWPAccountSlots"];

    if (saved.count == 3) {
        self.accounts = [saved mutableCopy];
    } else {
        self.accounts = [NSMutableArray array];

        for (NSInteger i = 0; i < 3; i++) {
            [self.accounts addObject:@{
                @"name": @"",
                @"registered": @NO
            }];
        }
    }

    NSInteger selected =
        [defaults integerForKey:@"YWPSelectedSlot"];

    self.selectedSlot = MAX(0, MIN(selected, 2));
}

- (void)saveAccounts {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;

    [defaults setObject:self.accounts
                 forKey:@"YWPAccountSlots"];

    [defaults setInteger:self.selectedSlot
                  forKey:@"YWPSelectedSlot"];

    [defaults synchronize];
}

- (NSDictionary *)accountAt:(NSInteger)index {
    if (index < 0 || index >= 3) return nil;
    return self.accounts[index];
}

- (BOOL)isRegistered:(NSInteger)index {
    NSDictionary *account = [self accountAt:index];
    return [account[@"registered"] boolValue];
}

#pragma mark - UI

- (void)buildOn:(UIWindow *)window {

    CGFloat width = window.bounds.size.width;
    CGFloat panelWidth = MIN(width - 36, 340);

    self.launcher = [UIButton buttonWithType:UIButtonTypeSystem];
    self.launcher.frame = CGRectMake(18, 180, 56, 56);
    self.launcher.layer.cornerRadius = 28;
    self.launcher.backgroundColor =
        [UIColor colorWithRed:0.12 green:0.15 blue:0.22 alpha:0.96];

    self.launcher.layer.borderWidth = 1;
    self.launcher.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.25].CGColor;

    [self.launcher setTitle:@"Y" forState:UIControlStateNormal];
    [self.launcher setTitleColor:UIColor.whiteColor
                        forState:UIControlStateNormal];

    self.launcher.titleLabel.font =
        [UIFont boldSystemFontOfSize:25];

    [self.launcher addTarget:self
                      action:@selector(toggleMenu)
            forControlEvents:UIControlEventTouchUpInside];

    [window addSubview:self.launcher];

    self.panel = [[UIView alloc] initWithFrame:
        CGRectMake((width - panelWidth) / 2, 0, panelWidth, 430)];

    self.panel.center = CGPointMake(
        width / 2,
        window.bounds.size.height / 2
    );

    self.panel.backgroundColor =
        [UIColor colorWithWhite:0.07 alpha:0.96];

    self.panel.layer.cornerRadius = 25;
    self.panel.layer.borderWidth = 1;
    self.panel.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.18].CGColor;

    self.panel.clipsToBounds = YES;
    self.panel.hidden = YES;
    self.panel.alpha = 0;

    UIBlurEffect *effect =
        [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark];

    UIVisualEffectView *blur =
        [[UIVisualEffectView alloc] initWithEffect:effect];

    blur.frame = self.panel.bounds;
    blur.autoresizingMask =
        UIViewAutoresizingFlexibleWidth |
        UIViewAutoresizingFlexibleHeight;

    [self.panel addSubview:blur];

    UIView *overlay =
        [[UIView alloc] initWithFrame:self.panel.bounds];

    overlay.backgroundColor =
        [UIColor colorWithWhite:0 alpha:0.35];

    overlay.autoresizingMask =
        UIViewAutoresizingFlexibleWidth |
        UIViewAutoresizingFlexibleHeight;

    [self.panel addSubview:overlay];

    UILabel *title =
        [[UILabel alloc] initWithFrame:CGRectMake(20, 20, panelWidth - 70, 35)];

    title.text = @"YWP Account Manager";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:19];

    [self.panel addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(panelWidth - 48, 17, 34, 34);

    [close setTitle:@"×" forState:UIControlStateNormal];
    [close setTitleColor:UIColor.whiteColor
                forState:UIControlStateNormal];

    close.titleLabel.font = [UIFont systemFontOfSize:27];

    [close addTarget:self
              action:@selector(toggleMenu)
    forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:close];

    UIView *divider =
        [[UIView alloc] initWithFrame:CGRectMake(20, 65, panelWidth - 40, 1)];

    divider.backgroundColor =
        [UIColor colorWithWhite:1 alpha:0.15];

    [self.panel addSubview:divider];

    for (NSInteger i = 0; i < 3; i++) {
        [self addAccountRow:i y:82];
    }

    UIButton *logout = [UIButton buttonWithType:UIButtonTypeSystem];

    logout.frame = CGRectMake(18, 285, panelWidth - 36, 45);
    logout.backgroundColor =
        [UIColor colorWithRed:0.75 green:0.15 blue:0.18 alpha:0.25];

    logout.layer.cornerRadius = 13;

    [logout setTitle:@"ログアウト"
            forState:UIControlStateNormal];

    [logout setTitleColor:UIColor.whiteColor
                 forState:UIControlStateNormal];

    [logout addTarget:self
               action:@selector(logout)
     forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:logout];

    self.statusLabel =
        [[UILabel alloc] initWithFrame:CGRectMake(15, 350, panelWidth - 30, 40)];

    self.statusLabel.textColor =
        [UIColor colorWithWhite:1 alpha:0.65];

    self.statusLabel.font =
        [UIFont systemFontOfSize:11];

    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 2;

    [self.panel addSubview:self.statusLabel];

    [window addSubview:self.panel];

    [self refreshUI];
}

#pragma mark - Account Rows

- (void)addAccountRow:(NSInteger)index y:(CGFloat)y {

    CGFloat width = self.panel.bounds.size.width;

    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];

    button.frame = CGRectMake(18, y, width - 36, 55);
    button.layer.cornerRadius = 13;
    button.tag = index;

    button.backgroundColor =
        [UIColor colorWithWhite:1 alpha:0.09];

    button.layer.borderWidth = 1;
    button.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.08].CGColor;

    button.contentHorizontalAlignment =
        UIControlContentHorizontalAlignmentLeft;

    button.titleEdgeInsets = UIEdgeInsetsMake(0, 15, 0, 0);

    [button setTitleColor:UIColor.whiteColor
                 forState:UIControlStateNormal];

    button.titleLabel.font =
        [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];

    [button addTarget:self
               action:@selector(accountPressed:)
     forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:button];
}

- (void)refreshUI {

    if (!self.panel) return;

    for (UIView *view in self.panel.subviews) {

        if (![view isKindOfClass:[UIButton class]])
            continue;

        UIButton *button = (UIButton *)view;

        if (button.tag < 0 || button.tag > 2)
            continue;

        if (button.frame.size.height != 55)
            continue;

        NSInteger index = button.tag;

        NSDictionary *account = [self accountAt:index];

        NSString *name = account[@"name"];
        BOOL registered = [self isRegistered:index];

        NSString *displayName =
            registered ? name : @"未登録";

        NSString *selected =
            self.selectedSlot == index && registered ? @"  ● 選択中" : @"";

        NSString *text = [NSString stringWithFormat:
            @"  %ld. %@%@", (long)(index + 1), displayName, selected];

        [button setTitle:text forState:UIControlStateNormal];

        button.backgroundColor =
            self.selectedSlot == index && registered
            ? [UIColor colorWithRed:0.15 green:0.35 blue:0.55 alpha:0.65]
            : [UIColor colorWithWhite:1 alpha:0.09];
    }

    self.statusLabel.text = [NSString stringWithFormat:
        @"登録数: %lu / 3    選択中: %ld",
        (unsigned long)[self registeredCount],
        (long)(self.selectedSlot + 1)];
}

- (NSInteger)registeredCount {

    NSInteger count = 0;

    for (NSInteger i = 0; i < 3; i++) {
        if ([self isRegistered:i]) count++;
    }

    return count;
}

#pragma mark - Account Actions

- (void)accountPressed:(UIButton *)sender {

    NSInteger index = sender.tag;

    if (![self isRegistered:index]) {
        [self showNamePrompt:index];
        return;
    }

    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:
            self.accounts[index][@"name"]
        message:@"アカウント操作"
        preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"このスロットを選択"
                                 style:UIAlertActionStyleDefault
                               handler:^(__unused UIAlertAction *action) {

        self.selectedSlot = index;
        [self saveAccounts];
        [self refreshUI];

        [self showMessage:
            @"スロットを選択しました。ゲーム公式の認証画面からログインしてください。"];
    }]];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"名前を変更"
                                 style:UIAlertActionStyleDefault
                               handler:^(__unused UIAlertAction *action) {
        [self showNamePrompt:index];
    }]];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"登録を削除"
                                 style:UIAlertActionStyleDestructive
                               handler:^(__unused UIAlertAction *action) {

        self.accounts[index] = @{
            @"name": @"",
            @"registered": @NO
        };

        if (self.selectedSlot == index) {
            self.selectedSlot = 0;
        }

        [self saveAccounts];
        [self refreshUI];
    }]];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"キャンセル"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [self presentAlert:alert];
}

- (void)showNamePrompt:(NSInteger)index {

    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:
            [NSString stringWithFormat:@"アカウント %ld",
             (long)(index + 1)]
        message:@"アカウント名を入力してください"
        preferredStyle:UIAlertControllerStyleAlert];

    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {

        field.placeholder = @"例：メインアカウント";

        if ([self isRegistered:index]) {
            field.text = self.accounts[index][@"name"];
        }
    }];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"保存"
                                 style:UIAlertActionStyleDefault
                               handler:^(__unused UIAlertAction *action) {

        NSString *name =
            [alert.textFields.firstObject.text
                stringByTrimmingCharactersInSet:
                NSCharacterSet.whitespaceAndNewlineCharacterSet];

        if (name.length == 0) return;

        self.accounts[index] = @{
            @"name": name,
            @"registered": @YES
        };

        self.selectedSlot = index;

        [self saveAccounts];
        [self refreshUI];
    }]];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"キャンセル"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [self presentAlert:alert];
}

#pragma mark - Alert

- (void)presentAlert:(UIAlertController *)alert {

    UIViewController *root =
        self.launcher.window.rootViewController;

    UIViewController *top = root;

    while (top.presentedViewController) {
        top = top.presentedViewController;
    }

    [top presentViewController:alert animated:YES completion:nil];
}

- (void)showMessage:(NSString *)message {

    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"Account Manager"
                                            message:message
                                     preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"OK"
                                 style:UIAlertActionStyleDefault
                               handler:nil]];

    [self presentAlert:alert];
}

#pragma mark - Logout

- (NSString *)cudDirectory {

    return [NSHomeDirectory()
        stringByAppendingPathComponent:
        @"Library/Private Documents/ywp_cud"];
}

- (void)logout {

    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"ログアウト"
                                            message:
         @"ログアウトしてゲームを終了しますか？"
                                     preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"キャンセル"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"終了"
                                 style:UIAlertActionStyleDestructive
                               handler:^(__unused UIAlertAction *action) {

        exit(0);
    }]];

    [self presentAlert:alert];
}

#pragma mark - Menu

- (void)toggleMenu {

    self.isOpen = !self.isOpen;

    [self refreshUI];

    self.panel.hidden = NO;

    [UIView animateWithDuration:0.22 animations:^{

        self.panel.alpha = self.isOpen ? 1.0 : 0.0;

        self.panel.transform = self.isOpen
            ? CGAffineTransformIdentity
            : CGAffineTransformMakeScale(0.94, 0.94);

        self.launcher.transform = self.isOpen
            ? CGAffineTransformMakeRotation((CGFloat)M_PI_4)
            : CGAffineTransformIdentity;

    } completion:^(BOOL finished) {

        if (!self.isOpen) {
            self.panel.hidden = YES;
        }
    }];
}

@end
