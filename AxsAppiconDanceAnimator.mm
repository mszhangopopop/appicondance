#import "AxsAppiconDanceAnimator.h"
#import "AxsDanceWidgetSprite.h"
#import "AxsMotion.h"
#import <QuartzCore/QuartzCore.h>
#import <math.h>
#import <stdlib.h>

static UIImage *AxsSnapshotView(UIView *view) {
    if (!view || view.bounds.size.width < 1.0 || view.bounds.size.height < 1.0) {
        return nil;
    }
    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat defaultFormat];
    format.opaque = NO;
    format.scale = [UIScreen mainScreen].scale;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:view.bounds.size format:format];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        if (![view drawViewHierarchyInRect:view.bounds afterScreenUpdates:NO]) {
            [view.layer renderInContext:context.CGContext];
        }
    }];
}

static UIImage *AxsValidIconImage(UIImage *image) {
    if (!image || image.size.width < 4.0 || image.size.height < 4.0) {
        return nil;
    }
    CGImageRef cgImage = image.CGImage;
    if (!cgImage) {
        UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat defaultFormat];
        format.opaque = NO;
        format.scale = image.scale > 0.0 ? image.scale : [UIScreen mainScreen].scale;
        UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:image.size format:format];
        UIImage *redrawn = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
            [image drawInRect:CGRectMake(0.0, 0.0, image.size.width, image.size.height)];
        }];
        cgImage = redrawn.CGImage;
        if (!cgImage) {
            return nil;
        }
    }
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    if (!colorSpace) {
        return image;
    }
    uint8_t pixels[64] = {0};
    CGContextRef context = CGBitmapContextCreate(pixels, 4, 4, 8, 16, colorSpace, kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(colorSpace);
    if (!context) {
        return image;
    }
    CGContextDrawImage(context, CGRectMake(0.0, 0.0, 4.0, 4.0), cgImage);
    CGContextRelease(context);
    uint8_t maxAlpha = 0;
    for (NSInteger i = 0; i < 16; i++) {
        if (pixels[i * 4 + 3] > maxAlpha) {
            maxAlpha = pixels[i * 4 + 3];
        }
    }
    return maxAlpha > 19 ? image : nil;
}

static CALayer *AxsMakeSpriteLayer(CGRect frame, NSDictionary *noActions, UIImage *image, NSString *contentsGravity, CGFloat contentsScale) {
    CALayer *layer = [CALayer layer];
    layer.actions = noActions;
    layer.bounds = CGRectMake(0.0, 0.0, frame.size.width, frame.size.height);
    layer.position = CGPointMake(CGRectGetMidX(frame), CGRectGetMidY(frame));
    layer.contents = (__bridge id)image.CGImage;
    layer.contentsGravity = contentsGravity;
    layer.contentsScale = contentsScale;
    return layer;
}

static double AxsClamp01(double value) {
    double clamped = value > 1.0 ? 1.0 : value;
    return clamped < 0.0 ? 0.0 : clamped;
}

static double AxsEaseInOutCubic(double value) {
    double t = AxsClamp01(value);
    if (t < 0.5) {
        return 4.0 * t * t * t;
    }
    double u = -2.0 * t + 2.0;
    return 1.0 - 0.5 * u * u * u;
}

@implementation AxsAppiconDanceAnimator

+ (instancetype)axs_appicondance_shared {
    static AxsAppiconDanceAnimator *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[self alloc] init];
    });
    return shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _dancers = [NSMutableArray array];
        _widgets = [NSMutableArray array];
        _baseIconSize = 60.0;
        _state = 0;
    }
    return self;
}

- (BOOL)axs_appicondance_isActive {
    return self.state != 0;
}

