#import "AxsMerryChristmasShared.h"

@interface AxsMerryChristmasMenu : UIView <UIGestureRecognizerDelegate>
@property (nonatomic, copy) void (^axs_merrychristmas_change)(NSUInteger index, NSInteger value);
@property (nonatomic, copy) void (^axs_merrychristmas_close)(BOOL stop);
- (instancetype)initWithFrame:(CGRect)frame options:(NSArray<NSNumber *> *)options count:(NSUInteger)count;
- (void)axs_merrychristmas_status:(NSUInteger)count lights:(NSUInteger)lights;
- (void)axs_merrychristmas_refresh:(NSUInteger)group;
- (BOOL)axs_merrychristmas_save:(NSUInteger)index value:(NSInteger)value;
- (void)axs_merrychristmas_select:(UIButton *)sender;
- (void)axs_merrychristmas_toggle:(UIButton *)sender;
- (void)axs_merrychristmas_offset:(double)offset;
- (void)axs_merrychristmas_present;
- (void)axs_merrychristmas_finish:(BOOL)stop;
- (void)axs_merrychristmas_stop;
- (void)axs_merrychristmas_dismiss;
- (void)axs_merrychristmas_pan:(UIPanGestureRecognizer *)gesture;
@end
