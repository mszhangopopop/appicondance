#import "AxsMerryChristmasDecor.h"

static CALayer *AxsMerryChristmasLayer(CGPoint center, CGFloat side, CALayer *parent, UIImage *image) {
    CALayer *layer = [CALayer layer];
    layer.contents = (id)image.CGImage;
    layer.bounds = CGRectMake(0.0, 0.0, side, side);
    layer.position = center;
    [parent addSublayer:layer];
    return layer;
}

static void AxsMerryChristmasPulse(CALayer *layer, NSString *keyPath, double from, double to, double duration) {
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:keyPath];
    animation.fromValue = @(from);
    animation.toValue = @(to);
    animation.duration = duration;
    animation.autoreverses = YES;
    animation.repeatCount = HUGE_VALF;
    animation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [layer addAnimation:animation forKey:keyPath];
}

@implementation AxsMerryChristmasDecor {
    AxsMerryChristmasTree _tree;
    CAEmitterLayer *_snow;
    CALayer *_bursts;
    NSArray<CALayer *> *_orbits;
    double _nextBurst;
}

+ (UIColor *)axs_merrychristmas_color:(NSUInteger)index {
    static const uint32_t colors[] = {0xff394a, 0x33ef7a, 0x4994ff, 0xffcb38, 0xff65b8, 0x5deaff};
    uint32_t value = colors[index % 6];
    return [UIColor colorWithRed:(value >> 16) / 255.0
                           green:((value >> 8) & 0xff) / 255.0
                            blue:(value & 0xff) / 255.0
                           alpha:1.0];
}

+ (UIImage *)axs_merrychristmas_glow:(UIColor *)color {
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(24.0, 24.0)];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        CGFloat red = 1.0, green = 1.0, blue = 1.0;
        [color getRed:&red green:&green blue:&blue alpha:NULL];
        CGFloat components[] = {
            1.0, 1.0, 1.0, 1.0,
            red, green, blue, 1.0,
            red, green, blue, 0.22,
            red, green, blue, 0.1,
            red, green, blue, 0.0,
        };
        CGFloat locations[] = {0.0, 0.13, 0.29, 0.59, 1.0};
        CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
        CGGradientRef gradient = CGGradientCreateWithColorComponents(space, components, locations, 5);
        CGContextDrawRadialGradient(context.CGContext, gradient,
                                    CGPointMake(12.0, 12.0), 0.0,
                                    CGPointMake(12.0, 12.0), 12.0, 0);
        CGGradientRelease(gradient);
        CGColorSpaceRelease(space);
    }];
}

- (void)axs_merrychristmas_star {
    CGPoint center = CGPointMake(_tree.cx, _tree.top - 0.62 * _tree.side);
    UIImage *glow = [[self class] axs_merrychristmas_glow:[UIColor colorWithRed:1.0 green:0.71 blue:0.18 alpha:1.0]];
    CALayer *halo = AxsMerryChristmasLayer(center, _tree.side * 2.6, self.layer, glow);
    AxsMerryChristmasPulse(halo, @"opacity", 0.65, 1.0, 1.1);

    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(200.0, 200.0)];
    UIImage *rays = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        CGContextRef ctx = context.CGContext;
        CGContextTranslateCTM(ctx, 100.0, 100.0);
        for (NSUInteger i = 0; i < 14; i++) {
            BOOL odd = i & 1;
            CGContextSetRGBFillColor(ctx, 1.0, 0.82, 0.36, odd ? 0.95 : 0.6);
            CGFloat length = odd ? 53.0 : 90.0;
            CGFloat half = odd ? 0.5 : 1.15;
            CGContextMoveToPoint(ctx, 9.0, -0.65);
            CGContextAddLineToPoint(ctx, length, -half);
            CGContextAddLineToPoint(ctx, length, half);
            CGContextAddLineToPoint(ctx, 9.0, 0.65);
            CGContextFillPath(ctx);
            CGContextRotateCTM(ctx, 0.4487989505128276);
        }
    }];
    CALayer *rayLayer = AxsMerryChristmasLayer(center, _tree.side * 2.4, self.layer, rays);
    CABasicAnimation *spin = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    spin.fromValue = @0;
    spin.toValue = @(2.0 * M_PI);
    spin.duration = 40.0;
    spin.repeatCount = HUGE_VALF;
    [rayLayer addAnimation:spin forKey:@"spin"];
    AxsMerryChristmasPulse(rayLayer, @"opacity", 0.48, 1.0, 1.1);

    UIImage *star = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        CGContextRef ctx = context.CGContext;
        UIColor *shadow = [UIColor colorWithRed:1.0 green:0.76 blue:0.21 alpha:1.0];
        CGContextSetShadowWithColor(ctx, CGSizeZero, 21.0, shadow.CGColor);
        CGFloat radii[] = {58.0, 47.0, 29.0};
        for (NSUInteger layer = 0; layer < 3; layer++) {
            for (NSUInteger i = 0; i < 10; i++) {
                double angle = (double)i * M_PI / 5.0 - M_PI_2;
                CGFloat radius = radii[layer] * ((i & 1) ? 0.46 : 1.0);
                CGPoint point = CGPointMake(100.0 + cos(angle) * radius, 100.0 + sin(angle) * radius);
                if (i == 0) {
                    CGContextMoveToPoint(ctx, point.x, point.y);
                } else {
                    CGContextAddLineToPoint(ctx, point.x, point.y);
                }
            }
            if (layer == 0) {
                CGContextSetRGBFillColor(ctx, 1.0, 0.83, 0.41, 1.0);
            } else if (layer == 1) {
                CGContextSetRGBFillColor(ctx, 1.0, 1.0, 0.74, 1.0);
            } else {
                CGContextSetRGBFillColor(ctx, 1.0, 1.0, 1.0, 1.0);
            }
            CGContextFillPath(ctx);
        }
    }];
    CALayer *starLayer = AxsMerryChristmasLayer(center, _tree.side * 1.05, self.layer, star);
    AxsMerryChristmasPulse(starLayer, @"transform.scale", 0.9, 1.06, 1.3);
}

