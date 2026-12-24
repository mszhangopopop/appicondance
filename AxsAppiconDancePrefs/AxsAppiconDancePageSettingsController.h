#import <UIKit/UIKit.h>

@interface AxsAppiconDancePageSettingsController : UITableViewController

@property (nonatomic, strong) NSMutableDictionary *settings;

- (NSArray *)axs_appicondance_effectCatalog;
- (NSArray *)axs_appicondance_effects;
- (NSDictionary *)axs_appicondance_formulas;
- (BOOL)axs_appicondance_save:(NSMutableDictionary *)settings;
- (void)axs_appicondance_switchChanged:(UISwitch *)sender;
- (void)axs_appicondance_saveFormula;

@end
