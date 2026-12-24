#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

typedef struct {
    CGPoint p;
    CGFloat rot;
    CGFloat scale;
    CGFloat alpha;
    CGFloat z;
} AxsDancePose;

@interface AxsDanceDancerSprite : NSObject

@property (nonatomic, strong) CALayer *layer;
@property (nonatomic, assign) CGPoint homeCenter;
@property (nonatomic, assign) BOOL isOnHomeScreen;
@property (nonatomic, assign) AxsDancePose returnStartPose;
@property (nonatomic, assign) AxsDancePose lastPose;

@end
