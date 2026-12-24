#import "AxsMerryChristmasScene.h"
#import "AxsMerryChristmasClock.h"
#import "AxsMerryChristmasDecor.h"
#import "AxsMerryChristmasDesktop.h"
#import "AxsMerryChristmasMenu.h"
#import "AxsMerryChristmasStage.h"
#import <notify.h>
#import <objc/runtime.h>

@interface AxsAppiconDanceQueue : NSObject
+ (instancetype)axs_appicondance_shared;
- (void)axs_appicondance_suspend;
- (void)axs_appicondance_resumeIfPossible;
@end

static const char AxsMerryChristmasGestureKey;
static const char AxsMerryChristmasWindowKey;

@implementation AxsMerryChristmasScene {
    __weak UIView *_host;
    AxsMerryChristmasDesktop *_desktop;
    AxsMerryChristmasDecor *_decor;
    AxsMerryChristmasMenu *_menu;
    UIView *_dim;
    UIView *_stage;
    NSArray<CALayer *> *_icons;
    NSArray<CALayer *> *_lights;
    NSMutableArray<NSNumber *> *_values;
    CADisplayLink *_link;
    double _lastTick;
    double _time;
    double _exitStart;
    double _angle;
    AxsMerryChristmasTree _tree;
    CGSize _size;
    int _lockToken;
    int _prefsToken;
    BOOL _finished;
    BOOL _stopping;
}

