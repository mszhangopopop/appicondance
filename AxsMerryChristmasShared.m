#import "AxsMerryChristmasShared.h"
#import <objc/message.h>

UIView *AxsMerryChristmasBox(CGRect frame, CGFloat radius, UIView *parent, UIColor *color) {
    UIView *view = [[UIView alloc] initWithFrame:frame];
    view.backgroundColor = color;
    view.layer.cornerRadius = radius;
    view.layer.cornerCurve = kCACornerCurveContinuous;
    [parent addSubview:view];
    return view;
}

CAGradientLayer *AxsMerryChristmasGradient(UIView *view, UIColor *first, UIColor *second) {
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = view.bounds;
    gradient.colors = @[(id)first.CGColor, (id)second.CGColor];
    gradient.startPoint = CGPointMake(0.0, 0.5);
    gradient.endPoint = CGPointMake(1.0, 0.5);
    gradient.cornerRadius = view.layer.cornerRadius;
    gradient.cornerCurve = kCACornerCurveContinuous;
    [view.layer insertSublayer:gradient atIndex:0];
    return gradient;
}

UILabel *AxsMerryChristmasLabel(CGRect frame, CGFloat fontSize, UIView *parent, NSString *text, UIColor *color) {
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.text = text;
    label.font = [UIFont systemFontOfSize:fontSize weight:UIFontWeightMedium];
    label.textColor = color;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.75;
    [parent addSubview:label];
    return label;
}

id AxsMerryChristmasObject(id object, NSString *name) {
    SEL selector = NSSelectorFromString(name);
    if (![object respondsToSelector:selector]) {
        return nil;
    }
    NSMethodSignature *signature = [object methodSignatureForSelector:selector];
    if (signature.numberOfArguments != 2 || signature.methodReturnType[0] != '@') {
        return nil;
    }
    return ((id (*)(id, SEL))objc_msgSend)(object, selector);
}

NSString *AxsMerryChristmasBundleID(id icon) {
    id value = AxsMerryChristmasObject(icon, @"applicationBundleID");
    if (![value isKindOfClass:[NSString class]] || [value length] == 0) {
        return nil;
    }
    return value;
}

BOOL AxsMerryChristmasEnabled(void) {
    NSDictionary *preferences = AxsMerryChristmasPreferences();
    for (NSString *key in @[@"enabled", @"christmasEnabled"]) {
        id value = preferences[key];
        if ([value isKindOfClass:[NSNumber class]] && ![(NSNumber *)value boolValue]) {
            return NO;
        }
    }
    return YES;
}
