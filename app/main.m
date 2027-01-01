#import <UIKit/UIKit.h>
#import <CommonCrypto/CommonHMAC.h>
#include <time.h>
#include <string.h>

static const char *YKZ_SECRET = "7933cd753324b080713d2d82c2799da3";
static const time_t YKZ_EPOCH = 1767225600; // 2026-01-01 UTC

static BOOL YkzKeyValid(NSString *key, long *expDayOut) {
    if (!key || key.length == 0) return NO;
    char hex[18]; int n = 0;
    for (NSUInteger i = 0; i < key.length && n < 18; i++) {
        unichar c = [key characterAtIndex:i];
        if (c == '-' || c == ' ') continue;
        if (c >= 0x0660 && c <= 0x0669) c = c - 0x0660 + '0';
        if (c >= 0x06F0 && c <= 0x06F9) c = c - 0x06F0 + '0';
        if (c >= 'a' && c <= 'z') c -= 32;
        if (!((c >= '0' && c <= '9') || (c >= 'A' && c <= 'F'))) return NO;
        hex[n++] = (char)c;
    }
    if (n != 18) return NO;
    uint8_t buf[9];
    for (int i = 0; i < 18; i++) {
        int v = (hex[i] <= '9') ? (hex[i] - '0') : (hex[i] - 'A' + 10);
        if (i % 2 == 0) buf[i/2] = (uint8_t)(v << 4);
        else buf[i/2] |= (uint8_t)v;
    }
    uint8_t mac[CC_SHA256_DIGEST_LENGTH];
    CCHmac(kCCHmacAlgSHA256, YKZ_SECRET, strlen(YKZ_SECRET), buf, 4, mac);
    if (memcmp(mac, buf + 4, 5) != 0) return NO;
    long expDay = ((long)buf[0] << 8) | (long)buf[1];
    time_t now = time(NULL);
    if (now < YKZ_EPOCH) return NO;
    long today = (long)((now - YKZ_EPOCH) / 86400);
    if (today > expDay) return NO;
    if (expDayOut) *expDayOut = expDay;
    return YES;
}

static NSString *YkzExpiryString(long expDay) {
    time_t t = YKZ_EPOCH + (time_t)expDay * 86400;
    NSDate *d = [NSDate dateWithTimeIntervalSince1970:(NSTimeInterval)t];
    NSDateFormatter *f = [[NSDateFormatter alloc] init];
    f.dateFormat = @"yyyy-MM-dd";
    return [f stringFromDate:d];
}

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@interface MainViewController : UIViewController
@end

static void YkzSetRoot(UIViewController *vc) {
    AppDelegate *d = (AppDelegate *)[UIApplication sharedApplication].delegate;
    d.window.rootViewController = vc;
}

static UIButton *YkzButton(NSString *title, UIColor *bg, id target, SEL action) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.backgroundColor = bg;
    b.layer.cornerRadius = 10;
    b.translatesAutoresizingMaskIntoConstraints = NO;
    [b addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

@interface LoginViewController : UIViewController <UITextFieldDelegate>
@property (nonatomic, strong) UITextField *field;
@property (nonatomic, strong) UILabel *msg;
@end

@implementation LoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"Ykz";
    title.font = [UIFont boldSystemFontOfSize:36];
    title.textColor = [UIColor whiteColor];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:title];

    UILabel *sub = [[UILabel alloc] init];
    sub.text = @"دخل الكي ديالك";
    sub.font = [UIFont systemFontOfSize:16];
    sub.textColor = [UIColor colorWithWhite:0.75 alpha:1];
    sub.textAlignment = NSTextAlignmentCenter;
    sub.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:sub];

    UITextField *f = [[UITextField alloc] init];
    f.placeholder = @"XXXX-XXXX-XXXX-XXXX-XX";
    f.textColor = [UIColor whiteColor];
    f.backgroundColor = [UIColor colorWithRed:0.12 green:0.15 blue:0.22 alpha:1.0];
    f.layer.cornerRadius = 10;
    f.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
    f.autocorrectionType = UITextAutocorrectionTypeNo;
    f.textAlignment = NSTextAlignmentCenter;
    f.font = [UIFont monospacedSystemFontOfSize:17 weight:UIFontWeightSemibold];
    f.delegate = self;
    f.translatesAutoresizingMaskIntoConstraints = NO;
    self.field = f;
    [self.view addSubview:f];

    UIButton *btn = YkzButton(@"تحقق", [UIColor colorWithRed:0.18 green:0.42 blue:1.0 alpha:1.0], self, @selector(check));
    [self.view addSubview:btn];

    UILabel *msg = [[UILabel alloc] init];
    msg.text = @"";
    msg.textColor = [UIColor colorWithRed:1 green:0.4 blue:0.4 alpha:1];
    msg.font = [UIFont systemFontOfSize:14];
    msg.textAlignment = NSTextAlignmentCenter;
    msg.numberOfLines = 0;
    msg.translatesAutoresizingMaskIntoConstraints = NO;
    self.msg = msg;
    [self.view addSubview:msg];

    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [title.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [title.topAnchor constraintEqualToAnchor:g.topAnchor constant:70],
        [sub.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [sub.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:6],
        [f.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:24],
        [f.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-24],
        [f.topAnchor constraintEqualToAnchor:sub.bottomAnchor constant:40],
        [f.heightAnchor constraintEqualToConstant:46],
        [btn.leadingAnchor constraintEqualToAnchor:f.leadingAnchor],
        [btn.trailingAnchor constraintEqualToAnchor:f.trailingAnchor],
        [btn.topAnchor constraintEqualToAnchor:f.bottomAnchor constant:14],
        [btn.heightAnchor constraintEqualToConstant:46],
        [msg.leadingAnchor constraintEqualToAnchor:f.leadingAnchor],
        [msg.trailingAnchor constraintEqualToAnchor:f.trailingAnchor],
        [msg.topAnchor constraintEqualToAnchor:btn.bottomAnchor constant:12],
    ]];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    [self check];
    return YES;
}

