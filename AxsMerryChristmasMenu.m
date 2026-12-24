#import "AxsMerryChristmasMenu.h"
#import "AxsMerryChristmasDecor.h"
#import "AxsMerryChristmasSwitch.h"

static UIImage *AxsMerryChristmasTreeIcon(void) {
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(24.0, 28.0)];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        CGContextRef ctx = context.CGContext;
        CGContextSetRGBFillColor(ctx, 1.0, 0.84, 0.45, 1.0);
        CGContextFillRect(ctx, CGRectMake(10.5, 23.0, 3.0, 4.0));
        for (NSInteger i = 2; i >= 0; i--) {
            CGFloat y = 14.0 - 5.0 * (2 - i);
            CGFloat half = 2.6 * i + 5.5;
            CGContextMoveToPoint(ctx, 12.0, y);
            CGContextAddLineToPoint(ctx, 12.0 - half, y + 10.0);
            CGContextAddLineToPoint(ctx, 12.0 + half, y + 10.0);
            CGContextSetRGBFillColor(ctx, 1.0, 0.88 - 0.065 * i, 0.51 - 0.07 * i, 1.0);
            CGContextFillPath(ctx);
        }
        for (NSUInteger i = 0; i < 10; i++) {
            double angle = (double)i * M_PI / 5.0 - M_PI_2;
            CGFloat radius = (i & 1) ? 1.7 : 3.8;
            CGPoint point = CGPointMake(12.0 + cos(angle) * radius, 4.0 + sin(angle) * radius);
            if (i == 0) {
                CGContextMoveToPoint(ctx, point.x, point.y);
            } else {
                CGContextAddLineToPoint(ctx, point.x, point.y);
            }
        }
        CGContextSetRGBFillColor(ctx, 1.0, 1.0, 0.9, 1.0);
        CGContextFillPath(ctx);
        CGFloat xs[] = {11.0, 14.0, 8.0, 15.0};
        CGFloat ys[] = {10.0, 15.0, 19.0, 21.0};
        for (NSUInteger i = 0; i < 4; i++) {
            if (i & 1) {
                CGContextSetRGBFillColor(ctx, 1.0, 1.0, 0.9, 1.0);
            } else {
                CGContextSetRGBFillColor(ctx, 1.0, 0.23, 0.18, 1.0);
            }
            CGContextFillEllipseInRect(ctx, CGRectMake(xs[i] - 1.0, ys[i] - 1.0, 2.0, 2.0));
        }
    }];
}

@implementation AxsMerryChristmasMenu {
    UIView *_sheet;
    UIScrollView *_scroll;
    UILabel *_status;
    UILabel *_count;
    UILabel *_speed;
    UILabel *_error;
    NSMutableArray<NSNumber *> *_values;
    NSMutableArray<UIView *> *_pills;
    NSMutableArray<NSArray<UIButton *> *> *_groups;
    UISelectionFeedbackGenerator *_haptic;
    BOOL _closing;
    double _offset;
}

