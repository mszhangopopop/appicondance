#import "AxsMerryChristmasShared.h"

@class AxsMerryChristmasScene;

@interface AxsMerryChristmasClock : NSObject
@property (nonatomic, weak) AxsMerryChristmasScene *axs_merrychristmas_scene;
- (void)axs_merrychristmas_tick:(CADisplayLink *)link;
@end
