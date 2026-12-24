#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface AxsAppiconDanceQueueIcon : NSObject
@property (nonatomic, weak) UIView *iconView;
@end

@interface AxsAppiconDanceQueue : NSObject
@property (nonatomic, strong) NSMapTable *icons;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, assign) BOOL animationsApplied;
@property (nonatomic, assign) BOOL suspendedByEffect;
@property (nonatomic, assign) NSTimeInterval startTime;

+ (instancetype)axs_appicondance_shared;
- (BOOL)axs_appicondance_isLocked;
- (BOOL)axs_appicondance_isEditing;
- (BOOL)axs_appicondance_isAllowed;
- (NSArray *)axs_appicondance_orderedStates;
- (void)axs_appicondance_removeAnimationsFromState:(AxsAppiconDanceQueueIcon *)state;
- (void)axs_appicondance_removeAllAnimations;
- (CAKeyframeAnimation *)axs_appicondance_animationWithKeyPath:(NSString *)keyPath
                                                        values:(NSArray *)values
                                                      duration:(NSTimeInterval)duration
                                                     beginTime:(NSTimeInterval)beginTime;
- (void)axs_appicondance_addAnimationsToState:(AxsAppiconDanceQueueIcon *)state
                                        index:(NSUInteger)index
                                     duration:(NSTimeInterval)duration
                                    beginTime:(NSTimeInterval)beginTime;
- (NSTimeInterval)axs_appicondance_currentBeginTimeWithDuration:(NSTimeInterval)duration;
- (void)axs_appicondance_applyAnimations;
- (BOOL)axs_appicondance_animationsPresent;
- (void)axs_appicondance_timerFired:(NSTimer *)timer;
- (void)axs_appicondance_startTimerIfNeeded;
- (void)axs_appicondance_stopRunning;
- (void)axs_appicondance_refreshConfiguration;
- (void)axs_appicondance_suspend;
- (void)axs_appicondance_resumeIfPossible;
- (void)axs_appicondance_registerIconView:(UIView *)iconView;
- (void)axs_appicondance_unregisterIconView:(UIView *)iconView;
- (void)axs_appicondance_prepareForLayout:(UIView *)iconView;
@end