- (instancetype)initWithFrame:(CGRect)frame options:(NSArray<NSNumber *> *)options count:(NSUInteger)count {
    self = [super initWithFrame:frame];
    if (!self) {
        return nil;
    }
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _values = [options mutableCopy];
    _pills = [NSMutableArray array];
    _groups = [NSMutableArray array];
    _haptic = [UISelectionFeedbackGenerator new];
    self.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.32];

    UIButton *backdrop = [UIButton buttonWithType:UIButtonTypeCustom];
    backdrop.frame = self.bounds;
    backdrop.autoresizingMask = self.autoresizingMask;
    [backdrop addTarget:self action:@selector(axs_merrychristmas_dismiss) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:backdrop];

    UIColor *gold = [UIColor colorWithRed:1.0 green:223.0 / 255.0 blue:150.0 / 255.0 alpha:1.0];
    UIColor *cream = [UIColor colorWithRed:1.0 green:248.0 / 255.0 blue:233.0 / 255.0 alpha:1.0];
    UIColor *dim = [UIColor colorWithRed:1.0 green:248.0 / 255.0 blue:233.0 / 255.0 alpha:0.66];
    _sheet = AxsMerryChristmasBox(CGRectMake(0.0, 0.0, 380.0, 681.0), 33.0, self, [UIColor clearColor]);
    _sheet.clipsToBounds = YES;
    _sheet.layer.borderWidth = 0.65;
    _sheet.layer.borderColor = [gold colorWithAlphaComponent:0.33].CGColor;
    UIVisualEffectView *blur = [[UIVisualEffectView alloc]
        initWithEffect:[UIBlurEffect effectWithStyle:(UIBlurEffectStyle)16]];
    blur.frame = _sheet.bounds;
    [_sheet addSubview:blur];
    UIView *tint = AxsMerryChristmasBox(_sheet.bounds, 0.0, _sheet, [UIColor clearColor]);
    CAGradientLayer *sheetGradient = AxsMerryChristmasGradient(tint,
        [UIColor colorWithRed:16.0 / 255.0 green:39.0 / 255.0 blue:31.0 / 255.0 alpha:0.89],
        [UIColor colorWithRed:50.0 / 255.0 green:18.0 / 255.0 blue:25.0 / 255.0 alpha:0.89]);
    sheetGradient.startPoint = CGPointMake(0.5, 0.0);
    sheetGradient.endPoint = CGPointMake(0.5, 1.0);

    _scroll = [[UIScrollView alloc] initWithFrame:_sheet.bounds];
    _scroll.contentSize = CGSizeMake(380.0, 681.0);
    _scroll.delaysContentTouches = NO;
    _scroll.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [_sheet addSubview:_scroll];

    AxsMerryChristmasBox(CGRectMake(172.0, 7.0, 36.0, 4.5), 2.25, _scroll,
                         [UIColor colorWithWhite:1.0 alpha:0.26]);
    UIView *badge = AxsMerryChristmasBox(CGRectMake(16.0, 26.0, 42.0, 42.0), 13.0, _scroll,
                                         [UIColor colorWithWhite:1.0 alpha:0.055]);
    badge.layer.borderColor = [gold colorWithAlphaComponent:0.5].CGColor;
    badge.layer.borderWidth = 0.65;
    UIImage *tree = AxsMerryChristmasTreeIcon();
    UIImageView *badgeImage = [[UIImageView alloc] initWithImage:tree];
    badgeImage.center = CGPointMake(21.0, 21.0);
    [badge addSubview:badgeImage];
    badgeImage.layer.shadowColor = gold.CGColor;
    badgeImage.layer.shadowRadius = 5.0;
    badgeImage.layer.shadowOpacity = 0.7f;
    badgeImage.layer.shadowOffset = CGSizeZero;

    UILabel *title = AxsMerryChristmasLabel(CGRectMake(71.0, 21.0, 254.0, 32.0), 24.0, _scroll,
                                            @"Merry Christmas", gold);
    title.font = [UIFont fontWithName:@"Baskerville-SemiBoldItalic" size:24.0] ?:
                 [UIFont italicSystemFontOfSize:23.0];
    AxsMerryChristmasLabel(CGRectMake(71.0, 52.0, 245.0, 17.0), 11.0, _scroll,
                           @"主屏圣诞树  ·  v5.2.0", dim);

    UIButton *close = [UIButton buttonWithType:UIButtonTypeCustom];
    close.frame = CGRectMake(334.0, 32.0, 30.0, 30.0);
    close.layer.cornerRadius = 15.0;
    close.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.075];
    [close setImage:[UIImage systemImageNamed:@"xmark"] forState:UIControlStateNormal];
    close.tintColor = cream;
    close.accessibilityLabel = @"关闭设置";
    [close addTarget:self action:@selector(axs_merrychristmas_dismiss) forControlEvents:UIControlEventTouchUpInside];
    [_scroll addSubview:close];

    UIView *statusCard = AxsMerryChristmasBox(CGRectMake(16.0, 81.0, 348.0, 26.0), 13.0, _scroll,
                                              [UIColor colorWithWhite:1.0 alpha:0.06]);
    UIColor *green = [UIColor colorWithRed:82.0 / 255.0 green:232.0 / 255.0 blue:151.0 / 255.0 alpha:1.0];
    UIView *dot = AxsMerryChristmasBox(CGRectMake(10.0, 9.0, 8.0, 8.0), 4.0, statusCard, green);
    dot.layer.shadowColor = green.CGColor;
    dot.layer.shadowOpacity = 1.0f;
    dot.layer.shadowRadius = 5.0;
    dot.layer.shadowOffset = CGSizeZero;
    _status = AxsMerryChristmasLabel(CGRectMake(25.0, 1.0, 193.0, 24.0), 12.0, statusCard, @"", cream);

    AxsMerryChristmasLabel(CGRectMake(20.0, 119.0, 150.0, 18.0), 12.0, _scroll, @"圣诞树", gold);
    UIView *card = AxsMerryChristmasBox(CGRectMake(16.0, 143.0, 348.0, 221.0), 18.0, _scroll,
                                        [UIColor colorWithWhite:1.0 alpha:0.052]);
    AxsMerryChristmasLabel(CGRectMake(14.0, 10.0, 140.0, 24.0), 14.0, card, @"图标数量", cream);
    _count = AxsMerryChristmasLabel(CGRectMake(167.0, 10.0, 166.0, 24.0), 11.0, card, @"", dim);
    _count.textAlignment = NSTextAlignmentRight;
    AxsMerryChristmasLabel(CGRectMake(14.0, 94.0, 140.0, 24.0), 14.0, card, @"自转速度", cream);
    _speed = AxsMerryChristmasLabel(CGRectMake(167.0, 94.0, 166.0, 24.0), 11.0, card, @"", dim);
    _speed.textAlignment = NSTextAlignmentRight;
    AxsMerryChristmasLabel(CGRectMake(14.0, 191.5, 55.0, 24.0), 14.0, card, @"彩灯", cream);
    for (NSUInteger i = 0; i < 6; i++) {
        UIView *light = AxsMerryChristmasBox(CGRectMake(57.0 + 12.0 * i, 191.5, 5.0, 5.0), 2.5, card,
                                             [AxsMerryChristmasDecor axs_merrychristmas_color:i]);
        light.layer.shadowColor = light.backgroundColor.CGColor;
        light.layer.shadowRadius = 3.0;
        light.layer.shadowOpacity = 1.0f;
        light.layer.shadowOffset = CGSizeZero;
        AxsMerryChristmasBox(CGRectMake(1.3, 1.3, 2.4, 2.4), 1.2, light, cream);
    }
    for (CGFloat y = 84.0; y < 252.0; y += 84.0) {
        AxsMerryChristmasBox(CGRectMake(14.0, y, 318.0, 0.5), 0.0, card,
                             [UIColor colorWithWhite:1.0 alpha:0.09]);
    }

    NSArray<NSArray<NSString *> *> *titles = @[@[@"40", @"60", @"80", @"全部"],
                                               @[@"慢", @"适中", @"快"],
                                               @[@"少", @"中", @"多"]];
    for (NSUInteger group = 0; group < 3; group++) {
        CGRect groupFrame = group == 2 ? CGRectMake(205.0, 178.0, 128.0, 32.0)
                                       : CGRectMake(14.0, 39.0 + 84.0 * group, 318.0, 32.0);
        UIView *segment = AxsMerryChristmasBox(groupFrame, 10.0, card,
                                               [UIColor colorWithWhite:0.0 alpha:0.25]);
        CGFloat width = groupFrame.size.width / titles[group].count;
        UIView *pill = AxsMerryChristmasBox(CGRectMake(2.5, 2.5, width - 5.0, 27.0), 9.0, segment,
                                            [UIColor clearColor]);
        AxsMerryChristmasGradient(pill,
            [UIColor colorWithRed:220.0 / 255.0 green:163.0 / 255.0 blue:68.0 / 255.0 alpha:1.0], gold);
        pill.layer.shadowColor = gold.CGColor;
        pill.layer.shadowRadius = 6.0;
        pill.layer.shadowOpacity = 0.24f;
        pill.layer.shadowOffset = CGSizeZero;
        [_pills addObject:pill];
        NSMutableArray<UIButton *> *buttons = [NSMutableArray array];
        for (NSUInteger i = 0; i < titles[group].count; i++) {
            UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
            button.frame = CGRectMake(width * i, 0.0, width, 32.0);
            button.tag = (NSInteger)(group * 10 + i);
            [button setTitle:titles[group][i] forState:UIControlStateNormal];
            [button setTitleColor:cream forState:UIControlStateNormal];
            [button setTitleColor:[UIColor colorWithRed:49.0 / 255.0 green:24.0 / 255.0
                                                   blue:7.0 / 255.0 alpha:1.0]
                         forState:UIControlStateSelected];
            button.titleLabel.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightSemibold];
            [button addTarget:self action:@selector(axs_merrychristmas_select:)
             forControlEvents:UIControlEventTouchUpInside];
            [segment addSubview:button];
            [buttons addObject:button];
        }
        [_groups addObject:buttons];
        [self axs_merrychristmas_refresh:group];
    }

    AxsMerryChristmasLabel(CGRectMake(20.0, 377.0, 150.0, 18.0), 12.0, _scroll, @"氛围", gold);
    UIView *toggleCard = AxsMerryChristmasBox(CGRectMake(16.0, 401.0, 348.0, 164.0), 18.0, _scroll,
                                              [UIColor colorWithWhite:1.0 alpha:0.052]);
    NSArray<NSString *> *toggleTitles = @[@"飘雪", @"烟花", @"壁纸压暗"];
    NSArray<NSString *> *toggleSubtitles = @[@"整屏慢慢飘落", @"上方不时绽放一朵", @"让树和彩灯更亮"];
    for (NSUInteger i = 0; i < 3; i++) {
        CGFloat y = 54.5 * i;
        if (i) {
            AxsMerryChristmasBox(CGRectMake(14.0, y, 318.0, 0.5), 0.0, toggleCard,
                                 [UIColor colorWithWhite:1.0 alpha:0.09]);
        }
        AxsMerryChristmasLabel(CGRectMake(14.0, y + 9.0, 160.0, 20.0), 14.0, toggleCard,
                               toggleTitles[i], cream);
        AxsMerryChristmasLabel(CGRectMake(14.0, y + 29.0, 250.0, 15.0), 11.0, toggleCard,
                               toggleSubtitles[i], dim);
        AxsMerryChristmasSwitch *toggle =
            [[AxsMerryChristmasSwitch alloc] initWithFrame:CGRectMake(285.0, y + 12.0, 48.0, 30.0)];
        toggle.tag = (NSInteger)(i + 3);
        toggle.selected = [_values[i + 3] boolValue];
        toggle.accessibilityLabel = toggleTitles[i];
        [toggle addTarget:self action:@selector(axs_merrychristmas_toggle:)
         forControlEvents:UIControlEventTouchUpInside];
        [toggleCard addSubview:toggle];
    }

    UIButton *stop = [UIButton buttonWithType:UIButtonTypeCustom];
    stop.frame = CGRectMake(16.0, 580.0, 348.0, 50.0);
    stop.layer.cornerRadius = 17.0;
    stop.layer.borderWidth = 0.7;
    stop.layer.borderColor = [gold colorWithAlphaComponent:0.6].CGColor;
    AxsMerryChristmasGradient(stop,
        [UIColor colorWithRed:144.0 / 255.0 green:19.0 / 255.0 blue:34.0 / 255.0 alpha:1.0],
        [UIColor colorWithRed:189.0 / 255.0 green:39.0 / 255.0 blue:37.0 / 255.0 alpha:1.0]);
    [stop setTitle:@"    停止并还原" forState:UIControlStateNormal];
    UIImageView *stopImage = [[UIImageView alloc] initWithImage:tree];
    stopImage.frame = CGRectMake(123.0, 17.0, 14.0, 16.0);
    [stop addSubview:stopImage];
    stop.titleLabel.font = [UIFont boldSystemFontOfSize:16.0];
    [stop addTarget:self action:@selector(axs_merrychristmas_stop) forControlEvents:UIControlEventTouchUpInside];
    [_scroll addSubview:stop];

    _error = AxsMerryChristmasLabel(CGRectMake(12.0, 637.0, 356.0, 16.0), 10.0, _scroll,
                                    @"双指长按开始  ·  单击空白处停止  ·  长按打开设置", dim);
    _error.textAlignment = NSTextAlignmentCenter;
    UILabel *byline = AxsMerryChristmasLabel(CGRectMake(12.0, 654.0, 356.0, 15.0), 11.0, _scroll,
                                             @"MerryChristmas by Axs", [gold colorWithAlphaComponent:0.74]);
    byline.font = [UIFont fontWithName:@"Baskerville-SemiBoldItalic" size:11.0] ?:
                  [UIFont italicSystemFontOfSize:11.0];
    byline.textAlignment = NSTextAlignmentCenter;

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]
        initWithTarget:self action:@selector(axs_merrychristmas_pan:)];
    [_sheet addGestureRecognizer:pan];
    [_scroll.panGestureRecognizer requireGestureRecognizerToFail:pan];
    pan.delegate = self;

    [self axs_merrychristmas_status:count lights:[@[@50, @90, @140][[_values[2] integerValue]] integerValue]];
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat scale = fmin(1.15, self.bounds.size.width / 406.0);
    CGFloat height = fmin(681.0, (self.bounds.size.height - self.safeAreaInsets.top - 16.0) / scale);
    _sheet.bounds = CGRectMake(0.0, 0.0, 380.0, height);
    _sheet.transform = CGAffineTransformMake(scale, 0.0, 0.0, scale, 0.0, _offset);
    _sheet.center = CGPointMake(CGRectGetMidX(self.bounds),
                                self.bounds.size.height - scale * (height * 0.5 + 8.0));
    _scroll.frame = _sheet.bounds;
}

