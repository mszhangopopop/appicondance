#import "AxsAppiconDancePageSettingsController.h"

static NSDictionary *AxsAppiconDanceReadPreferences(void) {
    NSString *path = @"/var/mobile/Library/Preferences/com.axs.appicondance.plist";
    NSDictionary *preferences = nil;
    if (path.length > 0) {
        preferences = [NSDictionary dictionaryWithContentsOfFile:path];
    }
    if (![preferences isKindOfClass:[NSDictionary class]]) {
        NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.axs.appicondance"];
        preferences = [defaults persistentDomainForName:@"com.axs.appicondance"] ?: @{};
    }
    return preferences;
}

static BOOL AxsAppiconDanceWritePreference(NSString *key, id value, NSError **error) {
    NSString *path = @"/var/mobile/Library/Preferences/com.axs.appicondance.plist";
    if (key.length == 0 || path.length == 0) {
        if (error) {
            *error = [NSError errorWithDomain:@"com.axs.appicondance" code:1 userInfo:@{NSLocalizedDescriptionKey: @"Invalid preference path or key"}];
        }
        return NO;
    }

    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSMutableDictionary *preferences;
    if (![fileManager fileExistsAtPath:path]) {
        preferences = [AxsAppiconDanceReadPreferences() mutableCopy];
    } else {
        NSData *data = [NSData dataWithContentsOfFile:path options:0 error:error];
        id plist = data ? [NSPropertyListSerialization propertyListWithData:data options:NSPropertyListMutableContainers format:NULL error:error] : nil;
        if (![plist isKindOfClass:[NSDictionary class]]) {
            if (error && !*error) {
                *error = [NSError errorWithDomain:@"com.axs.appicondance" code:2 userInfo:@{NSLocalizedDescriptionKey: @"Preferences are not a dictionary"}];
            }
            return NO;
        }
        preferences = [plist mutableCopy];
    }

    if (value) {
        preferences[key] = value;
    } else {
        [preferences removeObjectForKey:key];
    }

    if (![fileManager createDirectoryAtPath:[path stringByDeletingLastPathComponent]
                withIntermediateDirectories:YES
                                 attributes:nil
                                      error:error]) {
        return NO;
    }
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:preferences
                                                               format:NSPropertyListBinaryFormat_v1_0
                                                              options:0
                                                                error:error];
    if (!data || ![data writeToFile:path options:NSDataWritingAtomic error:error]) {
        return NO;
    }

    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.axs.appicondance"];
    [defaults setPersistentDomain:preferences forName:@"com.axs.appicondance"];
    [defaults synchronize];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         CFSTR("com.axs.appicondance.preferences-changed"),
                                         NULL, NULL, true);
    return YES;
}

@implementation AxsAppiconDancePageSettingsController

- (instancetype)init {
    self = [super initWithStyle:UITableViewStyleGrouped];
    if (self) {
        self.title = @"翻页动画";
    }
    return self;
}

- (NSArray *)axs_appicondance_effectCatalog {
    return @[
        @[@"横向蚂蚁线", @"horizontalAntLines"],
        @[@"纵向蚂蚁线", @"verticalAntLines"],
        @[@"横向卡片", @"cardHorizontal"],
        @[@"纵向卡片", @"cardVertical"],
        @[@"棋盘散开", @"scatter"],
        @[@"咬合", @"chomp"],
        @[@"立方体内侧", @"cubeInside"],
        @[@"立方体外侧", @"cubeOutside"],
        @[@"双螺旋", @"doubleHelix"],
        @[@"铰链", @"hinge"],
        @[@"超空间", @"hyperspace"],
        @[@"图标聚集", @"iconCollection"],
        @[@"页面翻转", @"pageFlip"],
        @[@"页面扭转", @"pageTwist"],
        @[@"螺旋", @"psychospiral"],
        @[@"旋转", @"spin"],
        @[@"吸入", @"suck"],
        @[@"漩涡", @"vortex"],
        @[@"车轮", @"wheel"],
    ];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    id pageEffects = AxsAppiconDanceReadPreferences()[@"pageEffects"];
    self.settings = [pageEffects isKindOfClass:[NSDictionary class]] ? [pageEffects mutableCopy] : [NSMutableDictionary dictionary];
    [self.tableView reloadData];
}

