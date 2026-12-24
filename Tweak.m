#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "AxsAppiconDanceAnimator.h"
#import "AxsAppiconDanceConfig.h"
#import "AxsSpringBoardInterfaces.h"

void MSHookMessageEx(Class cls, SEL selector, IMP replacement, IMP *result);

static IMP AxsOrigSBIconViewDidMoveToWindow;
static IMP AxsOrigSBIconViewWillMoveToWindow;
static IMP AxsOrigSBIconViewLayoutSubviews;
static IMP AxsOrigSBIconViewPrepareForReuse;
static IMP AxsOrigSBFolderViewScrollViewDidScroll;
static IMP AxsOrigSBFolderViewScrollViewDidEndDecelerating;
static IMP AxsOrigSBFolderViewScrollViewDidEndDragging;
static IMP AxsOrigSBFolderViewScrollViewDidEndScrollingAnimation;
static IMP AxsOrigSBHomeScreenWindowMotionEnded;
static IMP AxsOrigSBLockScreenManagerLockUI;
static IMP AxsOrigSBRootFolderViewUpdateVisibleColumnRange;
static IMP AxsOrigSBHomeScreenViewControllerViewDidAppear;
static IMP AxsOrigSBHomeScreenViewControllerViewDidDisappear;
static IMP AxsOrigSBIconControllerViewDidAppear;
static IMP AxsOrigSBIconControllerViewDidDisappear;

static void AxsSBIconViewDidMoveToWindow(UIView *self, SEL _cmd) {
    ((void (*)(UIView *, SEL))AxsOrigSBIconViewDidMoveToWindow)(self, _cmd);
    [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_registerIconView:self];
}

static void AxsSBIconViewWillMoveToWindow(UIView *self, SEL _cmd, UIWindow *newWindow) {
    if (!newWindow) {
        [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_unregisterIconView:self];
    }
    ((void (*)(UIView *, SEL, UIWindow *))AxsOrigSBIconViewWillMoveToWindow)(self, _cmd, newWindow);
}

static void AxsSBIconViewLayoutSubviews(UIView *self, SEL _cmd) {
    AxsAppiconDanceQueue *queue = [AxsAppiconDanceQueue axs_appicondance_shared];
    [queue axs_appicondance_prepareForLayout:self];
    ((void (*)(UIView *, SEL))AxsOrigSBIconViewLayoutSubviews)(self, _cmd);
    [queue axs_appicondance_registerIconView:self];
}

static void AxsSBIconViewPrepareForReuse(UIView *self, SEL _cmd) {
    [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_unregisterIconView:self];
    ((void (*)(UIView *, SEL))AxsOrigSBIconViewPrepareForReuse)(self, _cmd);
}

static void AxsSBFolderViewScrollViewDidScroll(UIView *self, SEL _cmd, UIScrollView *scrollView) {
    ((void (*)(UIView *, SEL, UIScrollView *))AxsOrigSBFolderViewScrollViewDidScroll)(self, _cmd, scrollView);
    [[AxsAppiconDancePageEffects axs_appicondance_shared] axs_appicondance_scrollFolder:self scrollView:scrollView];
}

static void AxsSBFolderViewScrollViewDidEndDecelerating(UIView *self, SEL _cmd, UIScrollView *scrollView) {
    ((void (*)(UIView *, SEL, UIScrollView *))AxsOrigSBFolderViewScrollViewDidEndDecelerating)(self, _cmd, scrollView);
    [[AxsAppiconDancePageEffects axs_appicondance_shared] axs_appicondance_finishFolder:self];
}

static void AxsSBFolderViewScrollViewDidEndDragging(UIView *self, SEL _cmd, UIScrollView *scrollView, BOOL willDecelerate) {
    ((void (*)(UIView *, SEL, UIScrollView *, BOOL))AxsOrigSBFolderViewScrollViewDidEndDragging)(self, _cmd, scrollView, willDecelerate);
    if (!willDecelerate) {
        [[AxsAppiconDancePageEffects axs_appicondance_shared] axs_appicondance_finishFolder:self];
    }
}

