#import "GlassMenu.h"
#import <QuartzCore/QuartzCore.h>
@interface YWPGlassMenu ()
@property(nonatomic,strong) UIButton *launcher;
@property(nonatomic,strong) UIView *panel;
@property(nonatomic,assign) BOOL opened;
@end
@implementation YWPGlassMenu
+ (instancetype)shared { static YWPGlassMenu *v; static dispatch_once_t t; dispatch_once(&t,^{v=[self new];}); return v; }
+ (void)installIfNeeded { YWPGlassMenu *m=[self shared]; UIWindow *w=UIApplication.sharedApplication.keyWindow; if(!w || m.launcher.superview) return; [m buildOn:w]; }
- (void)buildOn:(UIWindow *)w {
 self.launcher=[UIButton buttonWithType:UIButtonTypeSystem]; self.launcher.frame=CGRectMake(18,180,54,54); self.launcher.layer.cornerRadius=27; self.launcher.backgroundColor=[UIColor colorWithWhite:1 alpha:.22]; self.launcher.layer.borderWidth=1; self.launcher.layer.borderColor=[UIColor colorWithWhite:1 alpha:.4].CGColor; [self.launcher setTitle:@"Y" forState:UIControlStateNormal]; self.launcher.titleLabel.font=[UIFont boldSystemFontOfSize:23]; [self.launcher addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside]; [w addSubview:self.launcher];
 CGFloat width=MIN(w.bounds.size.width-36,340); self.panel=[[UIView alloc]initWithFrame:CGRectMake(18,245,width,280)]; self.panel.hidden=YES; self.panel.alpha=0; self.panel.layer.cornerRadius=25; self.panel.clipsToBounds=YES;
 UIVisualEffectView *glass;
 if(@available(iOS 26.0,*)) glass=[[UIVisualEffectView alloc]initWithEffect:[[UIGlassEffect alloc]init]];
 else glass=[[UIVisualEffectView alloc]initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThickMaterial]];
 glass.frame=self.panel.bounds; glass.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight; [self.panel addSubview:glass]; [w addSubview:self.panel];
 UILabel *title=[[UILabel alloc]initWithFrame:CGRectMake(18,14,width-70,32)]; title.text=@"YWP Account Manager"; title.font=[UIFont boldSystemFontOfSize:19]; [self.panel addSubview:title];
 UIButton *x=[UIButton buttonWithType:UIButtonTypeSystem]; x.frame=CGRectMake(width-48,8,40,40); [x setTitle:@"×" forState:UIControlStateNormal]; x.titleLabel.font=[UIFont systemFontOfSize:27]; [x addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside]; [self.panel addSubview:x];
 [self row:@"アカウント一覧" detail:@"アカウント管理メニュー" y:65];
 [self row:@"アカウント切り替え" detail:@"公式ログイン画面を利用" y:130];
 [self row:@"ログアウト" detail:@"公式ログアウト画面を利用" y:195];
}
- (void)row:(NSString *)name detail:(NSString *)detail y:(CGFloat)y {
 UILabel *l=[[UILabel alloc]initWithFrame:CGRectMake(14,y, self.panel.bounds.size.width-28,55)]; l.autoresizingMask=UIViewAutoresizingFlexibleWidth; l.numberOfLines=2; l.font=[UIFont systemFontOfSize:15 weight:UIFontWeightSemibold]; l.text=[NSString stringWithFormat:@"%@\n%@",name,detail]; l.backgroundColor=[UIColor colorWithWhite:1 alpha:.13]; l.layer.cornerRadius=14; l.clipsToBounds=YES; l.textAlignment=NSTextAlignmentCenter; [self.panel addSubview:l];
}
- (void)toggle { self.opened=!self.opened; self.panel.hidden=NO; [UIView animateWithDuration:.18 animations:^{ self.panel.alpha=self.opened?1:0; self.launcher.transform=self.opened?CGAffineTransformMakeRotation((CGFloat)M_PI_4):CGAffineTransformIdentity; } completion:^(__unused BOOL done){self.panel.hidden=!self.opened;}]; }
@end
