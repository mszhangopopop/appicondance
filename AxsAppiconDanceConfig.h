#import <Foundation/Foundation.h>

@interface AxsAppiconDanceConfig : NSObject

@property (copy) NSDictionary *snapshot;
@property (nonatomic, strong) dispatch_queue_t reloadQueue;

+ (instancetype)axs_appicondance_shared;
- (void)axs_appicondance_reload;
- (BOOL)axs_appicondance_boolForKey:(NSString *)key;
- (NSDictionary *)axs_appicondance_pageSettings;
- (BOOL)axs_appicondance_isEnabled;
- (BOOL)axs_appicondance_isQueueEnabled;
- (BOOL)axs_appicondance_isBasketballEnabled;
- (BOOL)axs_appicondance_isChristmasEnabled;

@end