- (BOOL)axs_appicondance_canStartDanceInWindow:(UIWindow *)window iconManager:(id *)iconManager rootFolderView:(SBRootFolderView **)rootFolderView {
    if (!window) {
        return NO;
    }
    Class lockScreenManagerClass = NSClassFromString(@"SBLockScreenManager");
    if (lockScreenManagerClass && [lockScreenManagerClass respondsToSelector:@selector(sharedInstanceIfExists)]) {
        id lockScreenManager = [lockScreenManagerClass sharedInstanceIfExists];
        if (lockScreenManager &&
            (([lockScreenManager respondsToSelector:@selector(isUILocked)] && [lockScreenManager isUILocked]) ||
             ([lockScreenManager respondsToSelector:@selector(isLockScreenVisible)] && [lockScreenManager isLockScreenVisible]))) {
            return NO;
        }
    }
    UIApplication *application = [UIApplication sharedApplication];
    if ([application respondsToSelector:@selector(_accessibilityFrontMostApplication)] &&
        [application _accessibilityFrontMostApplication]) {
        return NO;
    }
    Class iconControllerClass = NSClassFromString(@"SBIconController");
    if (!iconControllerClass) {
        return NO;
    }
    id iconController = nil;
    if ([iconControllerClass respondsToSelector:@selector(sharedInstanceIfExists)]) {
        iconController = [iconControllerClass sharedInstanceIfExists];
    }
    if (!iconController) {
        if (![iconControllerClass respondsToSelector:@selector(sharedInstance)]) {
            return NO;
        }
        iconController = [iconControllerClass sharedInstance];
        if (!iconController) {
            return NO;
        }
    }
    id manager = nil;
    id rootFolderController = nil;
    if ([iconController respondsToSelector:@selector(iconManager)]) {
        manager = [iconController iconManager];
        if (manager && [manager respondsToSelector:@selector(rootFolderController)]) {
            rootFolderController = [manager rootFolderController];
        }
    }
    if (!rootFolderController) {
        if (![iconController respondsToSelector:@selector(rootFolderController)]) {
            return NO;
        }
        rootFolderController = [iconController rootFolderController];
        if (!rootFolderController) {
            return NO;
        }
    }
    if (![rootFolderController respondsToSelector:@selector(rootFolderView)]) {
        return NO;
    }
    SBRootFolderView *folderView = [rootFolderController rootFolderView];
    if (!folderView) {
        return NO;
    }
    if (manager) {
        if ([manager respondsToSelector:@selector(openedFolder)] && [manager openedFolder]) {
            return NO;
        }
        if ([manager respondsToSelector:@selector(isEditing)] && [manager isEditing]) {
            return NO;
        }
        if ([manager respondsToSelector:@selector(rootFolderContentVisible)] && ![manager rootFolderContentVisible]) {
            return NO;
        }
    }
    if (iconManager) {
        *iconManager = manager;
    }
    if (rootFolderView) {
        *rootFolderView = folderView;
    }
    return YES;
}

- (void)axs_appicondance_handleShakeFromWindow:(UIWindow *)window {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self axs_appicondance_performShakeFromWindow:window];
    });
}

- (void)axs_appicondance_performShakeFromWindow:(UIWindow *)window {
    NSTimeInterval now = CACurrentMediaTime();
    if (now - self.lastShakeTime < 0.65) {
        return;
    }
    self.lastShakeTime = now;
    if (self.state == 0) {
        [self axs_appicondance_startDanceInWindow:window];
    } else if (self.state == 1 || self.state == 2) {
        [self axs_appicondance_beginReturnToHome];
    }
}

- (void)axs_appicondance_collectIconViewsFromListView:(UIView *)listView
                                              inWindow:(UIWindow *)window
                                          fallbackInfo:(SBIconImageInfo)fallbackInfo
                                             seenIcons:(NSMutableSet *)seenIcons
                                             iconSizes:(NSMutableArray *)iconSizes
                                         dancerSprites:(NSMutableArray *)dancerSprites
                                         widgetSprites:(NSMutableArray *)widgetSprites
                                             noActions:(NSDictionary *)noActions {
    if (!listView || listView.isHidden || listView.alpha < 0.05) {
        return;
    }
    NSMutableArray *iconViews = [NSMutableArray array];
    if ([listView respondsToSelector:@selector(enumerateIconViewsUsingBlock:)]) {
        [(SBIconListView *)listView enumerateIconViewsUsingBlock:^(SBIconView *iconView) {
            if (iconView) {
                [iconViews addObject:iconView];
            }
        }];
    }
    if (iconViews.count == 0) {
        Class iconViewClass = NSClassFromString(@"SBIconView");
        for (UIView *subview in listView.subviews) {
            if (iconViewClass && [subview isKindOfClass:iconViewClass]) {
                [iconViews addObject:subview];
            }
        }
    }
    CGFloat screenScale = [UIScreen mainScreen].scale;
    for (SBIconView *iconView in iconViews) {
        if (iconView.isHidden || iconView.alpha < 0.05) {
            continue;
        }
        id icon = nil;
        BOOL isWidget = NO;
        if ([iconView respondsToSelector:@selector(icon)]) {
            icon = [iconView icon];
            if (icon) {
                [seenIcons addObject:icon];
                if (([icon respondsToSelector:@selector(isWidgetIcon)] && [icon isWidgetIcon]) ||
                    ([icon respondsToSelector:@selector(isFolderIcon)] && [icon isFolderIcon])) {
                    isWidget = YES;
                }
            }
        }
        if (!isWidget) {
            BOOL hasCustomImageViewController = [iconView respondsToSelector:@selector(customIconImageViewController)] &&
                                                [iconView customIconImageViewController] != nil;
            CGFloat maxSide = MAX(iconView.bounds.size.width, iconView.bounds.size.height);
            if (hasCustomImageViewController) {
                isWidget = maxSide > 95.0;
            } else {
                isWidget = maxSide > 105.0;
            }
        }
        if (isWidget) {
            UIImage *image = AxsSnapshotView(iconView);
            if (!image || !image.CGImage) {
                continue;
            }
            CGRect frame = [iconView convertRect:iconView.bounds toView:window];
            CALayer *layer = AxsMakeSpriteLayer(frame, noActions, image, kCAGravityResizeAspectFill, screenScale);
            layer.zPosition = -0.08984375;
            AxsDanceWidgetSprite *sprite = [[AxsDanceWidgetSprite alloc] init];
            sprite.layer = layer;
            sprite.homeFrame = frame;
            [widgetSprites addObject:sprite];
            continue;
        }
        UIImage *image = nil;
        if ([iconView respondsToSelector:@selector(iconImageSnapshot)]) {
            image = AxsValidIconImage([iconView iconImageSnapshot]);
        }
        if (!image && icon) {
            SBIconImageInfo info = fallbackInfo;
            if ([iconView respondsToSelector:@selector(iconImageInfo)]) {
                SBIconImageInfo iconInfo = [iconView iconImageInfo];
                if (iconInfo.width > 10.0 && iconInfo.height > 10.0) {
                    info = iconInfo;
                }
            }
            if ([icon respondsToSelector:@selector(iconImageWithInfo:)]) {
                image = AxsValidIconImage([icon iconImageWithInfo:info]);
            }
            if (!image && [icon respondsToSelector:@selector(generateIconImageWithInfo:)]) {
                image = AxsValidIconImage([icon generateIconImageWithInfo:info]);
            }
        }
        if (!image) {
            if ([iconView respondsToSelector:@selector(_iconImageView)]) {
                UIView *iconImageView = [iconView _iconImageView];
                if (iconImageView) {
                    image = AxsValidIconImage(AxsSnapshotView(iconImageView));
                }
            }
            if (!image) {
                image = AxsValidIconImage(AxsSnapshotView(iconView));
            }
        }
        if (!image) {
            continue;
        }
        CGRect rect = iconView.bounds;
        if ([iconView respondsToSelector:@selector(iconImageFrame)]) {
            CGRect iconImageFrame = [iconView iconImageFrame];
            if (iconImageFrame.size.width > 10.0 && iconImageFrame.size.height > 10.0) {
                rect = iconImageFrame;
            }
        }
        CGRect frame = [iconView convertRect:rect toView:window];
        if (frame.size.width < 10.0 || frame.size.height < 10.0) {
            continue;
        }
        [iconSizes addObject:@(frame.size.width)];
        CALayer *layer = AxsMakeSpriteLayer(frame, noActions, image, kCAGravityResizeAspect, screenScale);
        layer.opacity = 1.0;
        AxsDanceDancerSprite *sprite = [[AxsDanceDancerSprite alloc] init];
        sprite.layer = layer;
        sprite.homeCenter = layer.position;
        sprite.isOnHomeScreen = YES;
        [dancerSprites addObject:sprite];
    }
}