- (void)axs_merrychristmas_status:(NSUInteger)count lights:(NSUInteger)lights {
    _status.text = [NSString stringWithFormat:@"正在播放 · %lu 个图标 · %lu 颗彩灯",
                   (unsigned long)count, (unsigned long)lights];
    _count.text = [NSString stringWithFormat:@"当前 %lu 个", (unsigned long)count];
    _speed.text = @[@"34 秒一圈", @"22 秒一圈", @"13 秒一圈"][[_values[1] integerValue]];
}

- (void)axs_merrychristmas_refresh:(NSUInteger)group {
    NSInteger value = [_values[group] integerValue];
    for (UIButton *button in _groups[group]) {
        button.selected = button.tag % 10 == value;
    }
    _pills[group].center = _groups[group][value].center;
}

- (BOOL)axs_merrychristmas_save:(NSUInteger)index value:(NSInteger)value {
    NSString *key = AxsMerryChristmasKeys()[index];
    NSNumber *number = @(value);
    NSString *path = @"/var/mobile/Library/Preferences/com.axs.appicondance.plist";
    NSError *error = nil;
    BOOL saved = NO;
    NSMutableDictionary *preferences = nil;
    if (!key.length || !path.length) {
        error = [NSError errorWithDomain:@"com.axs.appicondance" code:1
                                userInfo:@{NSLocalizedDescriptionKey: @"Invalid preference path or key"}];
    } else if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        id existing = [NSDictionary dictionaryWithContentsOfFile:path];
        if (![existing isKindOfClass:[NSDictionary class]]) {
            NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.axs.appicondance"];
            existing = [defaults persistentDomainForName:@"com.axs.appicondance"] ?: @{};
        }
        preferences = [existing mutableCopy];
    } else {
        NSData *data = [NSData dataWithContentsOfFile:path options:0 error:&error];
        id existing = data ? [NSPropertyListSerialization propertyListWithData:data
                                                                        options:NSPropertyListMutableContainersAndLeaves
                                                                         format:NULL error:&error] : nil;
        if ([existing isKindOfClass:[NSDictionary class]]) {
            preferences = [existing mutableCopy];
        } else if (!error) {
            error = [NSError errorWithDomain:@"com.axs.appicondance" code:2
                                    userInfo:@{NSLocalizedDescriptionKey: @"Preferences are not a dictionary"}];
        }
    }
    if (preferences) {
        if (number) {
            preferences[key] = number;
        } else {
            [preferences removeObjectForKey:key];
        }
        NSString *directory = [path stringByDeletingLastPathComponent];
        if ([[NSFileManager defaultManager] createDirectoryAtPath:directory
                                      withIntermediateDirectories:YES attributes:nil error:&error]) {
            NSData *data = [NSPropertyListSerialization dataWithPropertyList:preferences
                                                                       format:NSPropertyListXMLFormat_v1_0
                                                                      options:0 error:&error];
            if (data && [data writeToFile:path options:NSDataWritingAtomic error:&error]) {
                NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.axs.appicondance"];
                [defaults setPersistentDomain:preferences forName:@"com.axs.appicondance"];
                [defaults synchronize];
                saved = YES;
                CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                    CFSTR("com.axs.appicondance.preferences-changed"), NULL, NULL, true);
            }
        }
    }
    if (!saved) {
        _error.text = [@"设置保存失败 · " stringByAppendingString:
                       error.localizedDescription ?: @"请检查配置文件"];
        _error.textColor = [UIColor systemOrangeColor];
    } else {
        _error.text = @"双指长按开始  ·  单击空白处停止  ·  长按打开设置";
        _error.textColor = [UIColor colorWithWhite:1.0 alpha:0.66];
        _values[index] = @(value);
        [_haptic selectionChanged];
        if (self.axs_merrychristmas_change) {
            self.axs_merrychristmas_change(index, value);
        }
    }
    return saved;
}