+ (void)axs_merrychristmas_installOnView:(UIView *)view {
    if (!view || objc_getAssociatedObject(view, &AxsMerryChristmasGestureKey)) {
        return;
    }
    UILongPressGestureRecognizer *gesture = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(axs_merrychristmas_begin:)];
    gesture.numberOfTouchesRequired = 2;
    gesture.minimumPressDuration = 0.5;
    gesture.cancelsTouchesInView = NO;
    [view addGestureRecognizer:gesture];
    objc_setAssociatedObject(view, &AxsMerryChristmasGestureKey, gesture, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

+ (void)axs_merrychristmas_removeFromView:(UIView *)view {
    if (!view) {
        return;
    }
    UIGestureRecognizer *gesture = objc_getAssociatedObject(view, &AxsMerryChristmasGestureKey);
    if (gesture) {
        [view removeGestureRecognizer:gesture];
        objc_setAssociatedObject(view, &AxsMerryChristmasGestureKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    UIWindow *window = objc_getAssociatedObject(view, &AxsMerryChristmasWindowKey);
    UIView *scene = window.rootViewController.viewIfLoaded;
    if ([scene isKindOfClass:self]) {
        [(AxsMerryChristmasScene *)scene axs_merrychristmas_end];
    }
}

+ (void)axs_merrychristmas_begin:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan || !AxsMerryChristmasEnabled()) {
        return;
    }
    UIView *host = gesture.view;
    if (!host.window.windowScene || objc_getAssociatedObject(host, &AxsMerryChristmasWindowKey)) {
        return;
    }
    for (NSUInteger i = 0; i < gesture.numberOfTouches; i++) {
        CGPoint point = [gesture locationOfTouch:i inView:host];
        for (UIView *view = [host hitTest:point withEvent:nil];
             view && view != host; view = view.superview) {
            NSString *name = NSStringFromClass([view class]);
            if ([name containsString:@"IconView"] || [name containsString:@"Widget"] ||
                [name containsString:@"Dock"]) {
                return;
            }
        }
    }
    [self axs_merrychristmas_startOn:host];
}

+ (void)axs_merrychristmas_startOn:(UIView *)host {
    UIWindow *window = host.window;
    if (!window || !window.windowScene) {
        return;
    }
    [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_suspend];
    AxsMerryChristmasDesktop *desktop = [[AxsMerryChristmasDesktop alloc] initWithHost:host];
    if (!desktop.axs_merrychristmas_items.count) {
        [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_resumeIfPossible];
        return;
    }
    UIWindow *overlay = [[UIWindow alloc] initWithWindowScene:window.windowScene];
    overlay.frame = window.frame;
    overlay.backgroundColor = [UIColor clearColor];
    overlay.opaque = NO;
    overlay.windowLevel = window.windowLevel + 5.0;
    AxsMerryChristmasScene *scene = [[self alloc] initWithFrame:window.bounds];
    scene->_host = host;
    scene->_desktop = desktop;
    [scene axs_merrychristmas_prepare];
    AxsMerryChristmasStage *stage = [AxsMerryChristmasStage new];
    stage.view = scene;
    overlay.rootViewController = stage;
    objc_setAssociatedObject(host, &AxsMerryChristmasWindowKey, overlay, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    overlay.hidden = NO;
    [desktop axs_merrychristmas_hide];
}

- (void)axs_merrychristmas_prepare {
    self.backgroundColor = [UIColor clearColor];
    self.opaque = NO;
    NSDictionary *preferences = AxsMerryChristmasPreferences();
    _values = [AxsMerryChristmasDefaults() mutableCopy];
    NSArray<NSString *> *keys = AxsMerryChristmasKeys();
    for (NSUInteger i = 0; i < keys.count; i++) {
        id value = preferences[keys[i]];
        NSInteger maximum = i == 0 ? 3 : (i < 3 ? 2 : 1);
        if ([value isKindOfClass:[NSNumber class]] &&
            [value integerValue] >= 0 && [value integerValue] <= maximum) {
            _values[i] = value;
        }
    }

    _dim = [[UIView alloc] initWithFrame:self.bounds];
    _dim.userInteractionEnabled = NO;
    _dim.backgroundColor = [UIColor blackColor];
    _dim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:_dim];
    _stage = [[UIView alloc] initWithFrame:self.bounds];
    _stage.userInteractionEnabled = NO;
    _stage.autoresizingMask = _dim.autoresizingMask;
    [self addSubview:_stage];
    _decor = [[AxsMerryChristmasDecor alloc] initWithFrame:self.bounds];
    _decor.autoresizingMask = _dim.autoresizingMask;
    [_stage addSubview:_decor];

    [self axs_merrychristmas_refreshLayers];
    [self axs_merrychristmas_layout];
    [self axs_merrychristmas_render];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
        initWithTarget:self action:@selector(axs_merrychristmas_stop)];
    UILongPressGestureRecognizer *press = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(axs_merrychristmas_menu:)];
    press.minimumPressDuration = 0.55;
    press.delegate = self;
    tap.delegate = self;
    [tap requireGestureRecognizerToFail:press];
    [self addGestureRecognizer:tap];
    [self addGestureRecognizer:press];

    _lockToken = -1;
    _prefsToken = -1;
    __weak typeof(self) weakSelf = self;
    notify_register_dispatch("com.apple.springboard.lockcomplete", &_lockToken,
                             dispatch_get_main_queue(), ^(int token) {
        [weakSelf axs_merrychristmas_end];
    });
    notify_register_dispatch("com.axs.appicondance.preferences-changed", &_prefsToken,
                             dispatch_get_main_queue(), ^(int token) {
        if (!AxsMerryChristmasEnabled()) {
            [weakSelf axs_merrychristmas_end];
        }
    });
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(axs_merrychristmas_windowHidden:)
                                                 name:UIWindowDidBecomeHiddenNotification
                                               object:_host.window];

    AxsMerryChristmasClock *clock = [AxsMerryChristmasClock new];
    clock.axs_merrychristmas_scene = self;
    _link = [CADisplayLink displayLinkWithTarget:clock selector:@selector(axs_merrychristmas_tick:)];
    _link.preferredFramesPerSecond = [NSProcessInfo processInfo].lowPowerModeEnabled ? 30 : 60;
    [_link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)axs_merrychristmas_refreshLayers {
    static const NSUInteger iconCounts[] = {40, 60, 80, 110};
    static const NSUInteger lightCounts[] = {50, 90, 140};
    NSUInteger iconCount = MIN(_desktop.axs_merrychristmas_items.count,
                               iconCounts[[_values[0] integerValue]]);
    NSUInteger lightCount = lightCounts[[_values[2] integerValue]];
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    if (_icons.count != iconCount) {
        for (CALayer *layer in _icons) {
            [layer removeFromSuperlayer];
        }
        NSMutableArray *icons = [NSMutableArray array];
        for (NSUInteger i = 0; i < iconCount; i++) {
            CALayer *layer = [CALayer layer];
            layer.contents = (id)_desktop.axs_merrychristmas_items[i].axs_merrychristmas_image.CGImage;
            layer.contentsGravity = kCAGravityResizeAspect;
            layer.allowsEdgeAntialiasing = YES;
            layer.cornerCurve = kCACornerCurveContinuous;
            layer.masksToBounds = YES;
            [_stage.layer addSublayer:layer];
            [icons addObject:layer];
        }
        _icons = icons;
    }
    if (_lights.count != lightCount) {
        for (CALayer *layer in _lights) {
            [layer removeFromSuperlayer];
        }
        NSMutableArray *glows = [NSMutableArray array];
        for (NSUInteger i = 0; i < 6; i++) {
            [glows addObject:[AxsMerryChristmasDecor axs_merrychristmas_glow:
                              [AxsMerryChristmasDecor axs_merrychristmas_color:i]]];
        }
        NSMutableArray *lights = [NSMutableArray array];
        for (NSUInteger i = 0; i < MAX(lightCount, 1); i++) {
            CALayer *layer = [CALayer layer];
            layer.contents = (id)[glows[i % 6] CGImage];
            layer.bounds = CGRectMake(0.0, 0.0, 17.0, 17.0);
            [_stage.layer addSublayer:layer];
            [lights addObject:layer];
        }
        _lights = lights;
    }
    [CATransaction commit];
    [_menu axs_merrychristmas_status:iconCount lights:lightCount];
}

