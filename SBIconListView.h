#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SBIconView : UIView
@end

@interface SBIconListView : UIView
- (void)enumerateIconViewsUsingBlock:(void (^)(SBIconView *iconView,
                                               NSUInteger index,
                                               BOOL *stop))block;
- (NSUInteger)iconColumnsForCurrentOrientation;
@end

NSArray<UIView *> *AxsAppiconDanceIconViews(SBIconListView *view);

NS_ASSUME_NONNULL_END
