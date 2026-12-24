#import "AxsAppiconDancePageEffects.h"
#import "AxsAppiconDanceConfig.h"

@interface AxsAppiconDancePageAnimator : NSObject
- (void)axs_appicondance_apply:(UIView *)view
                        offset:(CGFloat)offset
                       effects:(NSArray *)effects;
@end

@interface NSObject (AxsAppiconDancePageEffectsPrivate)
- (NSArray *)iconListViews;
- (void)enumerateIconViewsUsingBlock:(void (^)(UIView *iconView,
                                               NSUInteger index,
                                               BOOL *stop))block;
@end


__attribute__((visibility("hidden")))
NSArray *AxsAppiconDanceIconViews(UIView *view) {
    NSMutableArray *icons = [NSMutableArray array];
    [(id)view enumerateIconViewsUsingBlock:^(UIView *iconView, NSUInteger index, BOOL *stop) {
        [icons addObject:iconView];
    }];
    return icons;
}

@implementation AxsAppiconDancePageState
@end

@implementation AxsAppiconDancePageEffects

+ (instancetype)axs_appicondance_shared {
    static AxsAppiconDancePageEffects *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [self new];
    });
    return shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _animator = [AxsAppiconDancePageAnimator new];
        _states = [NSMapTable weakToStrongObjectsMapTable];
        _randomSeed = arc4random();
    }
    return self;
}

- (void)axs_appicondance_restore:(UIView *)listView {
    NSArray *states = [self.states objectForKey:listView];
    if (!states) {
        return;
    }
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    for (AxsAppiconDancePageState *state in states) {
        UIView *view = state.view;
        if (view) {
            view.layer.transform = state.transform;
            view.layer.position = state.position;
            view.alpha = state.alpha;
        }
    }
    [CATransaction commit];
    [self.states removeObjectForKey:listView];
}

- (void)axs_appicondance_capture:(UIView *)view
                            into:(NSMutableArray *)states
                            seen:(NSHashTable *)seen {
    if (!view || [seen containsObject:view]) {
        return;
    }
    [seen addObject:view];
    AxsAppiconDancePageState *state = [AxsAppiconDancePageState new];
    state.view = view;
    state.transform = view.layer.transform;
    state.position = view.layer.position;
    state.alpha = view.alpha;
    [states addObject:state];
}

- (void)axs_appicondance_scrollFolder:(id)folderView scrollView:(UIScrollView *)scrollView {
    NSDictionary *settings = [[AxsAppiconDanceConfig axs_appicondance_shared]
        axs_appicondance_pageSettings];
    BOOL enabled = NO;
    if ([[AxsAppiconDanceConfig axs_appicondance_shared] axs_appicondance_isEnabled]) {
        enabled = [settings[@"enabled"] boolValue];
    }

    NSArray *effects = @[@"cubeInside"];
    if ([settings[@"effects"] isKindOfClass:[NSArray class]]) {
        effects = settings[@"effects"];
    }

    static NSSet *knownEffects;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        knownEffects = [NSSet setWithArray:@[
            @"horizontalAntLines", @"verticalAntLines", @"cardHorizontal",
            @"cardVertical", @"scatter", @"chomp", @"cubeInside",
            @"cubeOutside", @"doubleHelix", @"hinge", @"hyperspace",
            @"iconCollection", @"pageFlip", @"pageTwist", @"psychospiral",
            @"spin", @"suck", @"vortex", @"wheel",
        ]];
    });
    NSPredicate *predicate = [NSPredicate predicateWithBlock:^BOOL(id object,
                                                                    NSDictionary *bindings) {
        return [object isKindOfClass:[NSString class]] &&
               [knownEffects containsObject:object];
    }];
    effects = [effects filteredArrayUsingPredicate:predicate];

    if (!enabled || effects.count == 0) {
        [self axs_appicondance_finishFolder:folderView];
        return;
    }

    if ([settings[@"random"] boolValue]) {
        effects = @[effects[self.randomSeed % effects.count]];
    }

    CGPoint contentOffset = scrollView.contentOffset;
    CGRect visibleRect = CGRectMake(contentOffset.x, contentOffset.y,
                                    scrollView.bounds.size.width,
                                    scrollView.bounds.size.height);
    for (UIView *listView in [folderView iconListViews]) {
        [self axs_appicondance_restore:listView];
        if (!CGRectIntersectsRect(listView.frame, visibleRect) ||
            listView.bounds.size.width <= 0.0) {
            continue;
        }

        NSMutableArray *states = [NSMutableArray array];
        NSHashTable *seen = [NSHashTable weakObjectsHashTable];
        [self axs_appicondance_capture:listView into:states seen:seen];
        for (UIView *subview in listView.subviews) {
            [self axs_appicondance_capture:subview into:states seen:seen];
        }
        if ([listView respondsToSelector:@selector(enumerateIconViewsUsingBlock:)]) {
            [listView enumerateIconViewsUsingBlock:^(UIView *iconView,
                                                     NSUInteger index,
                                                     BOOL *stop) {
                [self axs_appicondance_capture:iconView into:states seen:seen];
            }];
        }
        [self.states setObject:states forKey:listView];

        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        CGFloat offset = scrollView.contentOffset.x - listView.frame.origin.x;
        [self.animator axs_appicondance_apply:listView offset:offset effects:effects];
        [CATransaction commit];
    }
}

- (void)axs_appicondance_finishFolder:(id)folderView {
    for (UIView *listView in [folderView iconListViews]) {
        [self axs_appicondance_restore:listView];
    }
    self.randomSeed = arc4random();
}

- (void)axs_appicondance_refresh {
    for (UIView *listView in self.states.keyEnumerator.allObjects) {
        [self axs_appicondance_restore:listView];
    }
}

@end
