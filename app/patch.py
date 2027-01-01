p = 'app/main.m'
s = open(p, encoding='utf-8').read()

old = '''- (void)check {
    NSString *k = self.field.text;
    if (YkzKeyValid(k, NULL)) {
        [[NSUserDefaults standardUserDefaults] setObject:k forKey:@"ykz_key"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        YkzSetRoot([[YkzTabController alloc] init]);
    } else {
        self.msg.text = @"الكي غالط ولا منتهي";
    }
}'''

new = '''- (void)check {
    NSString *k = self.field.text;
    if (!YkzKeyValid(k, NULL)) { self.msg.text = @"الكي غالط ولا منتهي"; return; }
    __weak typeof(self) weakSelf = self;
    NSURL *u = [NSURL URLWithString:@"https://nawfailwapo-svg.github.io/Rioos/banned.json"];
    [[[NSURLSession sharedSession] dataTaskWithURL:u completionHandler:^(NSData *d, NSURLResponse *r, NSError *e){
        BOOL banned = NO;
        if (d) {
            id a = [NSJSONSerialization JSONObjectWithData:d options:0 error:nil];
            if ([a isKindOfClass:[NSArray class]]) {
                for (id x in (NSArray *)a) if ([x isKindOfClass:[NSString class]] && [x isEqualToString:k]) banned = YES;
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (banned) { weakSelf.msg.text = @"الكي محبوس"; return; }
            [[NSUserDefaults standardUserDefaults] setObject:k forKey:@"ykz_key"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            YkzSetRoot([[YkzTabController alloc] init]);
        });
    }] resume];
}'''

if old in s:
    s = s.replace(old, new)
    print('patched check()')
else:
    print('check() pattern not found')

kb = 'UIButton *b1 = YkzButton(@"صفحة المفاتيح (keygen)", [UIColor colorWithRed:0.18 green:0.42 blue:1.0 alpha:1.0], self, @selector(openKeygen));'
kb2 = 'UIButton *b1 = YkzButton(@"قناة Telegram", [UIColor colorWithRed:0.15 green:0.55 blue:0.85 alpha:1.0], self, @selector(openTelegram));'
if kb in s:
    s = s.replace(kb, kb2)

b2def = '    UIButton *b2 = YkzButton(@"قناة Telegram", [UIColor colorWithRed:0.15 green:0.55 blue:0.85 alpha:1.0], self, @selector(openTelegram));\n'
if b2def in s:
    s = s.replace(b2def, '')

if '    [self.view addSubview:b2];\n' in s:
    s = s.replace('    [self.view addSubview:b2];\n', '')

b2c = '''        [b2.leadingAnchor constraintEqualToAnchor:b1.leadingAnchor],
        [b2.trailingAnchor constraintEqualToAnchor:b1.trailingAnchor],
        [b2.topAnchor constraintEqualToAnchor:b1.bottomAnchor constant:12],
        [b2.heightAnchor constraintEqualToConstant:46],
'''
if b2c in s:
    s = s.replace(b2c, '')

info = '@interface YkzInfoViewController : UIViewController\n@end\n@implementation YkzInfoViewController\n- (void)viewDidLoad {\n    [super viewDidLoad];\n    self.title = @"معلومات";\n    YkzAddBg(self.view);\n    UIDevice *dv = [UIDevice currentDevice];\n    NSString *txt = [NSString stringWithFormat:@"الإصدار: iOS %@\\nالجهاز: %@\\nالموديل: %@\\nالتطبيق: Appel Mod 1.0", dv.systemVersion, dv.name, dv.model];\n    UILabel *l = YkzLabel(self.view, txt, 15, [UIColor whiteColor]);\n    UILayoutGuide *g = self.view.safeAreaLayoutGuide;\n    [NSLayoutConstraint activateConstraints:@[\n        [l.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],\n        [l.topAnchor constraintEqualToAnchor:g.topAnchor constant:24],\n        [l.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:20],\n        [l.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-20],\n    ]];\n}\n@end\n\n'
if 'YkzInfoViewController' not in s:
    s = s.replace('@implementation YkzTabController', info + '@implementation YkzTabController')
    s = s.replace('        [[SettingsViewController alloc] init],\n    ];', '        [[SettingsViewController alloc] init],\n        [[YkzInfoViewController alloc] init],\n    ];')
    s = s.replace('@"gear"];', '@"gear", @"info.circle"];')
    print('info tab added')

open(p, 'w', encoding='utf-8').write(s)
print('done')
