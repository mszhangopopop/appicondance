#import "AxsMerryChristmasShared.h"

@interface AxsMerryChristmasDecor : UIView
+ (UIColor *)axs_merrychristmas_color:(NSUInteger)index;
+ (UIImage *)axs_merrychristmas_glow:(UIColor *)color;
- (void)axs_merrychristmas_star;
- (void)axs_merrychristmas_sparkle:(CGRect)rect rate:(double)rate life:(double)life drift:(double)drift image:(UIImage *)image;
- (void)axs_merrychristmas_build:(AxsMerryChristmasTree)tree;
- (void)axs_merrychristmas_burst:(NSUInteger)index;
- (void)axs_merrychristmas_update:(double)time angle:(double)angle snow:(BOOL)snow fireworks:(BOOL)fireworks;
@end
