#import "AxsMerryChristmasShared.h"

@interface AxsMerryChristmasScene : UIView <UIGestureRecognizerDelegate>
+ (void)axs_merrychristmas_installOnView:(UIView *)view;
+ (void)axs_merrychristmas_removeFromView:(UIView *)view;
+ (void)axs_merrychristmas_begin:(UILongPressGestureRecognizer *)gesture;
+ (void)axs_merrychristmas_startOn:(UIView *)host;
- (void)axs_merrychristmas_prepare;
- (void)axs_merrychristmas_refreshLayers;
- (void)axs_merrychristmas_sizeIcons;
- (void)axs_merrychristmas_layout;
- (void)axs_merrychristmas_render;
- (void)axs_merrychristmas_tick:(CADisplayLink *)link;
- (void)axs_merrychristmas_menu:(UILongPressGestureRecognizer *)gesture;
- (void)axs_merrychristmas_stop;
- (void)axs_merrychristmas_windowHidden:(NSNotification *)notification;
- (void)axs_merrychristmas_end;
@end