- (void)axs_merrychristmas_sparkle:(CGRect)rect rate:(double)rate life:(double)life drift:(double)drift image:(UIImage *)image {
    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.frame = self.bounds;
    emitter.emitterShape = kCAEmitterLayerRectangle;
    emitter.emitterMode = kCAEmitterLayerVolume;
    emitter.emitterPosition = CGPointMake(CGRectGetMidX(rect), CGRectGetMidY(rect));
    emitter.emitterSize = rect.size;

    NSMutableArray *cells = [NSMutableArray array];
    for (NSUInteger i = 0; i < 2; i++) {
        BOOL first = i == 0;
        CAEmitterCell *cell = [CAEmitterCell emitterCell];
        cell.contents = (id)image.CGImage;
        cell.contentsScale = image.scale;
        cell.color = [UIColor colorWithRed:0.92 green:0.97 blue:1.0 alpha:1.0].CGColor;
        cell.birthRate = (float)(rate * (first ? 1.0 : 0.22));
        cell.lifetime = (float)(life * (first ? 1.0 : 1.2));
        cell.lifetimeRange = (float)(life * 0.5);
        cell.scale = first ? 0.23 : 0.48;
        cell.scaleRange = first ? 0.14 : 0.21;
        cell.velocity = drift;
        cell.velocityRange = drift;
        cell.alphaRange = 0.4f;
        cell.alphaSpeed = (float)(-0.6 / life);
        cell.emissionRange = 2.0 * M_PI;
        [cells addObject:cell];
    }
    emitter.emitterCells = cells;
    emitter.beginTime = [self.layer convertTime:CACurrentMediaTime() fromLayer:nil] - life;
    [self.layer addSublayer:emitter];
}