- (void)axs_appicondance_startDanceInWindow:(UIWindow *)window {
    id iconManager = nil;
    SBRootFolderView *rootFolderView = nil;
    if (![self axs_appicondance_canStartDanceInWindow:window iconManager:&iconManager rootFolderView:&rootFolderView]) {
        return;
    }
    if (!window) {
        window = rootFolderView.window;
        if (!window) {
            return;
        }
    }
    [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_suspend];
    NSDictionary *noActions = @{@"position": NSNull.null, @"bounds": NSNull.null,
                                @"transform": NSNull.null, @"opacity": NSNull.null,
                                @"contents": NSNull.null, @"hidden": NSNull.null,
                                @"zPosition": NSNull.null};
    CGFloat screenScale = [UIScreen mainScreen].scale;
    SBIconImageInfo fallbackInfo = {60.0, 60.0, screenScale, 13.5};
    id currentRootIconList = nil;
    if ([iconManager respondsToSelector:@selector(currentRootIconList)]) {
        currentRootIconList = [iconManager currentRootIconList];
        if (currentRootIconList && [currentRootIconList respondsToSelector:@selector(iconImageInfoForGridSizeClass:)]) {
            SBIconImageInfo info = [currentRootIconList iconImageInfoForGridSizeClass:0];
            if (info.width > 10.0 && info.height > 10.0) {
                fallbackInfo = info;
            }
        }
    }
    id dockListView = nil;
    if ([iconManager respondsToSelector:@selector(dockListView)]) {
        dockListView = [iconManager dockListView];
    }
    if (!dockListView && [rootFolderView respondsToSelector:@selector(dockListView)]) {
        dockListView = [rootFolderView dockListView];
    }
    NSMutableSet *seenIcons = [NSMutableSet set];
    NSMutableArray *iconSizes = [NSMutableArray array];
    NSMutableArray *dancers = [NSMutableArray array];
    NSMutableArray *widgets = [NSMutableArray array];
    [self axs_appicondance_collectIconViewsFromListView:currentRootIconList
                                               inWindow:window
                                           fallbackInfo:fallbackInfo
                                              seenIcons:seenIcons
                                              iconSizes:iconSizes
                                          dancerSprites:dancers
                                          widgetSprites:widgets
                                              noActions:noActions];
    [self axs_appicondance_collectIconViewsFromListView:dockListView
                                               inWindow:window
                                           fallbackInfo:fallbackInfo
                                              seenIcons:seenIcons
                                              iconSizes:iconSizes
                                          dancerSprites:dancers
                                          widgetSprites:widgets
                                              noActions:noActions];
    CGFloat baseIconSize = fallbackInfo.width > 10.0 ? fallbackInfo.width : 60.0;
    if (iconSizes.count > 0) {
        NSArray *sortedSizes = [iconSizes sortedArrayUsingSelector:@selector(compare:)];
        baseIconSize = [sortedSizes[iconSizes.count / 2] doubleValue];
    }
    self.baseIconSize = baseIconSize;
    CGRect windowBounds = window.bounds;
    UIEdgeInsets safeAreaInsets = window.safeAreaInsets;
    CGFloat stageY = MAX(safeAreaInsets.top, 44.0) + 34.0;
    CGFloat stageHeight = MIN(240.0, windowBounds.size.height - stageY - (MAX(safeAreaInsets.bottom, 24.0) + 32.0));
    CGRect danceStageRect = CGRectMake(14.0, stageY, windowBounds.size.width - 28.0, stageHeight);
    self.danceStageRect = danceStageRect;
    NSMutableArray *extraImages = [NSMutableArray array];
    id rootFolder = nil;
    if ([iconManager respondsToSelector:@selector(rootFolder)]) {
        rootFolder = [iconManager rootFolder];
    }
    if (rootFolder && dancers.count <= 71) {
        NSArray *icons = nil;
        if ([rootFolder respondsToSelector:@selector(leafIcons)]) {
            id leafIcons = [rootFolder leafIcons];
            if ([leafIcons respondsToSelector:@selector(allObjects)]) {
                icons = [leafIcons allObjects];
            }
        }
        if ([icons respondsToSelector:@selector(count)] && icons.count == 0 &&
            [rootFolder respondsToSelector:@selector(allIcons)]) {
            icons = [rootFolder allIcons];
        }
        for (id icon in icons) {
            if (dancers.count + extraImages.count > 71) {
                break;
            }
            if (!icon || [seenIcons containsObject:icon]) {
                continue;
            }
            if (([icon respondsToSelector:@selector(isWidgetIcon)] && [icon isWidgetIcon]) ||
                ([icon respondsToSelector:@selector(isFolderIcon)] && [icon isFolderIcon])) {
                continue;
            }
            UIImage *image = nil;
            if ([icon respondsToSelector:@selector(iconImageWithInfo:)]) {
                image = AxsValidIconImage([icon iconImageWithInfo:fallbackInfo]);
            }
            if (!image && [icon respondsToSelector:@selector(generateIconImageWithInfo:)]) {
                image = AxsValidIconImage([icon generateIconImageWithInfo:fallbackInfo]);
            }
            if (image && image.CGImage) {
                [extraImages addObject:image];
            }
        }
    }
    CGPoint stageCenter = CGPointMake(CGRectGetMidX(danceStageRect), CGRectGetMidY(danceStageRect));
    for (NSUInteger i = 0; i < extraImages.count; i++) {
        if (dancers.count >= 72) {
            break;
        }
        UIImage *image = extraImages[i];
        double radius = (double)(i % 7) * 14.0 + 18.0;
        double angle = (double)i * 2.3999632;
        CGPoint homeCenter = CGPointMake(stageCenter.x + cos(angle) * radius, stageCenter.y + sin(angle) * radius);
        CALayer *layer = [CALayer layer];
        layer.actions = noActions;
        layer.bounds = CGRectMake(0.0, 0.0, baseIconSize, baseIconSize);
        layer.position = homeCenter;
        layer.contents = (__bridge id)image.CGImage;
        layer.contentsGravity = kCAGravityResizeAspect;
        layer.contentsScale = screenScale;
        layer.opacity = 0.0;
        AxsDanceDancerSprite *sprite = [[AxsDanceDancerSprite alloc] init];
        sprite.layer = layer;
        sprite.homeCenter = homeCenter;
        sprite.isOnHomeScreen = NO;
        [dancers addObject:sprite];
    }
    if (dancers.count < 72 && dancers.count > 0) {
        NSUInteger originalCount = dancers.count;
        for (NSUInteger i = 0; dancers.count < 72; i++) {
            AxsDanceDancerSprite *source = dancers[i % originalCount];
            double radius = (double)(i % 6) * 12.0 + 20.0;
            double angle = (double)i * 2.3999632;
            CGPoint homeCenter = CGPointMake(stageCenter.x + cos(angle) * radius, stageCenter.y + sin(angle) * radius);
            CALayer *layer = [CALayer layer];
            layer.actions = noActions;
            layer.bounds = CGRectMake(0.0, 0.0, baseIconSize, baseIconSize);
            layer.position = homeCenter;
            layer.contents = source.layer.contents;
            layer.contentsGravity = kCAGravityResizeAspect;
            layer.contentsScale = screenScale;
            layer.opacity = 0.0;
            AxsDanceDancerSprite *sprite = [[AxsDanceDancerSprite alloc] init];
            sprite.layer = layer;
            sprite.homeCenter = homeCenter;
            sprite.isOnHomeScreen = NO;
            [dancers addObject:sprite];
        }
    }
    if (dancers.count == 0) {
        [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_resumeIfPossible];
        return;
    }
    NSInteger ballIndex = (NSInteger)arc4random_uniform((uint32_t)dancers.count);
    self.ballIndex = ballIndex;
    CALayer *ballLayer = [dancers[ballIndex] layer];
    ballLayer.shadowColor = [UIColor colorWithWhite:1.0 alpha:0.92].CGColor;
    ballLayer.shadowRadius = 10.0;
    ballLayer.shadowOpacity = 0.85f;
    ballLayer.shadowOffset = CGSizeZero;
    AxsDanceStageView *stageView = [[AxsDanceStageView alloc] initWithFrame:window.bounds];
    stageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    stageView.backgroundColor = [UIColor clearColor];
    stageView.userInteractionEnabled = YES;
    UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
    blurView.frame = stageView.bounds;
    blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    blurView.alpha = 0.0;
    [stageView addSubview:blurView];
    CALayer *widgetsLayer = [CALayer layer];
    widgetsLayer.actions = noActions;
    widgetsLayer.frame = stageView.bounds;
    [stageView.layer addSublayer:widgetsLayer];
    CALayer *iconsLayer = [CALayer layer];
    iconsLayer.actions = noActions;
    iconsLayer.frame = stageView.bounds;
    [stageView.layer addSublayer:iconsLayer];
    for (AxsDanceWidgetSprite *sprite in widgets) {
        [widgetsLayer addSublayer:sprite.layer];
    }
    for (AxsDanceDancerSprite *sprite in dancers) {
        [iconsLayer addSublayer:sprite.layer];
    }
    self.hiddenRootFolderView = rootFolderView;
    self.savedRootFolderAlpha = rootFolderView.alpha;
    self.savedRootFolderUserInteraction = rootFolderView.isUserInteractionEnabled;
    [window addSubview:stageView];
    self.stageView = stageView;
    self.blurView = blurView;
    self.widgetsLayer = widgetsLayer;
    self.iconsLayer = iconsLayer;
    self.dancers = dancers;
    self.widgets = widgets;
    rootFolderView.userInteractionEnabled = NO;
    [UIView animateWithDuration:0.2 animations:^{
        rootFolderView.alpha = 0.0;
    }];
    self.state = 1;
    self.phaseTime = 0.0;
    self.danceTime = 0.0;
    self.lastTimestamp = 0.0;
    [self axs_appicondance_startDisplayLink];
}

