#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import "AxsDanceDancerSprite.h"
#import "AxsDanceStageView.h"
#import "AxsSpringBoardInterfaces.h"

@interface AxsAppiconDanceAnimator : NSObject

@property (nonatomic, strong) CADisplayLink *displayLink;
@property (nonatomic, assign) NSInteger state;
@property (nonatomic, assign) NSTimeInterval lastShakeTime;
@property (nonatomic, weak) SBRootFolderView *hiddenRootFolderView;
@property (nonatomic, assign) CGFloat savedRootFolderAlpha;
@property (nonatomic, assign) BOOL savedRootFolderUserInteraction;
@property (nonatomic, strong) AxsDanceStageView *stageView;
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) CALayer *widgetsLayer;
@property (nonatomic, strong) CALayer *iconsLayer;
@property (nonatomic, strong) NSMutableArray *dancers;
@property (nonatomic, strong) NSMutableArray *widgets;
@property (nonatomic, assign) NSInteger ballIndex;
@property (nonatomic, assign) CGFloat baseIconSize;
@property (nonatomic, assign) CGRect danceStageRect;
@property (nonatomic, assign) NSTimeInterval lastTimestamp;
@property (nonatomic, assign) NSTimeInterval phaseTime;
@property (nonatomic, assign) NSTimeInterval danceTime;

+ (instancetype)axs_appicondance_shared;
- (BOOL)axs_appicondance_isActive;
- (BOOL)axs_appicondance_canStartDanceInWindow:(UIWindow *)window iconManager:(id *)iconManager rootFolderView:(SBRootFolderView **)rootFolderView;
- (void)axs_appicondance_handleShakeFromWindow:(UIWindow *)window;
- (void)axs_appicondance_performShakeFromWindow:(UIWindow *)window;
- (void)axs_appicondance_collectIconViewsFromListView:(UIView *)listView
                                              inWindow:(UIWindow *)window
                                          fallbackInfo:(SBIconImageInfo)fallbackInfo
                                             seenIcons:(NSMutableSet *)seenIcons
                                             iconSizes:(NSMutableArray *)iconSizes
                                         dancerSprites:(NSMutableArray *)dancerSprites
                                         widgetSprites:(NSMutableArray *)widgetSprites
                                             noActions:(NSDictionary *)noActions;
- (void)axs_appicondance_startDanceInWindow:(UIWindow *)window;
- (void)axs_appicondance_beginReturnToHome;
- (void)axs_appicondance_stopImmediately;
- (void)axs_appicondance_startDisplayLink;
- (void)axs_appicondance_computeFigurePosesAtTime:(NSTimeInterval)time outPoses:(AxsDancePose *)outPoses count:(NSUInteger)count;
- (void)axs_appicondance_onFrame:(CADisplayLink *)displayLink;

@end
