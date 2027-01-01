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
    print('keygen button -> telegram')

b2def = '    UIButton *b2 = YkzButton(@"قناة Telegram", [UIColor colorWithRed:0.15 green:0.55 blue:0.85 alpha:1.0], self, @selector(openTelegram));\n'
if b2def in s:
    s = s.replace(b2def, '')
    print('removed b2')

if '    [self.view addSubview:b2];\n' in s:
    s = s.replace('    [self.view addSubview:b2];\n', '')

b2c = '''        [b2.leadingAnchor constraintEqualToAnchor:b1.leadingAnchor],
        [b2.trailingAnchor constraintEqualToAnchor:b1.trailingAnchor],
        [b2.topAnchor constraintEqualToAnchor:b1.bottomAnchor constant:12],
        [b2.heightAnchor constraintEqualToConstant:46],
'''
if b2c in s:
    s = s.replace(b2c, '')
    print('removed b2 constraints')

open(p, 'w', encoding='utf-8').write(s)
print('done')