- (void)axs_appicondance_beginReturnToHome {
    if (self.state == 0 || self.state == 3) {
        return;
    }
    for (AxsDanceDancerSprite *dancer in self.dancers) {
        if (dancer) {
            dancer.returnStartPose = dancer.lastPose;
        }
    }
    self.state = 3;
    self.phaseTime = 0.0;
}

- (void)axs_appicondance_stopImmediately {
    if (self.state == 0 && !self.stageView) {
        return;
    }
    [self.displayLink invalidate];
    self.displayLink = nil;
    if (self.hiddenRootFolderView) {
        self.hiddenRootFolderView.alpha = self.savedRootFolderAlpha > 0.05 ? self.savedRootFolderAlpha : 1.0;
        self.hiddenRootFolderView.userInteractionEnabled = self.savedRootFolderUserInteraction;
        self.hiddenRootFolderView = nil;
    }
    [self.stageView removeFromSuperview];
    self.stageView = nil;
    self.blurView = nil;
    self.widgetsLayer = nil;
    self.iconsLayer = nil;
    [self.dancers removeAllObjects];
    [self.widgets removeAllObjects];
    self.state = 0;
    [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_resumeIfPossible];
}

- (void)axs_appicondance_startDisplayLink {
    [self.displayLink invalidate];
    CADisplayLink *displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(axs_appicondance_onFrame:)];
    displayLink.preferredFrameRateRange = CAFrameRateRangeMake(60.0f, 120.0f, 60.0f);
    [displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    self.displayLink = displayLink;
}

