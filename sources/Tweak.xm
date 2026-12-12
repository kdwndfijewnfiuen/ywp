
#import <UIKit/UIKit.h>
#import "GlassMenu.h"

%ctor {
    dispatch_async(dispatch_get_main_queue(), ^{
        [YWPGlassMenu installIfNeeded];

        [[NSNotificationCenter defaultCenter]
            addObserverForName:UIApplicationDidBecomeActiveNotification
            object:nil
            queue:[NSOperationQueue mainQueue]
            usingBlock:^(__unused NSNotification *notification) {
                [YWPGlassMenu installIfNeeded];
            }];
    });
}
