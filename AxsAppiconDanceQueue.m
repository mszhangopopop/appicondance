#import "AxsAppiconDanceQueue.h"
#import "AxsAppiconDanceConfig.h"
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>
#import <math.h>

static id AxsObjectForSelector(id object, NSString *selectorName) {
    SEL selector = NSSelectorFromString(selectorName);
    if (![object respondsToSelector:selector]) {
        return nil;
    }
    return ((id (*)(id, SEL))objc_msgSend)(object, selector);
}

static BOOL AxsBoolForSelector(id object, NSString *selectorName) {
    SEL selector = NSSelectorFromString(selectorName);
    if (![object respondsToSelector:selector]) {
        return NO;
    }
    return ((BOOL (*)(id, SEL))objc_msgSend)(object, selector);
}

@implementation AxsAppiconDanceQueueIcon
@end

@implementation AxsAppiconDanceQueue

+ (instancetype)axs_appicondance_shared {
    static AxsAppiconDanceQueue *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[self alloc] init];
    });
    return shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _icons = [NSMapTable weakToStrongObjectsMapTable];
    }
    return self;
}

- (BOOL)axs_appicondance_isLocked {
    Class managerClass = NSClassFromString(@"SBLockScreenManager");
    if (!managerClass) {
        return NO;
    }
    id manager = AxsObjectForSelector(managerClass, @"sharedInstanceIfExists");
    if (!manager) {
        return NO;
    }
    if (AxsBoolForSelector(manager, @"isUILocked")) {
        return YES;
    }
    return AxsBoolForSelector(manager, @"isLockScreenVisible");
}

- (BOOL)axs_appicondance_isEditing {
    Class controllerClass = NSClassFromString(@"SBIconController");
    if (!controllerClass) {
        return NO;
    }
    id controller = AxsObjectForSelector(controllerClass, @"sharedInstanceIfExists");
    if (!controller) {
        controller = AxsObjectForSelector(controllerClass, @"sharedInstance");
        if (!controller) {
            return NO;
        }
    }
    id iconManager = AxsObjectForSelector(controller, @"iconManager");
    if (!iconManager) {
        return NO;
    }
    return AxsBoolForSelector(iconManager, @"isEditing");
}

- (BOOL)axs_appicondance_isAllowed {
    if (!self.running) {
        return NO;
    }
    if (self.suspendedByEffect) {
        return NO;
    }
    if ([self axs_appicondance_isLocked]) {
        return NO;
    }
    return ![self axs_appicondance_isEditing];
}

- (NSArray *)axs_appicondance_orderedStates {
    NSMutableArray *states = [NSMutableArray array];
    for (AxsAppiconDanceQueueIcon *state in self.icons.objectEnumerator) {
        UIView *iconView = state.iconView;
        if (iconView.window && !iconView.isHidden && iconView.alpha > 0.01) {
            [states addObject:state];
        }
    }
    [states sortUsingComparator:^NSComparisonResult(AxsAppiconDanceQueueIcon *first,
                                                     AxsAppiconDanceQueueIcon *second) {
        CGPoint firstCenter = first.iconView.center;
        CGPoint secondCenter = second.iconView.center;
        if (fabs(firstCenter.y - secondCenter.y) <= 1.0) {
            if (fabs(firstCenter.x - secondCenter.x) <= 1.0) {
                return NSOrderedSame;
            }
            return firstCenter.x < secondCenter.x ? NSOrderedAscending : NSOrderedDescending;
        }
        return firstCenter.y < secondCenter.y ? NSOrderedAscending : NSOrderedDescending;
    }];
    return states;
}

- (void)axs_appicondance_removeAnimationsFromState:(AxsAppiconDanceQueueIcon *)state {
    CALayer *layer = state.iconView.layer;
    [layer removeAnimationForKey:@"axs.queue.x"];
    [layer removeAnimationForKey:@"axs.queue.y"];
    [layer removeAnimationForKey:@"axs.queue.rotation"];
}

- (void)axs_appicondance_removeAllAnimations {
    for (AxsAppiconDanceQueueIcon *state in self.icons.objectEnumerator) {
        [self axs_appicondance_removeAnimationsFromState:state];
    }
    self.animationsApplied = NO;
}