static void AxsSBFolderViewScrollViewDidEndScrollingAnimation(UIView *self, SEL _cmd, UIScrollView *scrollView) {
    ((void (*)(UIView *, SEL, UIScrollView *))AxsOrigSBFolderViewScrollViewDidEndScrollingAnimation)(self, _cmd, scrollView);
    [[AxsAppiconDancePageEffects axs_appicondance_shared] axs_appicondance_finishFolder:self];
}

static void AxsSBHomeScreenWindowMotionEnded(UIWindow *self, SEL _cmd, UIEventSubtype motion, UIEvent *event) {
    ((void (*)(UIWindow *, SEL, UIEventSubtype, UIEvent *))AxsOrigSBHomeScreenWindowMotionEnded)(self, _cmd, motion, event);
    if (motion == UIEventSubtypeMotionShake || (event && event.subtype == UIEventSubtypeMotionShake)) {
        AxsAppiconDanceConfig *config = [AxsAppiconDanceConfig axs_appicondance_shared];
        if ([config axs_appicondance_isEnabled] && [config axs_appicondance_isBasketballEnabled]) {
            [[AxsAppiconDanceAnimator axs_appicondance_shared] axs_appicondance_handleShakeFromWindow:self];
        }
    }
}

static void AxsSBLockScreenManagerLockUI(id self, SEL _cmd, NSInteger source, id options, id completion) {
    AxsAppiconDanceAnimator *animator = [AxsAppiconDanceAnimator axs_appicondance_shared];
    if ([animator axs_appicondance_isActive]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [animator axs_appicondance_stopImmediately];
        });
    }
    ((void (*)(id, SEL, NSInteger, id, id))AxsOrigSBLockScreenManagerLockUI)(self, _cmd, source, options, completion);
}

static void AxsSBRootFolderViewUpdateVisibleColumnRange(UIView *self, SEL _cmd, NSUInteger totalLists, NSUInteger iconVisibilityHandling) {
    AxsAppiconDanceConfig *config = [AxsAppiconDanceConfig axs_appicondance_shared];
    if ([config axs_appicondance_isEnabled] && [[config axs_appicondance_pageSettings][@"enabled"] boolValue]) {
        iconVisibilityHandling = 0;
    }
    ((void (*)(UIView *, SEL, NSUInteger, NSUInteger))AxsOrigSBRootFolderViewUpdateVisibleColumnRange)(self, _cmd, totalLists, iconVisibilityHandling);
}

static void AxsInstallChristmasScene(UIViewController *viewController) {
    AxsAppiconDanceConfig *config = [AxsAppiconDanceConfig axs_appicondance_shared];
    if ([config axs_appicondance_isEnabled] && [config axs_appicondance_isChristmasEnabled]) {
        [AxsMerryChristmasScene axs_merrychristmas_installOnView:viewController.view];
    }
}

static void AxsSBHomeScreenViewControllerViewDidAppear(UIViewController *self, SEL _cmd, BOOL animated) {
    ((void (*)(UIViewController *, SEL, BOOL))AxsOrigSBHomeScreenViewControllerViewDidAppear)(self, _cmd, animated);
    AxsInstallChristmasScene(self);
}

static void AxsSBHomeScreenViewControllerViewDidDisappear(UIViewController *self, SEL _cmd, BOOL animated) {
    [AxsMerryChristmasScene axs_merrychristmas_removeFromView:self.view];
    ((void (*)(UIViewController *, SEL, BOOL))AxsOrigSBHomeScreenViewControllerViewDidDisappear)(self, _cmd, animated);
}

static void AxsSBIconControllerViewDidAppear(UIViewController *self, SEL _cmd, BOOL animated) {
    ((void (*)(UIViewController *, SEL, BOOL))AxsOrigSBIconControllerViewDidAppear)(self, _cmd, animated);
    AxsInstallChristmasScene(self);
}

static void AxsSBIconControllerViewDidDisappear(UIViewController *self, SEL _cmd, BOOL animated) {
    [AxsMerryChristmasScene axs_merrychristmas_removeFromView:self.view];
    ((void (*)(UIViewController *, SEL, BOOL))AxsOrigSBIconControllerViewDidDisappear)(self, _cmd, animated);
}

