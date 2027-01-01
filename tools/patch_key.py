p = 'src/load/load.mm'
s = open(p, encoding='utf-8').read()
if 'YkzGate' in s:
    print('already patched')
    raise SystemExit(0)

block = r'''
#import <CommonCrypto/CommonHMAC.h>
#include <time.h>
#include <string.h>
static int gYkzState = 0;
static BOOL gYkzShown = NO;
static BOOL YkzKeyValid(NSString *key) {
    if (!key || key.length == 0) return NO;
    char hex[18]; int n = 0;
    for (NSUInteger i = 0; i < key.length && n < 18; i++) {
        unichar c = [key characterAtIndex:i];
        if (c == '-' || c == ' ') continue;
        if (c >= 'a' && c <= 'z') c -= 32;
        if (!((c >= '0' && c <= '9') || (c >= 'A' && c <= 'F'))) return NO;
        hex[n++] = (char)c;
    }
    if (n != 18) return NO;
    uint8_t buf[9];
    for (int i = 0; i < 18; i++) {
        int v = (hex[i] <= '9') ? (hex[i] - '0') : (hex[i] - 'A' + 10);
        if (i % 2 == 0) buf[i / 2] = (uint8_t)(v << 4);
        else buf[i / 2] |= (uint8_t)v;
    }
    uint8_t mac[CC_SHA256_DIGEST_LENGTH];
    const char *sec = "7933cd753324b080713d2d82c2799da3";
    CCHmac(kCCHmacAlgSHA256, sec, strlen(sec), buf, 4, mac);
    if (memcmp(mac, buf + 4, 5) != 0) return NO;
    long expDay = ((long)buf[0] << 8) | (long)buf[1];
    time_t now = time(NULL);
    long today = (long)((now - 1767225600) / 86400);
    if (today > expDay) return NO;
    return YES;
}
static void YkzCheckBan(NSString *key, void (^cb)(BOOL)) {
    NSURL *u = [NSURL URLWithString:@"https://nawfailwapo-svg.github.io/Rioos/banned.json"];
    [[NSURLSession sharedSession] dataTaskWithURL:u completionHandler:^(NSData *d, NSURLResponse *r, NSError *e){
        BOOL banned = NO;
        if (d) {
            id a = [NSJSONSerialization JSONObjectWithData:d options:0 error:nil];
            if ([a isKindOfClass:[NSArray class]]) {
                for (id x in (NSArray *)a) if ([x isKindOfClass:[NSString class]] && [x isEqualToString:key]) { banned = YES; break; }
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{ cb(banned); });
    }];
}
static void YkzShowKeyAlert(void);
static void YkzPromptOnce(void) {
    if (gYkzShown) return;
    gYkzShown = YES;
    YkzShowKeyAlert();
}
static void YkzShowKeyAlert(void) {
    UIWindow *win = nil;
    for (UIWindow *w in [UIApplication sharedApplication].windows) { if (w.isKeyWindow) { win = w; break; } }
    UIViewController *vc = win.rootViewController;
    if (!vc) return;
    UIViewController *top = vc;
    while (top.presentedViewController) top = top.presentedViewController;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"YKZ RIFI" message:@"دخل الكي ديالك" preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf){
        tf.placeholder = @"XXXX-XXXX-XXXX-XXXX-XX";
        tf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"تحقق" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a){
        NSString *k = ac.textFields.firstObject.text;
        if (YkzKeyValid(k)) {
            [[NSUserDefaults standardUserDefaults] setObject:k forKey:@"ykz_key"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            YkzCheckBan(k, ^(BOOL banned){
                if (banned) {
                    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"ykz_key"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    gYkzState = 0;
                    gYkzShown = NO;
                    YkzPromptOnce();
                } else {
                    gYkzState = 2;
                }
            });
        } else {
            gYkzShown = NO;
            YkzPromptOnce();
        }
    }]];
    [top presentViewController:ac animated:YES completion:nil];
}
static BOOL YkzGate(void) {
    if (gYkzState == 2) return YES;
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:@"ykz_key"];
    if (!YkzKeyValid(saved)) { YkzPromptOnce(); return NO; }
    if (gYkzState == 0) {
        gYkzState = 1;
        YkzCheckBan(saved, ^(BOOL banned){
            if (banned) {
                [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"ykz_key"];
                gYkzState = 0;
                gYkzShown = NO;
                YkzPromptOnce();
            } else {
                gYkzState = 2;
            }
        });
    }
    return NO;
}
'''

marker = '#include "../PanelIdentity.h"'
s = s.replace(marker, marker + block, 1)

old = '    if (!window) return;\n    PanelVerifyIdentity();'
new = '    if (!window) return;\n    if (!YkzGate()) return;\n    PanelVerifyIdentity();'
if old in s:
    s = s.replace(old, new, 1)
    print('gate inserted')
else:
    print('gate anchor not found')

open(p, 'w', encoding='utf-8').write(s)
print('key patch done')