- (void)axs_merrychristmas_sizeIcons {
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    for (CALayer *layer in _icons) {
        layer.bounds = CGRectMake(0.0, 0.0, _tree.side, _tree.side);
        layer.cornerRadius = _tree.side * 0.225;
    }
    [CATransaction commit];
}

- (void)axs_merrychristmas_layout {
    _size = self.bounds.size;
    UIEdgeInsets safe = _host.window.safeAreaInsets;
    double top = fmin(safe.top, _size.height * 0.055);
    double side = fmax(_desktop.axs_merrychristmas_side, 40.0);
    side = fmin(side, fmin(_size.height * 0.095, _size.width * 0.21));
    top = fmax(top + 1.7 * side, _size.height * 0.165);
    double base = fmin(_size.height - safe.bottom - 8.0 - 1.75 * side, _size.height * 0.745);
    if (base - top < _size.height * 0.36) {
        top = _size.height * 0.19;
        base = _size.height * 0.74;
    }
    double radius = fmin(_size.width * 0.4, (base - top) * 0.46);
    _tree = (AxsMerryChristmasTree){_size.width * 0.5, top, base, radius, side};
    [self axs_merrychristmas_sizeIcons];
    _decor.frame = self.bounds;
    [_decor axs_merrychristmas_build:_tree];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (_decor && !CGSizeEqualToSize(_size, self.bounds.size)) {
        [self axs_merrychristmas_layout];
    }
}

