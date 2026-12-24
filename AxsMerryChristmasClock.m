#import "AxsMerryChristmasClock.h"
#import "AxsMerryChristmasScene.h"

@implementation AxsMerryChristmasClock
- (void)axs_merrychristmas_tick:(CADisplayLink *)link {
    AxsMerryChristmasScene *scene = self.axs_merrychristmas_scene;
    if (!scene) {
        [link invalidate];
    } else {
        [scene axs_merrychristmas_tick:link];
    }
}
@end
