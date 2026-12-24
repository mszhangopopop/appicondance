#import <Preferences/PSListController.h>

@class PSSpecifier;

@interface AxsAppiconDanceRootListController : PSListController

- (NSArray *)specifiers;
- (void)axs_appicondance_addButton:(NSString *)title action:(SEL)action to:(NSMutableArray *)specifiers;
- (id)readPreferenceValue:(PSSpecifier *)specifier;
- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier;
- (void)axs_appicondance_openPageSettings:(PSSpecifier *)specifier;
- (void)axs_appicondance_openURL:(NSURL *)url fallback:(NSURL *)fallback;
- (void)axs_appicondance_openRepository:(PSSpecifier *)specifier;
- (void)axs_appicondance_openTelegram:(PSSpecifier *)specifier;

@end
