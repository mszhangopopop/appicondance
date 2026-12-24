#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

typedef struct {
    double cx;
    double top;
    double base;
    double radius;
    double side;
} AxsMerryChristmasTree;

static inline double AxsMerryChristmasClamp01(double value) {
    return fmin(fmax(value, 0.0), 1.0);
}

static inline double AxsMerryChristmasSmooth(double value) {
    value = AxsMerryChristmasClamp01(value);
    return value * value * (3.0 - 2.0 * value);
}

static inline uint64_t AxsMerryChristmasHash(uint64_t value) {
    value = (value ^ (value >> 30)) * 0xbf58476d1ce4e5b9ULL;
    value = (value ^ (value >> 27)) * 0x94d049bb133111ebULL;
    return value ^ (value >> 31);
}

static inline double AxsMerryChristmasUnit(uint64_t value) {
    return (double)((value >> 11) ^ (value >> 42)) / 9007199254740992.0;
}

__attribute__((visibility("hidden"))) UIView *AxsMerryChristmasBox(CGRect frame, CGFloat radius, UIView *parent, UIColor *color);
__attribute__((visibility("hidden"))) CAGradientLayer *AxsMerryChristmasGradient(UIView *view, UIColor *first, UIColor *second);
__attribute__((visibility("hidden"))) UILabel *AxsMerryChristmasLabel(CGRect frame, CGFloat fontSize, UIView *parent, NSString *text, UIColor *color);
__attribute__((visibility("hidden"))) id AxsMerryChristmasObject(id object, NSString *name);
__attribute__((visibility("hidden"))) NSString *AxsMerryChristmasBundleID(id icon);

__attribute__((visibility("hidden"))) BOOL AxsMerryChristmasEnabled(void);

static inline NSArray<NSString *> *AxsMerryChristmasKeys(void) {
    return @[@"countIndex", @"speed", @"lights", @"snow", @"fireworks", @"dim"];
}

static inline NSArray<NSNumber *> *AxsMerryChristmasDefaults(void) {
    return @[@2, @1, @1, @1, @1, @1];
}

static inline NSDictionary *AxsMerryChristmasPreferences(void) {
    NSString *path = @"/var/mobile/Library/Preferences/com.axs.appicondance.plist";
    id value = path.length ? [NSDictionary dictionaryWithContentsOfFile:path] : nil;
    if (![value isKindOfClass:[NSDictionary class]]) {
        NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.axs.appicondance"];
        value = [defaults persistentDomainForName:@"com.axs.appicondance"] ?: @{};
    }
    return value;
}

