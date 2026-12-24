#import "AxsAppiconDanceConfig.h"
#import "AxsAppiconDanceAnimator.h"
#import "AxsSpringBoardInterfaces.h"

static void AxsAppiconDancePreferencesChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    AxsAppiconDanceConfig *config = (__bridge AxsAppiconDanceConfig *)observer;
    dispatch_async(config.reloadQueue, ^{
        [config axs_appicondance_reload];
    });
}

@implementation AxsAppiconDanceConfig

+ (instancetype)axs_appicondance_shared {
    static AxsAppiconDanceConfig *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[self alloc] init];
    });
    return shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _reloadQueue = dispatch_queue_create("com.axs.appicondance.preferences", NULL);
        [self axs_appicondance_reload];
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                        (__bridge const void *)self,
                                        AxsAppiconDancePreferencesChanged,
                                        CFSTR("com.axs.appicondance.preferences-changed"),
                                        NULL,
                                        CFNotificationSuspensionBehaviorDeliverImmediately);
        dispatch_async(_reloadQueue, ^{
            [self axs_appicondance_reload];
        });
    }
    return self;
}

- (void)axs_appicondance_reload {
    NSString *path = @"/var/mobile/Library/Preferences/com.axs.appicondance.plist";
    NSDictionary *preferences = path.length ? [NSDictionary dictionaryWithContentsOfFile:path] : nil;
    NSDictionary *snapshot;
    if ([preferences isKindOfClass:[NSDictionary class]]) {
        snapshot = preferences;
    } else {
        NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.axs.appicondance"];
        NSDictionary *domain = [defaults persistentDomainForName:@"com.axs.appicondance"];
        snapshot = domain ?: @{};
    }
    self.snapshot = snapshot;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (![self axs_appicondance_isEnabled] || ![self axs_appicondance_isBasketballEnabled]) {
            AxsAppiconDanceAnimator *animator = [AxsAppiconDanceAnimator axs_appicondance_shared];
            if ([animator axs_appicondance_isActive]) {
                [animator axs_appicondance_stopImmediately];
            }
        }
        [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_refreshConfiguration];
        [[AxsAppiconDancePageEffects axs_appicondance_shared] axs_appicondance_refresh];
    });
}

- (BOOL)axs_appicondance_boolForKey:(NSString *)key {
    id value = self.snapshot[key];
    if (![value isKindOfClass:[NSNumber class]]) {
        return YES;
    }
    return [value boolValue];
}

- (NSDictionary *)axs_appicondance_pageSettings {
    id value = self.snapshot[@"pageEffects"];
    if (![value isKindOfClass:[NSDictionary class]]) {
        return @{};
    }
    return value;
}

- (BOOL)axs_appicondance_isEnabled {
    return [self axs_appicondance_boolForKey:@"enabled"];
}

- (BOOL)axs_appicondance_isQueueEnabled {
    id value = self.snapshot[@"queueEnabled"];
    if (![value isKindOfClass:[NSNumber class]]) {
        return NO;
    }
    return [value boolValue];
}

- (BOOL)axs_appicondance_isBasketballEnabled {
    return [self axs_appicondance_boolForKey:@"basketballEnabled"];
}

- (BOOL)axs_appicondance_isChristmasEnabled {
    return [self axs_appicondance_boolForKey:@"christmasEnabled"];
}

- (void)dealloc {
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge const void *)self);
}

@end