- (CAKeyframeAnimation *)axs_appicondance_animationWithKeyPath:(NSString *)keyPath
                                                        values:(NSArray *)values
                                                      duration:(NSTimeInterval)duration
                                                     beginTime:(NSTimeInterval)beginTime {
    CAKeyframeAnimation *animation = [CAKeyframeAnimation animationWithKeyPath:keyPath];
    animation.values = values;
    animation.duration = duration;
    animation.repeatCount = HUGE_VALF;
    animation.additive = YES;
    animation.cumulative = NO;
    animation.beginTime = beginTime;
    return animation;
}

- (void)axs_appicondance_addAnimationsToState:(AxsAppiconDanceQueueIcon *)state
                                        index:(NSUInteger)index
                                     duration:(NSTimeInterval)duration
                                    beginTime:(NSTimeInterval)beginTime {
    NSMutableArray *xValues = [NSMutableArray arrayWithCapacity:49];
    NSMutableArray *yValues = [NSMutableArray arrayWithCapacity:49];
    NSMutableArray *rotationValues = [NSMutableArray arrayWithCapacity:49];
    double phase = (double)index * 0.42;
    for (NSUInteger i = 0; i < 49; i++) {
        double t = phase + duration * ((double)i / 48.0) * 0.5 * M_PI * 2.0;
        [xValues addObject:@(sin(t * 0.5) * 8.0 * 0.5)];
        [yValues addObject:@(sin(t + 0.15 * (double)index) * 10.0 * 0.5)];
        [rotationValues addObject:@(sin(t + 0.2 * (double)index) * 0.08 * 0.5)];
    }

    CALayer *layer = state.iconView.layer;
    [layer removeAnimationForKey:@"axs.queue.x"];
    [layer removeAnimationForKey:@"axs.queue.y"];
    [layer removeAnimationForKey:@"axs.queue.rotation"];
    [layer addAnimation:[self axs_appicondance_animationWithKeyPath:@"position.x"
                                                              values:xValues
                                                            duration:duration
                                                           beginTime:beginTime]
                 forKey:@"axs.queue.x"];
    [layer addAnimation:[self axs_appicondance_animationWithKeyPath:@"position.y"
                                                              values:yValues
                                                            duration:duration
                                                           beginTime:beginTime]
                 forKey:@"axs.queue.y"];
    [layer addAnimation:[self axs_appicondance_animationWithKeyPath:@"transform.rotation.z"
                                                              values:rotationValues
                                                            duration:duration
                                                           beginTime:beginTime]
                 forKey:@"axs.queue.rotation"];
}

- (NSTimeInterval)axs_appicondance_currentBeginTimeWithDuration:(NSTimeInterval)duration {
    NSTimeInterval now = CACurrentMediaTime();
    NSTimeInterval elapsed = now - self.startTime;
    if (elapsed < 0.0) {
        elapsed = 0.0;
    }
    return now - fmod(elapsed, duration);
}

- (void)axs_appicondance_applyAnimations {
    if (!self.running) {
        return;
    }
    if (!self.suspendedByEffect &&
        ![self axs_appicondance_isLocked] &&
        ![self axs_appicondance_isEditing]) {
        NSArray *states = [self axs_appicondance_orderedStates];
        if (states.count > 0) {
            NSTimeInterval beginTime = [self axs_appicondance_currentBeginTimeWithDuration:4.0];
            for (NSUInteger i = 0; i < states.count; i++) {
                [self axs_appicondance_addAnimationsToState:states[i]
                                                      index:i
                                                   duration:4.0
                                                  beginTime:beginTime];
            }
        }
        self.animationsApplied = states.count != 0;
        return;
    }
    if (self.animationsApplied) {
        [self axs_appicondance_removeAllAnimations];
    }
}

- (BOOL)axs_appicondance_animationsPresent {
    if (!self.animationsApplied) {
        return NO;
    }
    for (AxsAppiconDanceQueueIcon *state in [self axs_appicondance_orderedStates]) {
        if (![state.iconView.layer animationForKey:@"axs.queue.x"]) {
            return NO;
        }
    }
    return YES;
}

