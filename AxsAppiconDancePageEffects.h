#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@class AxsAppiconDancePageAnimator;

@interface AxsAppiconDancePageState : NSObject
@property (nonatomic, weak) UIView *view;
@property (nonatomic, assign) CATransform3D transform;
@property (nonatomic, assign) CGPoint position;
@property (nonatomic, assign) CGFloat alpha;
@end

@interface AxsAppiconDancePageEffects : NSObject
@property (nonatomic, strong) AxsAppiconDancePageAnimator *animator;
@property (nonatomic, strong) NSMapTable *states;
@property (nonatomic, assign) unsigned int randomSeed;

+ (instancetype)axs_appicondance_shared;
- (void)axs_appicondance_restore:(UIView *)listView;
- (void)axs_appicondance_capture:(UIView *)view
                            into:(NSMutableArray *)states
                            seen:(NSHashTable *)seen;
- (void)axs_appicondance_scrollFolder:(id)folderView scrollView:(UIScrollView *)scrollView;
- (void)axs_appicondance_finishFolder:(id)folderView;
- (void)axs_appicondance_refresh;
@end