- (void)axs_appicondance_computeFigurePosesAtTime:(NSTimeInterval)time outPoses:(AxsDancePose *)outPoses count:(NSUInteger)count {
    CGRect stageRect = self.danceStageRect;
    AxsMotionSample sample;
    AxsSampleMotionAtTime(time, &sample);
    double figureScale = stageRect.size.height * 0.94 / 1.1884949588775635;
    double halfWidth = stageRect.size.width / 2.0;
    if (figureScale * 0.6215680092573166 > halfWidth) {
        double t = AxsClamp01((halfWidth / figureScale - 0.4782490134239197) / 0.1433189958333969);
        double limitedScale = figureScale * 0.4782490134239197 > halfWidth ? halfWidth / 0.4782490134239197 : figureScale;
        figureScale = MIN(figureScale, limitedScale * 1.35);
        if (t < 1.0) {
            double shift = (t - 1.0) * sample.points[8].x;
            for (NSInteger i = 0; i < 18; i++) {
                sample.points[i].x += shift;
            }
        }
    }
    double centerX = CGRectGetMidX(stageRect);
    double maxY = CGRectGetMaxY(stageRect);
    double minX = CGRectGetMinX(stageRect);
    double maxX = CGRectGetMaxX(stageRect);
    double lean = atan2(sample.points[1].x - sample.points[8].x,
                        MAX(sample.points[1].y - sample.points[8].y, 0.01));
    double baselineY = maxY - 0.03 * stageRect.size.height -
                       MAX(0.0, (0.94 * stageRect.size.height - 1.1884949588775635 * figureScale) / 2.0);
    double weights[6] = {0.5340707511102649, 0.3, 0.4, 0.4, 0.43, 0.43};
    NSInteger segmentCounts[6];
    NSInteger totalCount = 0;
    for (NSInteger i = 0; i < 6; i++) {
        NSInteger segmentCount = lround(weights[i] * (double)(count - 1) / 2.4940707511102653);
        segmentCounts[i] = segmentCount > 1 ? segmentCount + 1 : 1;
        totalCount += segmentCounts[i];
    }
    if (totalCount >= (NSInteger)count) {
        for (NSInteger iteration = 0; iteration < 500; iteration++) {
            NSInteger bestIndex = -1;
            double bestRatio = -1.0;
            for (NSInteger i = 0; i < 6; i++) {
                if (segmentCounts[i] >= 2) {
                    double ratio = (double)segmentCounts[i] / weights[i];
                    if (ratio > bestRatio) {
                        bestRatio = ratio;
                        bestIndex = i;
                    }
                }
            }
            if (bestIndex < 0) {
                break;
            }
            segmentCounts[bestIndex]--;
            totalCount--;
            if (totalCount <= (NSInteger)count) {
                break;
            }
        }
    }
    if (totalCount < (NSInteger)count - 1) {
        for (NSInteger iteration = 0; iteration < 1000 && totalCount < (NSInteger)count - 1; iteration++) {
            NSInteger bestIndex = 0;
            double bestRatio = (double)segmentCounts[0] / weights[0];
            for (NSInteger i = 1; i < 6; i++) {
                double ratio = (double)segmentCounts[i] / weights[i];
                if (ratio < bestRatio) {
                    bestRatio = ratio;
                    bestIndex = i;
                }
            }
            segmentCounts[bestIndex]++;
            totalCount++;
        }
    }
    double denominator = count > 2 ? (double)(count - 1) : 1.0;
    double rawIconScale = figureScale * 2.4940707511102653 / denominator / self.baseIconSize * 1.18 * 1.25;
    double iconScale = rawIconScale < 0.38 ? 0.38 : MIN(rawIconScale, 0.72);
    NSUInteger capacity = MIN(count, (NSUInteger)128);
    if (count == 0) {
        return;
    }
    AxsDancePose *poses = (AxsDancePose *)calloc(capacity, sizeof(AxsDancePose));
    if (!poses) {
        return;
    }
    poses[0].p = CGPointMake(MIN(MAX(centerX + figureScale * sample.points[17].x, minX + 8.0), maxX - 8.0),
                             baselineY - figureScale * sample.points[17].y);
    poses[0].rot = time * 5.0;
    poses[0].scale = MIN(iconScale * 1.75, 1.05);
    poses[0].alpha = sample.ballAlpha;
    poses[0].z = 2000.0;
    __block NSUInteger index = 1;
    CGPoint headCenter = CGPointMake((sample.points[0].x + sample.points[15].x + sample.points[16].x) / 3.0,
                                     (sample.points[0].y + sample.points[15].y + sample.points[16].y) / 3.0);
    for (NSInteger i = 0; i < segmentCounts[0]; i++) {
        if (index >= capacity) {
            break;
        }
        CGPoint point = headCenter;
        if (segmentCounts[0] >= 3) {
            double angle = (double)i * 2.0 * M_PI / (double)segmentCounts[0] + M_PI_2;
            point.x += cos(angle) * 0.085;
            point.y += sin(angle) * 0.085;
        }
        poses[index].p = CGPointMake(MIN(MAX(centerX + figureScale * point.x, minX + 8.0), maxX - 8.0),
                                     baselineY - figureScale * point.y);
        poses[index].rot = lean * 0.6;
        poses[index].scale = iconScale;
        poses[index].alpha = 1.0;
        poses[index].z = 900.0 + (double)i;
        index++;
    }
    void (^addSegment)(double, double, CGPoint *, NSUInteger, NSUInteger) =
        ^(double zBase, double rot, CGPoint *points, NSUInteger pointCount, NSUInteger segmentIconCount) {
        if (segmentIconCount == 0) {
            return;
        }
        for (NSUInteger i = 0; i < segmentIconCount; i++) {
            if (index >= capacity) {
                break;
            }
            CGPoint point;
            if (pointCount == 0) {
                point = CGPointZero;
            } else if (pointCount == 1) {
                point = points[0];
            } else {
                NSUInteger segmentCount = pointCount - 1 > 1 ? pointCount : 1;
                if (segmentCount > 8) {
                    segmentCount = 8;
                }
                double lengths[8];
                double totalLength = 0.0;
                for (NSUInteger segment = 0; segment < segmentCount; segment++) {
                    lengths[segment] = hypot(points[segment + 1].x - points[segment].x,
                                             points[segment + 1].y - points[segment].y);
                    totalLength += lengths[segment];
                }
                double target = MIN(((double)i + 0.5) / (double)segmentIconCount, 1.0) * totalLength;
                point = points[pointCount - 1];
                for (NSUInteger segment = 0; segment < segmentCount; segment++) {
                    if (segment >= pointCount || target <= lengths[segment]) {
                        double fraction = lengths[segment] > 0.001 ? target / lengths[segment] : 0.0;
                        point = CGPointMake(points[segment].x + (points[segment + 1].x - points[segment].x) * fraction,
                                            points[segment].y + (points[segment + 1].y - points[segment].y) * fraction);
                        break;
                    }
                    target -= lengths[segment];
                }
            }
            poses[index].p = CGPointMake(MIN(MAX(centerX + figureScale * point.x, minX + 8.0), maxX - 8.0),
                                         baselineY - figureScale * point.y);
            poses[index].rot = rot;
            poses[index].scale = iconScale;
            poses[index].alpha = 1.0;
            poses[index].z = zBase + (double)i;
            index++;
        }
    };
    CGPoint torsoPoints[2] = {sample.points[1], sample.points[8]};
    CGPoint armPointsA[5] = {sample.points[1], sample.points[2], sample.points[4], sample.points[6], sample.points[1]};
    CGPoint armPointsB[5] = {sample.points[1], sample.points[3], sample.points[5], sample.points[7], sample.points[1]};
    CGPoint legPointsA[4] = {sample.points[9], sample.points[11], sample.points[13], sample.points[1]};
    CGPoint legPointsB[4] = {sample.points[10], sample.points[12], sample.points[14], sample.points[9]};
    addSegment(500.0, lean * 0.6, torsoPoints, 2, (NSUInteger)segmentCounts[1]);
    addSegment(1000.0, 0.0, armPointsA, 4, (NSUInteger)segmentCounts[2]);
    addSegment(1100.0, 0.0, armPointsB, 4, (NSUInteger)segmentCounts[3]);
    addSegment(300.0, 0.0, legPointsA, 3, (NSUInteger)segmentCounts[4]);
    addSegment(200.0, 0.0, legPointsB, 3, (NSUInteger)segmentCounts[5]);
    while (index < capacity) {
        poses[index].p = CGPointMake(MIN(MAX(centerX + figureScale * sample.points[8].x, minX + 8.0), maxX - 8.0),
                                     baselineY - figureScale * sample.points[8].y);
        poses[index].rot = 0.0;
        poses[index].scale = iconScale;
        poses[index].alpha = 1.0;
        poses[index].z = 100.0;
        index++;
    }
    NSInteger ball = self.ballIndex < 0 ? 0 : MIN(self.ballIndex, (NSInteger)capacity - 1);
    for (NSUInteger i = 0; i < capacity; i++) {
        if ((NSInteger)i == ball) {
            outPoses[i] = poses[0];
        } else if ((NSInteger)i < ball) {
            outPoses[i] = poses[i + 1];
        } else {
            outPoses[i] = poses[i];
        }
    }
    free(poses);
}