- (void)axs_merrychristmas_build:(AxsMerryChristmasTree)tree {
    _tree = tree;
    self.userInteractionEnabled = NO;
    for (CALayer *layer in [self.layer.sublayers copy]) {
        [layer removeFromSuperlayer];
    }

    UIImage *glow = [[self class] axs_merrychristmas_glow:[UIColor whiteColor]];
    double start = tree.top - 0.35 * tree.side;
    double step = (tree.base - start) / 14.0;
    double height = step * 1.6;
    for (NSUInteger i = 0; i < 14; i++) {
        uint64_t seed = i * 0x9e3779b97f4a7c15ULL + 0x3b69f3fbca42480fULL;
        double random = AxsMerryChristmasUnit(AxsMerryChristmasHash(seed));
        double reach = (0.9 + 0.2 * random) * (0.05 + 0.95 * ((double)i + 0.5) / 14.0) * tree.radius;
        double y = start + step * ((double)i - 0.3);
        double inner = fmax(reach * 0.8, tree.side * 0.25);
        CGRect innerRect = CGRectMake(tree.cx - inner, y, inner * 2.0, height);
        [self axs_merrychristmas_sparkle:innerRect
                                    rate:pow(height * inner * 2.0, 0.85) / 75.0
                                    life:1.5
                                   drift:6.0
                                   image:glow];
        double outer = tree.side * 0.2 + 1.22 * reach;
        CGRect outerRect = CGRectMake(tree.cx - outer, y, outer * 2.0, height);
        [self axs_merrychristmas_sparkle:outerRect
                                    rate:pow(height * outer * 2.0, 0.85) / 230.0
                                    life:1.8
                                   drift:10.0
                                   image:glow];
    }

    double trunkWidth = tree.side * 0.95;
    double trunkTop = tree.base - 0.15 * tree.side;
    double trunkHeight = tree.side * 1.9;
    double trunkArea = trunkWidth * trunkHeight;
    double bandHeight = trunkHeight * 0.55;
    [self axs_merrychristmas_sparkle:CGRectMake(tree.cx - trunkWidth * 0.5, trunkTop, trunkWidth, bandHeight)
                                rate:trunkArea / 45.0 life:1.8 drift:5.0 image:glow];
    [self axs_merrychristmas_sparkle:CGRectMake(tree.cx - 0.38 * trunkWidth, trunkTop + 0.45 * trunkHeight,
                                                trunkWidth * 0.76, bandHeight)
                                rate:trunkArea / 70.0 life:1.8 drift:4.0 image:glow];
    [self axs_merrychristmas_sparkle:CGRectMake(tree.cx - 0.8 * trunkWidth, trunkTop + 0.96 * trunkHeight,
                                                trunkWidth * 1.6, tree.side * 0.11)
                                rate:trunkArea / 300.0 life:1.5 drift:5.0 image:glow];

    NSMutableArray *orbits = [NSMutableArray array];
    uint64_t seed = 0xaa613510b9819cd9ULL;
    for (NSUInteger i = 0; i < 292; i++) {
        double side = (0.07 + 0.12 * AxsMerryChristmasUnit(AxsMerryChristmasHash(seed))) * tree.side;
        [orbits addObject:AxsMerryChristmasLayer(CGPointZero, side, self.layer, glow)];
        seed += 0x9e3779b97f4a7c15ULL;
    }
    _orbits = orbits;

    [self axs_merrychristmas_star];

    _bursts = [CALayer layer];
    _bursts.frame = self.bounds;
    [self.layer addSublayer:_bursts];
    _nextBurst = 3.4;

    _snow = [CAEmitterLayer layer];
    _snow.frame = self.bounds;
    _snow.emitterShape = kCAEmitterLayerRectangle;
    _snow.emitterMode = kCAEmitterLayerSurface;
    _snow.emitterSize = self.bounds.size;
    _snow.emitterPosition = CGPointMake(tree.cx, self.bounds.size.height * 0.5);
    CAEmitterCell *flake = [CAEmitterCell emitterCell];
    flake.contents = (id)glow.CGImage;
    flake.contentsScale = glow.scale;
    flake.birthRate = 9.0f;
    flake.lifetime = 10.0f;
    flake.lifetimeRange = 3.0f;
    flake.velocity = 22.0;
    flake.velocityRange = 12.0;
    flake.emissionLongitude = M_PI_2;
    flake.emissionRange = 0.6283185307179586;
    flake.yAcceleration = 3.0;
    flake.scale = 0.29;
    flake.scaleRange = 0.17;
    flake.alphaSpeed = -0.075f;
    _snow.emitterCells = @[flake];
    _snow.beginTime = [self.layer convertTime:CACurrentMediaTime() fromLayer:nil] - 6.0;
    [self.layer addSublayer:_snow];
}