- (void)check {
    NSString *k = self.field.text;
    if (YkzKeyValid(k, NULL)) {
        [[NSUserDefaults standardUserDefaults] setObject:k forKey:@"ykz_key"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        YkzSetRoot([[MainViewController alloc] init]);
    } else {
        self.msg.text = @"الكي غالط ولا منتهي";
    }
}
@end

@implementation MainViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"Ykz";
    title.font = [UIFont boldSystemFontOfSize:32];
    title.textColor = [UIColor whiteColor];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:title];

    NSString *k = [[NSUserDefaults standardUserDefaults] stringForKey:@"ykz_key"];
    long expDay = 0;
    YkzKeyValid(k, &expDay);

    UILabel *info = [[UILabel alloc] init];
    info.text = [NSString stringWithFormat:@"الكي: %@\nصالح حتى: %@", k ?: @"-", YkzExpiryString(expDay)];
    info.font = [UIFont systemFontOfSize:14];
    info.textColor = [UIColor colorWithWhite:0.8 alpha:1];
    info.textAlignment = NSTextAlignmentCenter;
    info.numberOfLines = 0;
    info.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:info];

    UIButton *b1 = YkzButton(@"صفحة المفاتيح (keygen)", [UIColor colorWithRed:0.18 green:0.42 blue:1.0 alpha:1.0], self, @selector(openKeygen));
    [self.view addSubview:b1];

    UIButton *b2 = YkzButton(@"قناة Telegram", [UIColor colorWithRed:0.15 green:0.55 blue:0.85 alpha:1.0], self, @selector(openTelegram));
    [self.view addSubview:b2];

    UIButton *b3 = YkzButton(@"خروج (حذف الكي)", [UIColor colorWithRed:0.45 green:0.13 blue:0.16 alpha:1.0], self, @selector(logout));
    [self.view addSubview:b3];

    UILabel *guide = [[UILabel alloc] init];
    guide.text = @"كيفاش تركّب الـdylib:\n1) فـ ESign: دخل Ykz.dylib ف IPA ديال Free Fire\n2) سيني التطبيق\n3) حل اللعبة و دخل الكي";
    guide.font = [UIFont systemFontOfSize:14];
    guide.textColor = [UIColor colorWithWhite:0.7 alpha:1];
    guide.numberOfLines = 0;
    guide.textAlignment = NSTextAlignmentCenter;
    guide.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:guide];

    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [title.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [title.topAnchor constraintEqualToAnchor:g.topAnchor constant:50],
        [info.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [info.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:10],
        [info.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:20],
        [b1.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:24],
        [b1.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-24],
        [b1.topAnchor constraintEqualToAnchor:info.bottomAnchor constant:30],
        [b1.heightAnchor constraintEqualToConstant:46],
        [b2.leadingAnchor constraintEqualToAnchor:b1.leadingAnchor],
        [b2.trailingAnchor constraintEqualToAnchor:b1.trailingAnchor],
        [b2.topAnchor constraintEqualToAnchor:b1.bottomAnchor constant:12],
        [b2.heightAnchor constraintEqualToConstant:46],
        [b3.leadingAnchor constraintEqualToAnchor:b1.leadingAnchor],
        [b3.trailingAnchor constraintEqualToAnchor:b1.trailingAnchor],
        [b3.topAnchor constraintEqualToAnchor:b2.bottomAnchor constant:12],
        [b3.heightAnchor constraintEqualToConstant:46],
        [guide.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:24],
        [guide.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-24],
        [guide.topAnchor constraintEqualToAnchor:b3.bottomAnchor constant:24],
    ]];
}

- (void)openKeygen {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://nawfailwapo-svg.github.io/Rioos/keygen.html"] options:@{} completionHandler:nil];
}

- (void)openTelegram {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://t.me/appelmod"] options:@{} completionHandler:nil];
}

- (void)logout {
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"ykz_key"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    YkzSetRoot([[LoginViewController alloc] init]);
}
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    NSString *k = [[NSUserDefaults standardUserDefaults] stringForKey:@"ykz_key"];
    if (YkzKeyValid(k, NULL)) {
        self.window.rootViewController = [[MainViewController alloc] init];
    } else {
        self.window.rootViewController = [[LoginViewController alloc] init];
    }
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