- (void)axs_appicondance_onFrame:(CADisplayLink *)displayLink {
    if (self.state == 0) {
        [self axs_appicondance_stopImmediately];
        return;
    }
    NSTimeInterval timestamp = displayLink.timestamp;
    NSTimeInterval dt = 1.0 / 60.0;
    if (self.lastTimestamp > 0.0) {
        dt = timestamp - self.lastTimestamp;
    }
    if (!(dt >= 0.0 && dt <= 0.1)) {
        dt = 1.0 / 60.0;
    }
    self.lastTimestamp = timestamp;
    NSUInteger dancerCount = self.dancers.count;
    NSUInteger count = MIN(dancerCount, (NSUInteger)128);
    if (dancerCount == 0) {
        [self axs_appicondance_stopImmediately];
        return;
    }
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    AxsDancePose *poses = (AxsDancePose *)calloc(count, sizeof(AxsDancePose));
    if (!poses) {
        [CATransaction commit];
        return;
    }
    if (self.state == 1) {
        self.phaseTime += dt;
        self.danceTime += 0.35 * dt;
        double progress = self.phaseTime / 0.65;
        double eased = AxsEaseInOutCubic(progress);
        self.blurView.alpha = AxsClamp01(progress * 1.4) * 0.58;
        double widgetProgress = AxsEaseInOutCubic(AxsClamp01(progress * 2.0));
        for (AxsDanceWidgetSprite *widget in self.widgets) {
            widget.layer.opacity = (float)(1.0 - widgetProgress);
            CGFloat scale = 1.0 + -0.14 * widgetProgress;
            widget.layer.affineTransform = CGAffineTransformMakeScale(scale, scale);
        }
        [self axs_appicondance_computeFigurePosesAtTime:self.danceTime outPoses:poses count:count];
        for (NSUInteger i = 0; i < count; i++) {
            AxsDanceDancerSprite *dancer = self.dancers[i];
            AxsDancePose pose = poses[i];
            CGPoint homeCenter = dancer.homeCenter;
            double startScale = dancer.isOnHomeScreen ? 1.0 : 0.35;
            double startAlpha = dancer.isOnHomeScreen ? 1.0 : 0.0;
            AxsDancePose currentPose;
            currentPose.p = CGPointMake(homeCenter.x + eased * (pose.p.x - homeCenter.x),
                                        homeCenter.y + eased * (pose.p.y - homeCenter.y));
            currentPose.rot = eased * pose.rot;
            currentPose.scale = startScale + eased * (pose.scale - startScale);
            currentPose.alpha = startAlpha + eased * (pose.alpha - startAlpha);
            currentPose.z = pose.z;
            dancer.layer.position = currentPose.p;
            dancer.layer.affineTransform = CGAffineTransformScale(CGAffineTransformMakeRotation(currentPose.rot),
                                                                  currentPose.scale, currentPose.scale);
            dancer.layer.opacity = (float)currentPose.alpha;
            dancer.layer.zPosition = currentPose.z;
            dancer.lastPose = currentPose;
        }
        if (progress >= 1.0) {
            self.state = 2;
            self.phaseTime = 0.0;
        }
    } else if (self.state == 2) {
        self.danceTime += dt;
        [self axs_appicondance_computeFigurePosesAtTime:self.danceTime outPoses:poses count:count];
        for (NSUInteger i = 0; i < count; i++) {
            AxsDanceDancerSprite *dancer = self.dancers[i];
            AxsDancePose pose = poses[i];
            dancer.layer.position = pose.p;
            dancer.layer.affineTransform = CGAffineTransformScale(CGAffineTransformMakeRotation(pose.rot),
                                                                  pose.scale, pose.scale);
            dancer.layer.opacity = (float)pose.alpha;
            dancer.layer.zPosition = pose.z;
            dancer.lastPose = pose;
        }
    } else if (self.state == 3) {
        self.phaseTime += dt;
        double progress = self.phaseTime / 0.55;
        double eased = AxsEaseInOutCubic(progress);
        self.blurView.alpha = 0.58 - 0.58 * eased;
        double widgetProgress = AxsEaseInOutCubic(AxsClamp01((progress - 0.3) / 0.7));
        for (AxsDanceWidgetSprite *widget in self.widgets) {
            widget.layer.opacity = (float)widgetProgress;
            CGFloat scale = 0.86 + 0.14 * widgetProgress;
            widget.layer.affineTransform = CGAffineTransformMakeScale(scale, scale);
        }
        for (NSUInteger i = 0; i < count; i++) {
            AxsDanceDancerSprite *dancer = self.dancers[i];
            AxsDancePose startPose = dancer.returnStartPose;
            CGPoint homeCenter = dancer.homeCenter;
            double rot = fmod(startPose.rot, 2.0 * M_PI);
            if (rot > M_PI) {
                rot -= 2.0 * M_PI;
            }
            if (rot < -M_PI) {
                rot += 2.0 * M_PI;
            }
            double endScale = dancer.isOnHomeScreen ? 1.0 : 0.3;
            double endAlpha = dancer.isOnHomeScreen ? 1.0 : 0.0;
            AxsDancePose currentPose;
            currentPose.p = CGPointMake(startPose.p.x + eased * (homeCenter.x - startPose.p.x),
                                        startPose.p.y + eased * (homeCenter.y - startPose.p.y));
            currentPose.rot = (1.0 - eased) * rot;
            currentPose.scale = startPose.scale + eased * (endScale - startPose.scale);
            currentPose.alpha = startPose.alpha + eased * (endAlpha - startPose.alpha);
            currentPose.z = startPose.z;
            dancer.layer.position = currentPose.p;
            dancer.layer.affineTransform = CGAffineTransformScale(CGAffineTransformMakeRotation(currentPose.rot),
                                                                  currentPose.scale, currentPose.scale);
            dancer.layer.opacity = (float)currentPose.alpha;
            dancer.lastPose = currentPose;
        }
        free(poses);
        [CATransaction commit];
        if (progress >= 1.0) {
            [self axs_appicondance_stopImmediately];
        }
        return;
    }
    free(poses);
    [CATransaction commit];
}

@end
