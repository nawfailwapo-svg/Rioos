import io

p = 'app/main.m'
s = open(p, encoding='utf-8').read()

old = '''- (void)check {
    NSString *k = self.field.text;
    if (YkzKeyValid(k, NULL)) {
        [[NSUserDefaults standardUserDefaults] setObject:k forKey:@"ykz_key"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        YkzSetRoot([[YkzTabController alloc] init]);
    } else {
        self.msg.text = @"Ø§Ù„ÙƒÙŠ ØºØ§Ù„Ø· ÙˆÙ„Ø§ Ù…Ù†ØªÙ‡ÙŠ";
    }
}'''

new = '''- (void)check {
    NSString *k = self.field.text;
    if (!YkzKeyValid(k, NULL)) { self.msg.text = @"Ø§Ù„ÙƒÙŠ ØºØ§Ù„Ø· ÙˆÙ„Ø§ Ù…Ù†ØªÙ‡ÙŠ"; return; }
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
            if (banned) { weakSelf.msg.text = @"Ø§Ù„ÙƒÙŠ Ù…Ø­Ø¨ÙˆØ³"; return; }
            [[NSUserDefaults standardUserDefaults] setObject:k forKey:@"ykz_key"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            YkzSetRoot([[YkzTabController alloc] init]);
        });
    }] resume];
}'''

if old not in s:
    print('pattern not found, leaving as is')
    raise SystemExit(0)

s = s.replace(old, new)
open(p, 'w', encoding='utf-8').write(s)
print('patched check()')