- (void)axs_merrychristmas_render {
    double exitElapsed = _stopping ? _time - _exitStart : 0.0;
    double remain = 1.0 - AxsMerryChristmasSmooth(exitElapsed / 0.55);
    double dim = [_values[5] boolValue]
        ? remain * AxsMerryChristmasSmooth(_time / 0.45) * 0.38 : 0.0;
    _dim.alpha = dim;
    _decor.alpha = remain * AxsMerryChristmasSmooth((_time - 0.8) / 0.7);

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    [_decor axs_merrychristmas_update:_time angle:_angle
                                 snow:[_values[3] boolValue]
                            fireworks:[_values[4] boolValue]];

    NSUInteger count = _icons.count;
    uint64_t seedA = 0x3b69f3fbca42480fULL;
    uint64_t seedB = 0x3e08d64756aeb12bULL;
    for (NSUInteger i = 0; i < count; i++) {
        double phase = _angle + 2.399963229728653 * i;
        double sine = sin(phase), cosine = cos(phase);
        double depth = (cosine + 1.0) * 0.5;
        double bob = sin(i * 0.7 + 1.3 * _time);
        double height = sqrt((i + 0.6) / (double)count);
        double reach = (0.05 + 0.95 * height) * _tree.radius;
        double x = _tree.cx + reach * sine;
        double y = _tree.top + height * (_tree.base - _tree.top) +
                   reach * cosine * 0.2 - 1.5 * bob;
        double scale = (0.4 + 0.16 * height) * (0.64 + 0.36 * depth);
        double opacity = 0.24 + 0.76 * pow(depth, 1.4);
        double enter = AxsMerryChristmasSmooth((_time - 0.56 * i / (double)count) / 1.1);
        if (_stopping) {
            double leave = AxsMerryChristmasSmooth(
                (exitElapsed - 0.16 * (1.0 - (double)i / (double)count)) / 0.68);
            enter *= 1.0 - leave;
        }
        double rotation = 0.0;
        if (enter < 1.0) {
            CGRect origin = _desktop.axs_merrychristmas_items[i].axs_merrychristmas_origin;
            double fromX, fromY, fromScale, fromOpacity;
            if (!CGRectIsEmpty(origin)) {
                fromX = CGRectGetMidX(origin);
                fromY = CGRectGetMidY(origin);
                fromScale = origin.size.height / _tree.side;
                fromOpacity = 1.0;
            } else {
                fromX = _tree.cx + (AxsMerryChristmasUnit(AxsMerryChristmasHash(seedB)) - 0.5) *
                        _tree.radius * 0.6;
                fromY = (_tree.top + _tree.base) * 0.5 -
                        0.5 * (_tree.base - _tree.top) *
                        (AxsMerryChristmasUnit(AxsMerryChristmasHash(seedA)) - 0.5);
                fromScale = 0.2;
                fromOpacity = 0.0;
            }
            double arc = sin(enter * M_PI);
            double dx = x - fromX, dy = y - fromY;
            x = fromX + enter * dx + arc * dy * 0.35;
            y = fromY + enter * dy - arc * dx * 0.35;
            scale = (1.0 - 0.2 * arc) * (fromScale + enter * (scale - fromScale));
            opacity = fromOpacity + enter * (opacity - fromOpacity);
            rotation = arc * -0.6;
        }
        CALayer *layer = _icons[i];
        layer.position = CGPointMake(x, y);
        layer.zPosition = 1000.0 + 500.0 * cosine + 0.001 * i;
        layer.opacity = (float)opacity;
        layer.affineTransform = CGAffineTransformRotate(CGAffineTransformMakeScale(scale, scale), rotation);
        seedA += 0x9e3779b97f4a7c15ULL;
        seedB += 0x9e3779b97f4a7c15ULL;
    }

    for (NSUInteger i = 0; i < _lights.count; i++) {
        uint64_t base = (uint64_t)i * 0x9e3779b97f4a7c15ULL;
        double height = 0.04 + 0.96 * sqrt(AxsMerryChristmasUnit(
            AxsMerryChristmasHash(base + 0x7dd42e0c664ea1fdULL)));
        double turn = AxsMerryChristmasUnit(AxsMerryChristmasHash(base + 0xfc84bce6a0186d6fULL));
        double phase = _angle + 2.0 * M_PI * turn;
        double sine = sin(phase), cosine = cos(phase);
        double depth = (cosine + 1.0) * 0.5;
        double reach = (0.82 + 0.28 * AxsMerryChristmasUnit(
            AxsMerryChristmasHash(base + 0xf9e5da9b13ac0453ULL))) *
            (0.05 + 0.95 * height) * _tree.radius;
        double twinkle = fmax(sin(2.0 * M_PI * AxsMerryChristmasUnit(
            AxsMerryChristmasHash(base + 0x30ee6acd9890a39fULL)) +
            _time * (2.2 + 3.2 * AxsMerryChristmasUnit(
                AxsMerryChristmasHash(base + 0x38cb11b03dd5def3ULL)))), 0.0);
        double enter = AxsMerryChristmasSmooth(
            (_time - 0.7 * ((double)i * 0.4 / (double)_lights.count + 0.6)) / 1.1);
        CALayer *layer = _lights[i];
        layer.position = CGPointMake(_tree.cx + reach * sine,
                                     _tree.top + height * (_tree.base - _tree.top) +
                                     reach * cosine * 0.2);
        layer.zPosition = 1000.5 + 500.0 * cosine;
        layer.opacity = (float)((0.45 + 0.55 * twinkle) * (0.18 + 0.82 * depth) * remain * enter);
        double scale = 0.35 * depth + 0.75;
        layer.affineTransform = CGAffineTransformMakeScale(scale, scale);
    }
    [CATransaction commit];
}