- (void)axs_appicondance_timerFired:(NSTimer *)timer {
    if (![self axs_appicondance_isAllowed]) {
        if (self.animationsApplied) {
            [self axs_appicondance_removeAllAnimations];
        }
    } else if (![self axs_appicondance_animationsPresent]) {
        [self axs_appicondance_applyAnimations];
    }
}

- (void)axs_appicondance_startTimerIfNeeded {
    if (!self.timer) {
        self.timer = [NSTimer timerWithTimeInterval:0.25
                                             target:self
                                           selector:@selector(axs_appicondance_timerFired:)
                                           userInfo:nil
                                            repeats:YES];
        [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
    }
}

- (void)axs_appicondance_stopRunning {
    self.running = NO;
    [self.timer invalidate];
    self.timer = nil;
    [self axs_appicondance_removeAllAnimations];
}

- (void)axs_appicondance_refreshConfiguration {
    if (![NSThread isMainThread]) {
        __weak AxsAppiconDanceQueue *weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf axs_appicondance_refreshConfiguration];
        });
        return;
    }
    AxsAppiconDanceConfig *config = [AxsAppiconDanceConfig axs_appicondance_shared];
    if (![config axs_appicondance_isEnabled] || ![config axs_appicondance_isQueueEnabled]) {
        [self axs_appicondance_stopRunning];
    } else {
        if (!self.running) {
            self.running = YES;
            self.startTime = CACurrentMediaTime();
            self.animationsApplied = NO;
        }
        [self axs_appicondance_startTimerIfNeeded];
        [self axs_appicondance_applyAnimations];
    }
}

- (void)axs_appicondance_suspend {
    if (![NSThread isMainThread]) {
        __weak AxsAppiconDanceQueue *weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf axs_appicondance_suspend];
        });
        return;
    }
    self.suspendedByEffect = YES;
    [self axs_appicondance_removeAllAnimations];
}

- (void)axs_appicondance_resumeIfPossible {
    if (![NSThread isMainThread]) {
        __weak AxsAppiconDanceQueue *weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf axs_appicondance_resumeIfPossible];
        });
        return;
    }
    self.suspendedByEffect = NO;
    [self axs_appicondance_refreshConfiguration];
}

- (void)axs_appicondance_registerIconView:(UIView *)iconView {
    if (!iconView || !iconView.window || !iconView.superview) {
        return;
    }
    UIView *ancestor = iconView.superview;
    NSUInteger depth = 0;
    while (YES) {
        if ([NSStringFromClass([ancestor class]) isEqualToString:@"SBIconListView"]) {
            break;
        }
        ancestor = ancestor.superview;
        if (!ancestor) {
            return;
        }
        BOOL tooDeep = depth > 1;
        depth++;
        if (tooDeep) {
            return;
        }
    }

    id location = AxsObjectForSelector(ancestor, @"iconLocation");
    if (![location isKindOfClass:[NSString class]]) {
        return;
    }
    if (![location isEqualToString:@"SBIconLocationRoot"] &&
        ![location isEqualToString:@"SBIconLocationDock"]) {
        return;
    }

    AxsAppiconDanceQueueIcon *state = [self.icons objectForKey:iconView];
    if (state) {
        return;
    }
    state = [[AxsAppiconDanceQueueIcon alloc] init];
    state.iconView = iconView;
    [self.icons setObject:state forKey:iconView];

    if ([self axs_appicondance_isAllowed]) {
        NSArray *states = [self axs_appicondance_orderedStates];
        NSUInteger index = [states indexOfObjectIdenticalTo:state];
        if (index != NSNotFound) {
            NSTimeInterval beginTime = [self axs_appicondance_currentBeginTimeWithDuration:4.0];
            [self axs_appicondance_addAnimationsToState:state
                                                  index:index
                                               duration:4.0
                                              beginTime:beginTime];
            self.animationsApplied = YES;
        }
    }
}

- (void)axs_appicondance_unregisterIconView:(UIView *)iconView {
    if (!iconView) {
        return;
    }
    AxsAppiconDanceQueueIcon *state = [self.icons objectForKey:iconView];
    if (state) {
        [self axs_appicondance_removeAnimationsFromState:state];
        [self.icons removeObjectForKey:iconView];
    }
}

- (void)axs_appicondance_prepareForLayout:(UIView *)iconView {
}

@end