- (void)axs_merrychristmas_burst:(NSUInteger)index {
    NSUInteger side = arc4random_uniform(2);
    double across = arc4random_uniform(1000) * 0.2 / 1000.0;
    double down = arc4random_uniform(1000) * 0.09 / 1000.0 + 0.07;
    UIColor *color = [[self class] axs_merrychristmas_color:index ? index : 3];
    UIImage *glow = [[self class] axs_merrychristmas_glow:color];

    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.frame = self.bounds;
    emitter.emitterPosition = CGPointMake(self.bounds.size.width * ((side ? 0.1 : 0.7) + across),
                                          self.bounds.size.height * down);
    CAEmitterCell *cell = [CAEmitterCell emitterCell];
    cell.contents = (id)glow.CGImage;
    cell.contentsScale = glow.scale;
    cell.velocity = 55.0;
    cell.velocityRange = 18.0;
    cell.emissionRange = 2.0 * M_PI;
    cell.yAcceleration = 22.0;
    cell.scale = 0.22;
    cell.scaleRange = 0.09;
    cell.lifetime = 1.3f;
    cell.lifetimeRange = 0.4f;
    cell.redRange = 0.1f;
    cell.greenRange = 0.25f;
    cell.blueRange = 0.3f;
    cell.alphaSpeed = -0.75f;
    cell.birthRate = 2200.0f;
    cell.duration = 0.08;
    emitter.emitterCells = @[cell];
    emitter.beginTime = [_bursts convertTime:CACurrentMediaTime() fromLayer:nil];
    [_bursts addSublayer:emitter];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [emitter removeFromSuperlayer];
    });
}

- (void)axs_merrychristmas_update:(double)time angle:(double)angle snow:(BOOL)snow fireworks:(BOOL)fireworks {
    _snow.hidden = !snow;
    _snow.birthRate = snow ? 1.0f : 0.0f;
    if (!fireworks) {
        if (!_bursts.hidden) {
            for (CALayer *layer in [_bursts.sublayers copy]) {
                [layer removeFromSuperlayer];
            }
            _nextBurst = time + 3.0;
        }
        _bursts.hidden = YES;
    } else {
        _bursts.hidden = NO;
        if (_nextBurst <= time) {
            [self axs_merrychristmas_burst:(NSUInteger)(time * 0.25)];
            _nextBurst = time + 4.5 + arc4random_uniform(1000) * 3.5 / 1000.0;
        }
    }

    uint64_t seedA = 0xeb08eda39c9cb720ULL;
    uint64_t seedB = 0x2bb0a6367fb7d167ULL;
    uint64_t seedC = 0x69b97c7dd6668292ULL;
    uint64_t seedD = 0x2911c3eaf34b684bULL;
    NSInteger tail = -524;
    for (NSUInteger i = 0; i < _orbits.count; i++) {
        CALayer *layer = _orbits[i];
        double phase, height, reach, depth;
        if (i < 170) {
            phase = angle + 2.0 * M_PI * AxsMerryChristmasUnit(AxsMerryChristmasHash(seedA));
            height = sqrt(AxsMerryChristmasUnit(AxsMerryChristmasHash(seedB)));
            reach = (0.74 + 0.36 * AxsMerryChristmasUnit(AxsMerryChristmasHash(seedC))) *
                    _tree.radius * (0.05 + 0.95 * height);
            depth = cos(phase);
            layer.position = CGPointMake(_tree.cx + sin(phase) * reach,
                                         _tree.top + height * (_tree.base - _tree.top) + depth * reach * 0.2);
        } else if (i < 262) {
            NSUInteger local = i - 170;
            if (local > 45) {
                local = i - 216;
            }
            height = (double)local / 45.0;
            double offset = i < 216 ? 0.0 : M_PI;
            phase = angle + offset + M_PI * height * 5.2 +
                    (AxsMerryChristmasUnit(AxsMerryChristmasHash(seedD)) - 0.5) * 0.25;
            reach = _tree.radius * (0.05 + 0.95 * height) * 1.04;
            depth = cos(phase);
            layer.position = CGPointMake(_tree.cx + sin(phase) * reach,
                                         _tree.top + height * (_tree.base - _tree.top) + depth * reach * 0.2);
        } else {
            BOOL second = i >= 282;
            reach = _tree.side * (second ? 1.04 : 0.57);
            phase = angle + (double)tail * M_PI / (second ? 10.0 : 20.0);
            depth = cos(phase);
            layer.position = CGPointMake(_tree.cx + sin(phase) * reach,
                                         _tree.base + (second ? 1.89 : 1.95) * _tree.side + depth * reach * 0.2);
        }
        double twinkle = sin((double)i * 1.93 + time * 2.5) * 0.5 + 0.5;
        layer.opacity = (float)((0.42 + 0.58 * twinkle) * (0.62 + 0.38 * depth));
        seedA += 0x9e3779b97f4a7c15ULL;
        seedB += 0x9e3779b97f4a7c15ULL;
        seedC += 0x9e3779b97f4a7c15ULL;
        seedD += 0x9e3779b97f4a7c15ULL;
        tail += 2;
    }
}

@end