- (void)axs_merrychristmas_select:(UIButton *)sender {
    if (sender.selected) {
        return;
    }
    NSUInteger group = (NSUInteger)sender.tag / 10;
    if ([self axs_merrychristmas_save:group value:sender.tag % 10]) {
        [UIView animateWithDuration:0.22 animations:^{
            [self axs_merrychristmas_refresh:group];
        }];
    }
}

- (void)axs_merrychristmas_toggle:(UIButton *)sender {
    if ([self axs_merrychristmas_save:(NSUInteger)sender.tag value:!sender.selected]) {
        [UIView animateWithDuration:0.2 animations:^{
            sender.selected = !sender.selected;
        }];
    }
}

- (void)axs_merrychristmas_offset:(double)offset {
    _offset = offset;
    CGFloat scale = fmin(1.15, self.bounds.size.width / 406.0);
    _sheet.transform = CGAffineTransformMake(scale, 0.0, 0.0, scale, 0.0, offset);
    CGFloat alpha = fmax(1.0 - offset / self.bounds.size.height, 0.0) * 0.32;
    self.backgroundColor = [UIColor colorWithWhite:0.0 alpha:alpha];
}

- (void)axs_merrychristmas_present {
    [self setNeedsLayout];
    [self layoutIfNeeded];
    [self axs_merrychristmas_offset:self.bounds.size.height];
    [UIView animateWithDuration:0.48 delay:0.0 usingSpringWithDamping:0.89
          initialSpringVelocity:0.0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        [self axs_merrychristmas_offset:0.0];
    } completion:nil];
}