- (void)axs_merrychristmas_tick:(CADisplayLink *)link {
    UIWindow *hostWindow = _host.window;
    if (!hostWindow || hostWindow.hidden || !self.window) {
        [self axs_merrychristmas_end];
        return;
    }
    double delta = _lastTick == 0.0 ? 0.0 : fmin(link.timestamp - _lastTick, 0.1);
    _lastTick = link.timestamp;
    _time += delta;
    static const double periods[] = {34.0, 22.0, 13.0};
    _angle += 2.0 * M_PI * delta / periods[[_values[1] integerValue]];
    if (_stopping && _time - _exitStart >= 0.84) {
        [self axs_merrychristmas_end];
        return;
    }
    [self axs_merrychristmas_render];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
     shouldReceiveTouch:(UITouch *)touch {
    return _menu == nil && !_stopping;
}

- (void)axs_merrychristmas_menu:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan || _menu || _stopping) {
        return;
    }
    _menu = [[AxsMerryChristmasMenu alloc] initWithFrame:self.bounds
                                                 options:_values
                                                   count:_icons.count];
    __weak typeof(self) weakSelf = self;
    _menu.axs_merrychristmas_change = ^(NSUInteger index, NSInteger value) {
        AxsMerryChristmasScene *scene = weakSelf;
        if (!scene) {
            return;
        }
        scene->_values[index] = @(value);
        [scene axs_merrychristmas_refreshLayers];
        [scene axs_merrychristmas_sizeIcons];
        [scene axs_merrychristmas_render];
    };
    _menu.axs_merrychristmas_close = ^(BOOL stop) {
        AxsMerryChristmasScene *scene = weakSelf;
        if (!scene) {
            return;
        }
        scene->_menu = nil;
        if (stop) {
            [scene axs_merrychristmas_stop];
        }
    };
    [self addSubview:_menu];
    [_menu axs_merrychristmas_present];
}

- (void)axs_merrychristmas_stop {
    if (!_stopping && !_menu) {
        _stopping = YES;
        _exitStart = _time;
    }
}

- (void)axs_merrychristmas_windowHidden:(NSNotification *)notification {
    [self axs_merrychristmas_end];
}

- (void)axs_merrychristmas_end {
    if (_finished) {
        return;
    }
    _finished = YES;
    [_link invalidate];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    if (_lockToken != -1) {
        notify_cancel(_lockToken);
        _lockToken = -1;
    }
    if (_prefsToken != -1) {
        notify_cancel(_prefsToken);
        _prefsToken = -1;
    }
    [_desktop axs_merrychristmas_restore];
    [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_resumeIfPossible];
    UIWindow *overlay = objc_getAssociatedObject(_host, &AxsMerryChristmasWindowKey);
    if (overlay && overlay.rootViewController.viewIfLoaded == self) {
        overlay.hidden = YES;
        overlay.rootViewController = nil;
        objc_setAssociatedObject(_host, &AxsMerryChristmasWindowKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

- (void)dealloc {
    [_link invalidate];
    if (_lockToken != -1) {
        notify_cancel(_lockToken);
    }
    if (_prefsToken != -1) {
        notify_cancel(_prefsToken);
    }
    [_desktop axs_merrychristmas_restore];
}

@end
