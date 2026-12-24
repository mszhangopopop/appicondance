#import "AxsMerryChristmasDesktop.h"
#import <objc/message.h>

static NSArray *AxsMerryChristmasArray(id value) {
    if ([value isKindOfClass:[NSSet class]]) {
        return [(NSSet *)value allObjects];
    }
    if ([value isKindOfClass:[NSOrderedSet class]]) {
        return [(NSOrderedSet *)value array];
    }
    if ([value isKindOfClass:[NSArray class]]) {
        return value;
    }
    return @[];
}

static UIView *AxsMerryChristmasImageView(UIView *view) {
    for (UIView *subview in view.subviews) {
        if (subview.hidden || subview.alpha < 0.01) {
            continue;
        }
        if ([NSStringFromClass([subview class]) containsString:@"IconImageView"]) {
            return subview;
        }
        UIView *found = AxsMerryChristmasImageView(subview);
        if (found) {
            return found;
        }
    }
    return nil;
}

static UIImage *AxsMerryChristmasIconImage(NSString *bundleID, CGFloat scale) {
    SEL selector = NSSelectorFromString(@"_applicationIconImageForBundleIdentifier:format:scale:");
    if (!bundleID || ![UIImage respondsToSelector:selector]) {
        return nil;
    }
    return ((UIImage *(*)(id, SEL, NSString *, NSInteger, CGFloat))objc_msgSend)(
        [UIImage class], selector, bundleID, 2, scale);
}

static void AxsMerryChristmasCollect(id folder, NSMutableOrderedSet<NSString *> *identifiers, NSUInteger depth) {
    if (!folder || depth >= 5 || identifiers.count >= 110) {
        return;
    }
    for (id list in AxsMerryChristmasArray(AxsMerryChristmasObject(folder, @"lists"))) {
        for (id icon in AxsMerryChristmasArray(AxsMerryChristmasObject(list, @"icons"))) {
            NSString *bundleID = AxsMerryChristmasBundleID(icon);
            if (bundleID) {
                [identifiers addObject:bundleID];
            } else {
                AxsMerryChristmasCollect(AxsMerryChristmasObject(icon, @"folder"), identifiers, depth + 1);
            }
            if (identifiers.count > 109) {
                return;
            }
        }
    }
}

@implementation AxsMerryChristmasDesktop {
    __weak UIView *_host;
    NSMapTable<UIView *, NSNumber *> *_hidden;
    NSMutableArray<AxsMerryChristmasItem *> *_items;
    NSMutableOrderedSet<NSString *> *_identifiers;
    double _side;
    NSUInteger _measured;
    id<AxsMerryChristmasStatusAssertion> _status;
}

- (NSArray<AxsMerryChristmasItem *> *)axs_merrychristmas_items {
    return _items;
}

- (double)axs_merrychristmas_side {
    return _side;
}

- (void)axs_merrychristmas_remember:(UIView *)view {
    if (view && !view.hidden && view.alpha > 0.01 && ![_hidden objectForKey:view]) {
        [_hidden setObject:@(view.alpha) forKey:view];
    }
}

- (void)axs_merrychristmas_scan:(UIView *)view home:(UIWindow *)home dock:(BOOL)dock {
    if (view.hidden || view.alpha < 0.01) {
        return;
    }
    NSString *name = NSStringFromClass([view class]);
    BOOL inDock = dock || [name containsString:@"Dock"];
    BOOL inHost = [view isDescendantOfView:_host];
    if (!dock && inDock && ![_host isDescendantOfView:view]) {
        [self axs_merrychristmas_remember:view];
    }
    if (inHost || inDock) {
        Class iconClass = NSClassFromString(@"SBIconView");
        if ([view isKindOfClass:iconClass]) {
            if (![name containsString:@"Widget"] && ![name containsString:@"Folder"]) {
                id icon = AxsMerryChristmasObject(view, @"icon");
                id folder = AxsMerryChristmasObject(icon, @"folder");
                NSString *bundleID = AxsMerryChristmasBundleID(icon);
                if (!folder && (!bundleID || ![_identifiers containsObject:bundleID])) {
                    UIView *imageView = AxsMerryChristmasImageView(view) ?: view;
                    CGRect rect = [imageView convertRect:imageView.bounds toCoordinateSpace:home];
                    double side = fmin(rect.size.width, rect.size.height);
                    if (side >= 20.0 && side <= 110.0 &&
                        CGRectContainsPoint(home.bounds, CGPointMake(CGRectGetMidX(rect), CGRectGetMidY(rect)))) {
                        UIImage *image = AxsMerryChristmasIconImage(bundleID, home.screen.scale);
                        if (!image) {
                            UIGraphicsImageRenderer *renderer =
                                [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(side, side)];
                            image = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
                                CGRect bounds = imageView.bounds;
                                CGFloat x = (side - bounds.size.width) * 0.5;
                                CGRect drawRect = CGRectMake(x, 0.0, bounds.size.width, bounds.size.height);
                                if (![imageView drawViewHierarchyInRect:drawRect afterScreenUpdates:NO]) {
                                    CGContextTranslateCTM(context.CGContext, x, 0.0);
                                    [imageView.layer renderInContext:context.CGContext];
                                }
                            }];
                            if (!image) {
                                return;
                            }
                        }
                        AxsMerryChristmasItem *item = [AxsMerryChristmasItem new];
                        item.axs_merrychristmas_origin = CGRectMake(CGRectGetMidX(rect) - side * 0.5,
                                                                   rect.origin.y, side, side);
                        item.axs_merrychristmas_image = image;
                        [_items addObject:item];
                        if (bundleID) {
                            [_identifiers addObject:bundleID];
                        }
                        _side += side;
                        _measured += 1;
                        [self axs_merrychristmas_remember:view];
                    }
                }
            }
            return;
        }
    }
    for (UIView *subview in view.subviews) {
        [self axs_merrychristmas_scan:subview home:home dock:inDock];
    }
}

