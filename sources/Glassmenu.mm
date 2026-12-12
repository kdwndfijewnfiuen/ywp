
#import "GlassMenu.h"
#import <UIKit/UIKit.h>
#import <stdlib.h>
#import <math.h>

@interface YWPGlassMenu ()

@property (nonatomic, strong) UIButton *launcher;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, assign) BOOL isOpen;

- (NSString *)cudDirectory;
- (BOOL)hasCudFile:(NSString *)name;
- (NSString *)cudStatusText;
- (void)refreshFileStatus;
- (void)deleteCudFiles;
- (void)logout;
- (void)closeGame;
- (void)toggleMenu;

@end

@implementation YWPGlassMenu

#pragma mark - Singleton

+ (instancetype)shared {
    static YWPGlassMenu *instance;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        instance = [[YWPGlassMenu alloc] init];
    });

    return instance;
}

#pragma mark - Installation

+ (void)installIfNeeded {
    YWPGlassMenu *m = [self shared];

    UIWindow *window = nil;

    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive) {
            continue;
        }

        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }

        UIWindowScene *windowScene = (UIWindowScene *)scene;

        for (UIWindow *candidate in windowScene.windows) {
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

#pragma mark - CUD File Check

- (NSString *)cudDirectory {
    return [NSHomeDirectory()
        stringByAppendingPathComponent:
        @"Library/Private Documents/ywp_cud"];
}

- (BOOL)hasCudFile:(NSString *)name {
    NSString *path = [[self cudDirectory]
        stringByAppendingPathComponent:name];

    return [[NSFileManager defaultManager]
        fileExistsAtPath:path];
}

- (NSString *)cudStatusText {
    BOOL file00 = [self hasCudFile:@"data00.cud"];
    BOOL file01 = [self hasCudFile:@"data01.cud"];

    NSString *status00 = file00 ? @"あり" : @"なし";
    NSString *status01 = file01 ? @"あり" : @"なし";

    return [NSString stringWithFormat:
        @"data00.cud: %@  /  data01.cud: %@",
        status00,
        status01];
}

- (void)refreshFileStatus {
    self.statusLabel.text = [self cudStatusText];
}

#pragma mark - UI

- (void)buildOn:(UIWindow *)window {

    CGFloat width = window.bounds.size.width;
    CGFloat panelWidth = MIN(width - 36, 340);

    // Floating launcher

    self.launcher = [UIButton buttonWithType:UIButtonTypeSystem];

    self.launcher.frame = CGRectMake(18, 180, 56, 56);
    self.launcher.layer.cornerRadius = 28;

    self.launcher.backgroundColor =
        [UIColor colorWithRed:0.12 green:0.15 blue:0.22 alpha:0.96];

    self.launcher.layer.borderWidth = 1;
    self.launcher.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.25].CGColor;

    self.launcher.layer.shadowColor = UIColor.blackColor.CGColor;
    self.launcher.layer.shadowOpacity = 0.3;
    self.launcher.layer.shadowRadius = 12;
    self.launcher.layer.shadowOffset = CGSizeMake(0, 5);

    [self.launcher setTitle:@"Y" forState:UIControlStateNormal];
    [self.launcher setTitleColor:UIColor.whiteColor
                        forState:UIControlStateNormal];

    self.launcher.titleLabel.font =
        [UIFont boldSystemFontOfSize:25];

    [self.launcher addTarget:self
                      action:@selector(toggleMenu)
            forControlEvents:UIControlEventTouchUpInside];

    [window addSubview:self.launcher];

    // Main panel

    self.panel = [[UIView alloc] initWithFrame:
        CGRectMake((width - panelWidth) / 2, 0, panelWidth, 350)];

    self.panel.center = CGPointMake(
        width / 2,
        window.bounds.size.height / 2
    );

    self.panel.backgroundColor =
        [UIColor colorWithWhite:0.07 alpha:0.92];

    self.panel.layer.cornerRadius = 25;
    self.panel.layer.borderWidth = 1;
    self.panel.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.18].CGColor;

    self.panel.layer.shadowColor = UIColor.blackColor.CGColor;
    self.panel.layer.shadowOpacity = 0.35;
    self.panel.layer.shadowRadius = 22;
    self.panel.layer.shadowOffset = CGSizeMake(0, 10);

    self.panel.clipsToBounds = YES;
    self.panel.hidden = YES;
    self.panel.alpha = 0;

    // Dark blur

    UIBlurEffect *blurEffect =
        [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark];

    UIVisualEffectView *blur =
        [[UIVisualEffectView alloc] initWithEffect:blurEffect];

    blur.frame = self.panel.bounds;
    blur.autoresizingMask =
        UIViewAutoresizingFlexibleWidth |
        UIViewAutoresizingFlexibleHeight;

    [self.panel addSubview:blur];

    // Overlay

    UIView *overlay = [[UIView alloc] initWithFrame:self.panel.bounds];

    overlay.backgroundColor =
        [UIColor colorWithWhite:0 alpha:0.35];

    overlay.autoresizingMask =
        UIViewAutoresizingFlexibleWidth |
        UIViewAutoresizingFlexibleHeight;

    [self.panel addSubview:overlay];

    // Title

    UILabel *title = [[UILabel alloc] initWithFrame:
        CGRectMake(20, 22, panelWidth - 75, 32)];

    title.text = @"YWP Account Manager";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:19];

    [self.panel addSubview:title];

    // Close button

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];

    close.frame = CGRectMake(panelWidth - 48, 17, 34, 34);

    [close setTitle:@"×" forState:UIControlStateNormal];
    [close setTitleColor:UIColor.whiteColor
                forState:UIControlStateNormal];

    close.titleLabel.font =
        [UIFont systemFontOfSize:27 weight:UIFontWeightLight];

    [close addTarget:self
              action:@selector(toggleMenu)
    forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:close];

    // Divider

    UIView *divider = [[UIView alloc] initWithFrame:
        CGRectMake(20, 67, panelWidth - 40, 1)];

    divider.backgroundColor =
        [UIColor colorWithWhite:1 alpha:0.15];

    [self.panel addSubview:divider];

    // Menu rows

    [self addMenuRow:@"アカウント一覧"
                   y:90
              action:nil];

    [self addMenuRow:@"アカウント切り替え"
                   y:153
              action:@selector(closeGame)];

    [self addMenuRow:@"ログアウト"
                   y:216
              action:@selector(logout)];

    // File status

    self.statusLabel = [[UILabel alloc] initWithFrame:
        CGRectMake(12, 275, panelWidth - 24, 25)];

    self.statusLabel.textColor =
        [UIColor colorWithWhite:1 alpha:0.75];

    self.statusLabel.font =
        [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];

    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.adjustsFontSizeToFitWidth = YES;
    self.statusLabel.minimumScaleFactor = 0.75;

    [self.panel addSubview:self.statusLabel];

    [window addSubview:self.panel];

    [self refreshFileStatus];
}