- (void)axs_merrychristmas_finish:(BOOL)stop {
    if (_closing) {
        return;
    }
    _closing = YES;
    [UIView animateWithDuration:0.27 animations:^{
        [self axs_merrychristmas_offset:self.bounds.size.height];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (self.axs_merrychristmas_close) {
            self.axs_merrychristmas_close(stop);
        }
    }];
}

- (void)axs_merrychristmas_stop {
    [self axs_merrychristmas_finish:YES];
}

- (void)axs_merrychristmas_dismiss {
    [self axs_merrychristmas_finish:NO];
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    CGPoint velocity = [(UIPanGestureRecognizer *)gestureRecognizer velocityInView:self];
    return velocity.y > fabs(velocity.x) && _scroll.contentOffset.y <= 0.0;
}

- (void)axs_merrychristmas_pan:(UIPanGestureRecognizer *)gesture {
    CGFloat offset = fmax([gesture translationInView:self].y, 0.0);
    if (gesture.state == UIGestureRecognizerStateChanged) {
        [self axs_merrychristmas_offset:offset];
    }
    if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled) {
        if (offset > 110.0 || [gesture velocityInView:self].y > 800.0) {
            [self axs_merrychristmas_dismiss];
        } else {
            [UIView animateWithDuration:0.2 animations:^{
                [self axs_merrychristmas_offset:0.0];
            }];
        }
    }
}

@end
