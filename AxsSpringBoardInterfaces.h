#import <UIKit/UIKit.h>

typedef struct {
    double width;
    double height;
    double scale;
    double cornerRadius;
} SBIconImageInfo;

@interface SBIconView : UIView
- (id)icon;
- (id)customIconImageViewController;
- (UIImage *)iconImageSnapshot;
- (SBIconImageInfo)iconImageInfo;
- (CGRect)iconImageFrame;
- (UIView *)_iconImageView;
@end

@interface SBIconListView : UIView
- (void)enumerateIconViewsUsingBlock:(void (^)(SBIconView *iconView))block;
- (SBIconImageInfo)iconImageInfoForGridSizeClass:(NSUInteger)gridSizeClass;
@end

@interface SBRootFolderView : UIView
- (SBIconListView *)dockListView;
@end

@interface SBIconManager : NSObject
- (id)rootFolderController;
- (SBIconListView *)currentRootIconList;
- (SBIconListView *)dockListView;
- (id)openedFolder;
- (BOOL)isEditing;
- (BOOL)rootFolderContentVisible;
- (id)rootFolder;
@end

@interface SBRootFolderController : NSObject
- (SBRootFolderView *)rootFolderView;
@end

@interface SBIconController : UIViewController
+ (instancetype)sharedInstance;
+ (instancetype)sharedInstanceIfExists;
- (SBIconManager *)iconManager;
- (id)rootFolderController;
@end

@interface SBLockScreenManager : NSObject
+ (instancetype)sharedInstanceIfExists;
- (BOOL)isUILocked;
- (BOOL)isLockScreenVisible;
@end

@interface SBFolder : NSObject
- (id)leafIcons;
- (NSArray *)allIcons;
@end

@interface SBIcon : NSObject
- (BOOL)isWidgetIcon;
- (BOOL)isFolderIcon;
- (UIImage *)iconImageWithInfo:(SBIconImageInfo)info;
- (UIImage *)generateIconImageWithInfo:(SBIconImageInfo)info;
@end

@interface UIApplication (AxsAppiconDance)
- (id)_accessibilityFrontMostApplication;
@end

@interface AxsAppiconDanceQueue : NSObject
+ (instancetype)axs_appicondance_shared;
- (void)axs_appicondance_registerIconView:(UIView *)iconView;
- (void)axs_appicondance_unregisterIconView:(UIView *)iconView;
- (void)axs_appicondance_prepareForLayout:(UIView *)iconView;
- (void)axs_appicondance_refreshConfiguration;
- (void)axs_appicondance_suspend;
- (void)axs_appicondance_resumeIfPossible;
@end

@interface AxsAppiconDancePageEffects : NSObject
+ (instancetype)axs_appicondance_shared;
- (void)axs_appicondance_scrollFolder:(UIView *)folderView scrollView:(UIScrollView *)scrollView;
- (void)axs_appicondance_finishFolder:(UIView *)folderView;
- (void)axs_appicondance_refresh;
@end

@interface AxsMerryChristmasScene : UIView
+ (void)axs_merrychristmas_installOnView:(UIView *)view;
+ (void)axs_merrychristmas_removeFromView:(UIView *)view;
@end