- (void)addMenuRow:(NSString *)text
                 y:(CGFloat)y
            action:(SEL)action {

    CGFloat width = self.panel.bounds.size.width;

    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];

    button.frame = CGRectMake(18, y, width - 36, 48);

    button.backgroundColor =
        [UIColor colorWithWhite:1 alpha:0.09];

    button.layer.cornerRadius = 13;
    button.layer.borderWidth = 1;

    button.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.08].CGColor;

    [button setTitle:text forState:UIControlStateNormal];

    [button setTitleColor:UIColor.whiteColor
                 forState:UIControlStateNormal];

    button.titleLabel.font =
        [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];

    if (action) {
        [button addTarget:self
                   action:action
         forControlEvents:UIControlEventTouchUpInside];
    }

    [self.panel addSubview:button];
}

#pragma mark - Menu Animation

- (void)toggleMenu {

    self.isOpen = !self.isOpen;

    [self refreshFileStatus];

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

#pragma mark - View Controller

- (UIViewController *)topViewController:(UIViewController *)controller {

    if (controller.presentedViewController) {
        return [self topViewController:controller.presentedViewController];
    }

    if ([controller isKindOfClass:[UINavigationController class]]) {
        UINavigationController *nav =
            (UINavigationController *)controller;

        return [self topViewController:nav.visibleViewController];
    }

    if ([controller isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tab =
            (UITabBarController *)controller;

        return [self topViewController:tab.selectedViewController];
    }

    return controller;
}

#pragma mark - Logout

- (void)logout {

    UIWindow *window = self.launcher.window;

    UIViewController *root = window.rootViewController;
    UIViewController *top = [self topViewController:root];

    if (!top) return;

    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"ログアウト"
                                            message:
         @"保存ファイル data00.cud と data01.cud を削除しますか？"
                                     preferredStyle:UIAlertControllerStyleAlert];

    UIAlertAction *cancel =
        [UIAlertAction actionWithTitle:@"キャンセル"
                                 style:UIAlertActionStyleCancel
                               handler:nil];

    UIAlertAction *confirm =
        [UIAlertAction actionWithTitle:@"削除して終了"
                                 style:UIAlertActionStyleDestructive
                               handler:^(__unused UIAlertAction *action) {

        [self deleteCudFiles];
    }];

    [alert addAction:cancel];
    [alert addAction:confirm];

    [top presentViewController:alert animated:YES completion:nil];
}

- (void)deleteCudFiles {

    NSFileManager *fm = [NSFileManager defaultManager];

    NSString *directory = [self cudDirectory];

    NSArray *files = @[
        @"data00.cud",
        @"data01.cud"
    ];

    NSError *lastError = nil;

    for (NSString *name in files) {

        NSString *path =
            [directory stringByAppendingPathComponent:name];

        if ([fm fileExistsAtPath:path]) {

            NSError *error = nil;

            BOOL success =
                [fm removeItemAtPath:path error:&error];

            if (!success) {
                lastError = error;
                break;
            }
        }
    }

    [self refreshFileStatus];

    if (lastError) {

        UIAlertController *alert =
            [UIAlertController alertControllerWithTitle:@"削除エラー"
                                                message:lastError.localizedDescription
                                         preferredStyle:UIAlertControllerStyleAlert];

        [alert addAction:
            [UIAlertAction actionWithTitle:@"OK"
                                     style:UIAlertActionStyleDefault
                                   handler:nil]];

        UIViewController *top =
            [self topViewController:self.launcher.window.rootViewController];

        [top presentViewController:alert animated:YES completion:nil];

        return;
    }

    exit(0);
}

#pragma mark - Account Switch

- (void)closeGame {
    exit(0);
}

@end