- (instancetype)initWithHost:(UIView *)host {
    self = [super init];
    if (!self) {
        return nil;
    }
    _host = host;
    _hidden = [NSMapTable weakToStrongObjectsMapTable];
    _items = [NSMutableArray array];
    _identifiers = [NSMutableOrderedSet orderedSet];
    UIWindow *window = host.window;
    if (!window) {
        return nil;
    }

    NSMutableOrderedSet<UIWindow *> *windows = [NSMutableOrderedSet orderedSetWithObject:window];
    [windows addObjectsFromArray:window.windowScene.windows ?: @[]];
    SEL allWindows = NSSelectorFromString(@"allWindowsIncludingInternalWindows:onlyVisibleWindows:");
    id target = [UIWindow respondsToSelector:allWindows] ? (id)[UIWindow class] : (id)[UIApplication sharedApplication];
    if ([target respondsToSelector:allWindows]) {
        id result = ((id (*)(id, SEL, BOOL, BOOL))objc_msgSend)(target, allWindows, YES, YES);
        for (id candidate in AxsMerryChristmasArray(result)) {
            if (![candidate isKindOfClass:[UIWindow class]] || [(UIWindow *)candidate screen] != window.screen) {
                continue;
            }
            if ([(UIWindow *)candidate windowScene] != window.windowScene &&
                ![NSStringFromClass([candidate class]) containsString:@"FloatingDock"]) {
                continue;
            }
            [windows addObject:candidate];
        }
    }

    for (UIWindow *candidate in windows.array) {
        NSString *name = NSStringFromClass([candidate class]);
        if (candidate == window) {
            [self axs_merrychristmas_scan:candidate home:window dock:NO];
        } else {
            if ([name containsString:@"StatusBar"] && ![name containsString:@"Alert"]) {
                [self axs_merrychristmas_remember:candidate];
            }
            if ([name containsString:@"Dock"] || [name containsString:@"HomeScreen"]) {
                [self axs_merrychristmas_scan:candidate home:window dock:NO];
            }
        }
    }
    [self axs_merrychristmas_remember:host];
    _side = _measured ? fmax(_side / (double)_measured, 40.0) : 60.0;

    id controller = AxsMerryChristmasObject(NSClassFromString(@"SBIconController"), @"sharedInstance");
    id model = AxsMerryChristmasObject(controller, @"model");
    NSMutableOrderedSet<NSString *> *identifiers = [_identifiers mutableCopy];
    AxsMerryChristmasCollect(AxsMerryChristmasObject(model, @"rootFolder"), identifiers, 0);
    if (identifiers.count == _identifiers.count) {
        for (id icon in AxsMerryChristmasArray(AxsMerryChristmasObject(model, @"allIcons"))) {
            NSString *bundleID = AxsMerryChristmasBundleID(icon);
            if (bundleID) {
                [identifiers addObject:bundleID];
            }
            if (identifiers.count > 109) {
                break;
            }
        }
    }
    for (NSString *bundleID in identifiers) {
        if (_items.count > 109) {
            break;
        }
        if ([_identifiers containsObject:bundleID]) {
            continue;
        }
        UIImage *image = AxsMerryChristmasIconImage(bundleID, window.screen.scale);
        if (image) {
            AxsMerryChristmasItem *item = [AxsMerryChristmasItem new];
            item.axs_merrychristmas_image = image;
            [_items addObject:item];
        }
    }
    return self;
}

- (void)axs_merrychristmas_hide {
    Class assertionClass = NSClassFromString(@"SBAppStatusBarSettingsAssertion");
    SEL initializer = @selector(initWithStatusBarHidden:atLevel:reason:);
    NSMethodSignature *signature = [assertionClass instanceMethodSignatureForSelector:initializer];
    if (signature.numberOfArguments == 5) {
        const char *type = [signature getArgumentTypeAtIndex:3];
        if (type && memchr("qQiI", type[0], 5) &&
            [assertionClass instancesRespondToSelector:@selector(acquire)] &&
            [assertionClass instancesRespondToSelector:@selector(invalidate)]) {
            id assertion = ((id (*)(id, SEL, BOOL, NSInteger, NSString *))objc_msgSend)(
                [assertionClass alloc], initializer, YES, 5, @"AxsMerryChristmas");
            _status = assertion;
            [_status acquire];
        }
    }
    Class iconClass = NSClassFromString(@"SBIconView");
    for (UIView *view in _hidden) {
        if ([view isKindOfClass:iconClass]) {
            view.alpha = 0.0;
        } else {
            [UIView animateWithDuration:0.45 delay:0.0 options:6 animations:^{
                view.alpha = 0.0;
            } completion:nil];
        }
    }
}

- (void)axs_merrychristmas_restore {
    [_status invalidate];
    _status = nil;
    for (UIView *view in _hidden) {
        if (view.alpha == 0.0) {
            view.alpha = [[_hidden objectForKey:view] doubleValue];
        }
    }
    [_hidden removeAllObjects];
}

@end