- (NSArray *)axs_appicondance_effects {
    id effects = self.settings[@"effects"];
    if (![effects isKindOfClass:[NSArray class]]) {
        return @[@"cubeInside"];
    }
    NSMutableSet *keys = [NSMutableSet set];
    for (NSArray *effect in [self axs_appicondance_effectCatalog]) {
        [keys addObject:effect[1]];
    }
    NSPredicate *predicate = [NSPredicate predicateWithBlock:^BOOL(id object, NSDictionary *bindings) {
        return [object isKindOfClass:[NSString class]] && [keys containsObject:object];
    }];
    return [effects filteredArrayUsingPredicate:predicate];
}

- (NSDictionary *)axs_appicondance_formulas {
    id formulas = self.settings[@"formulas"];
    return [formulas isKindOfClass:[NSDictionary class]] ? formulas : @{};
}

- (BOOL)axs_appicondance_save:(NSMutableDictionary *)settings {
    NSError *error = nil;
    BOOL saved = AxsAppiconDanceWritePreference(@"pageEffects", settings, &error);
    if (saved) {
        self.settings = settings;
    } else {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"设置未保存"
                                                                         message:error.localizedDescription ?: @"请检查配置文件路径和写入权限。"
                                                                  preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    }
    [self.tableView reloadData];
    return saved;
}

- (void)axs_appicondance_switchChanged:(UISwitch *)sender {
    NSMutableDictionary *settings = [self.settings mutableCopy];
    settings[sender.tag == 0 ? @"enabled" : @"random"] = @(sender.isOn);
    [self axs_appicondance_save:settings];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? 4 : [self axs_appicondance_effectCatalog].count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return @[@"翻页设置", @"动画效果"][section];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"pageEffect"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"pageEffect"];
    }
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.detailTextLabel.text = nil;
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;

    if (indexPath.section == 0) {
        if (indexPath.row < 2) {
            cell.textLabel.text = indexPath.row == 0 ? @"启用翻页动画" : @"随机选择效果";
            UISwitch *toggle = [UISwitch new];
            toggle.tag = indexPath.row;
            toggle.on = [self.settings[indexPath.row == 0 ? @"enabled" : @"random"] boolValue];
            [toggle addTarget:self action:@selector(axs_appicondance_switchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = toggle;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        } else {
            cell.textLabel.text = indexPath.row == 2 ? @"清空已选效果" : @"保存当前组合";
        }
    } else {
        NSArray *effect = [self axs_appicondance_effectCatalog][indexPath.row];
        cell.textLabel.text = effect[0];
        NSUInteger index = [[self axs_appicondance_effects] indexOfObject:effect[1]];
        if (index != NSNotFound) {
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)(index + 1)];
            cell.accessoryType = UITableViewCellAccessoryCheckmark;
        }
    }
    return cell;
}

- (void)axs_appicondance_saveFormula {
    if ([self axs_appicondance_effects].count == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"请先选择效果"
                                                                         message:nil
                                                                  preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"保存组合方案"
                                                                     message:@"输入名称；同名方案会被替换。"
                                                              preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"方案名称";
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"保存" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *name = [alert.textFields.firstObject.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (name.length == 0) {
            [self axs_appicondance_saveFormula];
            return;
        }
        NSMutableDictionary *settings = [self.settings mutableCopy];
        NSMutableDictionary *formulas = [[self axs_appicondance_formulas] mutableCopy];
        formulas[name] = [self axs_appicondance_effects];
        settings[@"formulas"] = formulas;
        settings[@"selectedFormula"] = name;
        [self axs_appicondance_save:settings];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0 && indexPath.row < 2) {
        return;
    }
    if (indexPath.section == 0 && indexPath.row == 3) {
        [self axs_appicondance_saveFormula];
        return;
    }

    NSMutableDictionary *settings = [self.settings mutableCopy];
    NSMutableArray *effects = [[self axs_appicondance_effects] mutableCopy];
    if (indexPath.section == 0) {
        [effects removeAllObjects];
    } else {
        NSString *key = [self axs_appicondance_effectCatalog][indexPath.row][1];
        if ([effects containsObject:key]) {
            [effects removeObject:key];
        } else {
            [effects addObject:key];
        }
    }
    settings[@"effects"] = effects;
    [settings removeObjectForKey:@"selectedFormula"];
    [self axs_appicondance_save:settings];
}

@end
