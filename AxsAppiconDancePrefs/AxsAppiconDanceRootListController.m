#import "AxsAppiconDanceRootListController.h"
#import "AxsAppiconDancePageSettingsController.h"
#import <Preferences/PSSpecifier.h>
#import <UIKit/UIKit.h>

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

@implementation AxsAppiconDanceRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [[self loadSpecifiersFromPlistName:@"AxsAppiconDanceRoot" target:self] mutableCopy];
        [self axs_appicondance_addButton:@"翻页动画设置" action:@selector(axs_appicondance_openPageSettings:) to:_specifiers];
        PSSpecifier *about = [PSSpecifier preferenceSpecifierNamed:@"关于我们"
                                                           target:self
                                                              set:NULL
                                                              get:NULL
                                                           detail:Nil
                                                             cell:PSGroupCell
                                                             edit:Nil];
        [_specifiers addObject:about];
        [self axs_appicondance_addButton:@"Sileo 越狱源" action:@selector(axs_appicondance_openRepository:) to:_specifiers];
        [self axs_appicondance_addButton:@"TG分享频道" action:@selector(axs_appicondance_openTelegram:) to:_specifiers];
    }
    return _specifiers;
}

- (void)axs_appicondance_addButton:(NSString *)title action:(SEL)action to:(NSMutableArray *)specifiers {
    PSSpecifier *specifier = [PSSpecifier preferenceSpecifierNamed:title
                                                           target:self
                                                              set:NULL
                                                              get:NULL
                                                           detail:Nil
                                                             cell:PSButtonCell
                                                             edit:Nil];
    [specifier setButtonAction:action];
    [specifiers addObject:specifier];
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (key.length == 0) {
        return nil;
    }
    return AxsAppiconDanceReadPreferences()[key] ?: [specifier propertyForKey:@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (key.length == 0) {
        return;
    }
    NSError *error = nil;
    if (!AxsAppiconDanceWritePreference(key, value, &error)) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"设置未保存"
                                                                         message:error.localizedDescription ?: @"请检查配置文件路径和写入权限。"
                                                                  preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        [self reloadSpecifiers];
    }
}

- (void)axs_appicondance_openPageSettings:(PSSpecifier *)specifier {
    [self.navigationController pushViewController:[AxsAppiconDancePageSettingsController new] animated:YES];
}

- (void)axs_appicondance_openURL:(NSURL *)url fallback:(NSURL *)fallback {
    if (!url) {
        return;
    }
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL success) {
        if (success) {
            return;
        }
        if (fallback) {
            [self axs_appicondance_openURL:fallback fallback:nil];
        } else {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"无法打开链接"
                                                                             message:@"请确认已安装对应应用。"
                                                                      preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:alert animated:YES completion:nil];
        }
    }];
}

- (void)axs_appicondance_openRepository:(PSSpecifier *)specifier {
    NSString *repository = @"https://iosdumpzzz.github.io/iosdump.repo";
    NSString *encoded = [repository stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]] ?: repository;
    NSURL *url = [NSURL URLWithString:[@"sileo://source/" stringByAppendingString:encoded]];
    [self axs_appicondance_openURL:url fallback:[NSURL URLWithString:repository]];
}

- (void)axs_appicondance_openTelegram:(PSSpecifier *)specifier {
    [self axs_appicondance_openURL:[NSURL URLWithString:@"tg://resolve?domain=iosdumpzzz"]
                          fallback:[NSURL URLWithString:@"https://t.me/iosdumpzzz"]];
}

@end
