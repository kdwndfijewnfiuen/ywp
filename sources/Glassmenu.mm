
#import "GlassMenu.h"
#import <UIKit/UIKit.h>
#import <stdlib.h>

@interface YWPGlassMenu ()
@property (nonatomic, strong) UIButton *launcher;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, assign) BOOL isOpen;
@end

@implementation YWPGlassMenu

+ (instancetype)shared {
    static YWPGlassMenu *instance;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        instance = [[YWPGlassMenu alloc] init];
    });

    return instance;
}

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
    self.panel = [[UIView alloc] initWithFrame:CGRectMake(
        (width - panelWidth) / 2,
        0,
        panelWidth,
        350
    )];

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

    // Dark overlay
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

    close.titleLabel.font = [UIFont systemFontOfSize:27 weight:UIFontWeightLight];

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

    // Menu buttons
    [self addMenuRow:@"アカウント一覧"
                   y:90
              action:nil];

    [self addMenuRow:@"アカウント切り替え"
                   y:153
              action:@selector(closeGame)];

    [self addMenuRow:@"ログアウト"
                   y:216
              action:@selector(closeGame)];

    // Footer
    UILabel *footer = [[UILabel alloc] initWithFrame:
        CGRectMake(20, 300, panelWidth - 40, 25)];

    footer.text = @"YWP ACCOUNT MANAGER";
    footer.textColor =
        [UIColor colorWithWhite:1 alpha:0.42];

    footer.font = [UIFont systemFontOfSize:10 weight:UIFontWeightSemibold];
    footer.textAlignment = NSTextAlignmentCenter;

    [self.panel addSubview:footer];

    [window addSubview:self.panel];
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

- (void)toggleMenu {
    self.isOpen = !self.isOpen;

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

- (void)closeGame {
    exit(0);
}

@end
