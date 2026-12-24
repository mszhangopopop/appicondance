#import "AxsMerryChristmasSwitch.h"

@implementation AxsMerryChristmasSwitch {
    UIView *_knob;
    CAGradientLayer *_track;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.layer.cornerRadius = 15.0;
        self.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.13];
        UIColor *first = [UIColor colorWithRed:149.0 / 255.0 green:19.0 / 255.0 blue:38.0 / 255.0 alpha:1.0];
        UIColor *second = [UIColor colorWithRed:196.0 / 255.0 green:40.0 / 255.0 blue:34.0 / 255.0 alpha:1.0];
        _track = AxsMerryChristmasGradient(self, first, second);
        UIColor *knobColor = [UIColor colorWithRed:1.0 green:251.0 / 255.0 blue:239.0 / 255.0 alpha:1.0];
        _knob = AxsMerryChristmasBox(CGRectMake(2.0, 2.0, 26.0, 26.0), 13.0, self, knobColor);
        _knob.userInteractionEnabled = NO;
        _knob.layer.shadowColor = [UIColor blackColor].CGColor;
        _knob.layer.shadowRadius = 2.0;
        _knob.layer.shadowOpacity = 0.25f;
        _knob.layer.shadowOffset = CGSizeMake(0.0, 1.0);
    }
    return self;
}

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    _track.opacity = selected ? 1.0f : 0.0f;
    _knob.center = CGPointMake(selected ? 33.0 : 15.0, 15.0);
    self.accessibilityValue = selected ? @"开" : @"关";
}

@end
