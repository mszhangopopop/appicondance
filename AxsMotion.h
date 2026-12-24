#import <UIKit/UIKit.h>

typedef struct {
    CGPoint points[18];
    CGFloat ballAlpha;
} AxsMotionSample;

#ifdef __cplusplus
extern "C" {
#endif
void AxsSampleMotionAtTime(double time, AxsMotionSample *sample);
#ifdef __cplusplus
}
#endif
