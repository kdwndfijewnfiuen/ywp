
#import "GlassMenu.h"
#import <UIKit/UIKit.h>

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

    UIWindow *w = nil;

    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive) {
            continue;
        }

        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }

        UIWindowScene *windowScene = (UIWindowScene *)scene;

        for (UIWindow *window in windowScene.windows) {
            if (window.isKeyWindow) {
                w = window;
                break;
            }
        }

        if (w) break;
    }

    if (!w || m.launcher.superview) return;

    [m buildOn:w];
}

- (void)buildOn:(UIWindow *)window {
    CGFloat width = window.bounds.size.width;

    self.launcher = [UIButton buttonWithType:UIButtonTypeSystem];
    self.launcher.frame = CGRectMake(18, 180, 54, 54);
    self.launcher.layer.cornerRadius = 27;
    self.launcher.backgroundColor = [UIColor colorWithWhite:0.12 alpha:0.88];
    self.launcher.layer.borderWidth = 1;
    self.launcher.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.25].CGColor;

    [self.launcher setTitle:@"Y" forState:UIControlStateNormal];
    [self.launcher setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.launcher.titleLabel.font = [UIFont boldSystemFontOfSize:24];

    [self.launcher addTarget:self
                      action:@selector(toggleMenu)
            forControlEvents:UIControlEventTouchUpInside];

    [window addSubview:self.launcher];

    self.panel = [[UIView alloc] initWithFrame:CGRectMake(
        (width - 300) / 2,
        150,
        300,
        330
    )];

    self.panel.layer.cornerRadius = 25;
    self.panel.clipsToBounds = YES;
    self.panel.hidden = YES;

    if (@available(iOS 26.0, *)) {
        UIGlassEffect *effect = [[UIGlassEffect alloc] init];
        UIVisualEffectView *glass =
            [[UIVisualEffectView alloc] initWithEffect:effect];

        glass.frame = self.panel.bounds;
        glass.autoresizingMask =
            UIViewAutoresizingFlexibleWidth |
            UIViewAutoresizingFlexibleHeight;

        [self.panel addSubview:glass];
    } else {
        UIBlurEffect *effect =
            [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark];

        UIVisualEffectView *blur =
            [[UIVisualEffectView alloc] initWithEffect:effect];

        blur.frame = self.panel.bounds;
        blur.autoresizingMask =
            UIViewAutoresizingFlexibleWidth |
            UIViewAutoresizingFlexibleHeight;

        [self.panel addSubview:blur];
    }

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 18, 260, 35)];
    title.text = @"YWP Account Manager";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:19];

    [self.panel addSubview:title];

    [self addMenuRow:@"アカウント一覧" y:75];
    [self addMenuRow:@"アカウント切り替え" y:135];
    [self addMenuRow:@"ログアウト" y:195];

    UILabel *footer = [[UILabel alloc] initWithFrame:CGRectMake(20, 275, 260, 25)];
    footer.text = @"Account Manager";
    footer.textColor = [UIColor colorWithWhite:1 alpha:0.55];
    footer.font = [UIFont systemFontOfSize:12];
    footer.textAlignment = NSTextAlignmentCenter;

    [self.panel addSubview:footer];

    [window addSubview:self.panel];
}

- (void)addMenuRow:(NSString *)text y:(CGFloat)y {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];

    button.frame = CGRectMake(15, y, 270, 48);
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
    button.layer.cornerRadius = 13;

    [button setTitle:text forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];

    button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];

    [self.panel addSubview:button];
}

- (void)toggleMenu {
    self.isOpen = !self.isOpen;

    self.panel.hidden = !self.isOpen;

    [UIView animateWithDuration:0.22 animations:^{
        self.launcher.transform = self.isOpen
            ? CGAffineTransformMakeRotation((CGFloat)M_PI_4)
            : CGAffineTransformIdentity;

        self.panel.alpha = self.isOpen ? 1.0 : 0.0;
    }];
}

@end
