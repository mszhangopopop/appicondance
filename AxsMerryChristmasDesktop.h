#import "AxsMerryChristmasShared.h"
#import "AxsMerryChristmasItem.h"

@protocol AxsMerryChristmasStatusAssertion <NSObject>
- (void)acquire;
- (void)invalidate;
@end

@interface AxsMerryChristmasDesktop : NSObject
@property (nonatomic, readonly) NSArray<AxsMerryChristmasItem *> *axs_merrychristmas_items;
@property (nonatomic, readonly) double axs_merrychristmas_side;
- (instancetype)initWithHost:(UIView *)host;
- (void)axs_merrychristmas_remember:(UIView *)view;
- (void)axs_merrychristmas_scan:(UIView *)view home:(UIWindow *)home dock:(BOOL)dock;
- (void)axs_merrychristmas_hide;
- (void)axs_merrychristmas_restore;
@end