__attribute__((constructor)) static void AxsAppiconDanceInit(void) {
    Class iconViewClass = objc_getClass("SBIconView");
    MSHookMessageEx(iconViewClass, @selector(didMoveToWindow), (IMP)AxsSBIconViewDidMoveToWindow, &AxsOrigSBIconViewDidMoveToWindow);
    MSHookMessageEx(iconViewClass, @selector(willMoveToWindow:), (IMP)AxsSBIconViewWillMoveToWindow, &AxsOrigSBIconViewWillMoveToWindow);
    MSHookMessageEx(iconViewClass, @selector(layoutSubviews), (IMP)AxsSBIconViewLayoutSubviews, &AxsOrigSBIconViewLayoutSubviews);
    MSHookMessageEx(iconViewClass, @selector(prepareForReuse), (IMP)AxsSBIconViewPrepareForReuse, &AxsOrigSBIconViewPrepareForReuse);
    Class folderViewClass = objc_getClass("SBFolderView");
    MSHookMessageEx(folderViewClass, @selector(scrollViewDidScroll:), (IMP)AxsSBFolderViewScrollViewDidScroll, &AxsOrigSBFolderViewScrollViewDidScroll);
    MSHookMessageEx(folderViewClass, @selector(scrollViewDidEndDecelerating:), (IMP)AxsSBFolderViewScrollViewDidEndDecelerating, &AxsOrigSBFolderViewScrollViewDidEndDecelerating);
    MSHookMessageEx(folderViewClass, @selector(scrollViewDidEndDragging:willDecelerate:), (IMP)AxsSBFolderViewScrollViewDidEndDragging, &AxsOrigSBFolderViewScrollViewDidEndDragging);
    MSHookMessageEx(folderViewClass, @selector(scrollViewDidEndScrollingAnimation:), (IMP)AxsSBFolderViewScrollViewDidEndScrollingAnimation, &AxsOrigSBFolderViewScrollViewDidEndScrollingAnimation);
    MSHookMessageEx(objc_getClass("SBHomeScreenWindow"), @selector(motionEnded:withEvent:), (IMP)AxsSBHomeScreenWindowMotionEnded, &AxsOrigSBHomeScreenWindowMotionEnded);
    MSHookMessageEx(objc_getClass("SBLockScreenManager"), @selector(lockUIFromSource:withOptions:completion:), (IMP)AxsSBLockScreenManagerLockUI, &AxsOrigSBLockScreenManagerLockUI);
    if (objc_getClass("SBRootFolderView")) {
        MSHookMessageEx(objc_getClass("SBRootFolderView"), @selector(updateVisibleColumnRangeWithTotalLists:iconVisibilityHandling:), (IMP)AxsSBRootFolderViewUpdateVisibleColumnRange, &AxsOrigSBRootFolderViewUpdateVisibleColumnRange);
    }
    if (@available(iOS 17.0, *)) {
        if (objc_getClass("SBHomeScreenViewController")) {
            MSHookMessageEx(objc_getClass("SBHomeScreenViewController"), @selector(viewDidAppear:), (IMP)AxsSBHomeScreenViewControllerViewDidAppear, &AxsOrigSBHomeScreenViewControllerViewDidAppear);
            MSHookMessageEx(objc_getClass("SBHomeScreenViewController"), @selector(viewDidDisappear:), (IMP)AxsSBHomeScreenViewControllerViewDidDisappear, &AxsOrigSBHomeScreenViewControllerViewDidDisappear);
        }
    } else {
        MSHookMessageEx(objc_getClass("SBIconController"), @selector(viewDidAppear:), (IMP)AxsSBIconControllerViewDidAppear, &AxsOrigSBIconControllerViewDidAppear);
        MSHookMessageEx(objc_getClass("SBIconController"), @selector(viewDidDisappear:), (IMP)AxsSBIconControllerViewDidDisappear, &AxsOrigSBIconControllerViewDidDisappear);
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [AxsAppiconDanceConfig axs_appicondance_shared];
        [[AxsAppiconDanceQueue axs_appicondance_shared] axs_appicondance_refreshConfiguration];
    });
}
