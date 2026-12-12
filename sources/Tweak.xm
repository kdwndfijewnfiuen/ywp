
#import <UIKit/UIKit.h>
#import "GlassMenu.h"

%ctor {
    dispatch_async(dispatch_get_main_queue(), ^{

        // アプリ起動時にメニューを初期化
        [YWPGlassMenu installIfNeeded];

        // アプリが復帰したときにも確認
        [[NSNotificationCenter defaultCenter]
            addObserverForName:UIApplicationDidBecomeActiveNotification
            object:nil
            queue:[NSOperationQueue mainQueue]
            usingBlock:^(__unused NSNotification *notification) {

                [YWPGlassMenu installIfNeeded];

            }];
    });
}
