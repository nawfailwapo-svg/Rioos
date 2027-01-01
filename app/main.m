#import <UIKit/UIKit.h>
#import <CommonCrypto/CommonHMAC.h>
#include <time.h>
#include <string.h>

static const char *YKZ_SECRET = "7933cd753324b080713d2d82c2799da3";
static const time_t YKZ_EPOCH = 1767225600;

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

static void YkzOpen(NSString *url) {
    NSURL *u = [NSURL URLWithString:url];
    if (u) [[UIApplication sharedApplication] openURL:u options:@{} completionHandler:nil];
}

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@interface YkzTabController : UITabBarController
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

static UILabel *YkzLabel(UIView *inView, NSString *text, CGFloat size, UIColor *color) {
    UILabel *l = [[UILabel alloc] init];
    l.text = text;
    l.textColor = color;
    l.font = [UIFont systemFontOfSize:size];
    l.numberOfLines = 0;
    l.textAlignment = NSTextAlignmentCenter;
    l.translatesAutoresizingMaskIntoConstraints = NO;
    [inView addSubview:l];
    return l;
}

@interface LoginViewController : UIViewController <UITextFieldDelegate>
@property (nonatomic, strong) UITextField *field;
@property (nonatomic, strong) UILabel *msg;
@end

@implementation LoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];

    UILabel *title = YkzLabel(self.view, @"Ykz", 36, [UIColor whiteColor]);
    title.font = [UIFont boldSystemFontOfSize:36];
    UILabel *sub = YkzLabel(self.view, @"دخل الكي ديالك", 16, [UIColor colorWithWhite:0.75 alpha:1]);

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

    UILabel *msg = YkzLabel(self.view, @"", 14, [UIColor colorWithRed:1 green:0.4 blue:0.4 alpha:1]);
    self.msg = msg;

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
        YkzSetRoot([[YkzTabController alloc] init]);
    } else {
        self.msg.text = @"الكي غالط ولا منتهي";
    }
}
@end

@interface HomeViewController : UIViewController
@end
@implementation HomeViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"الرئيسية";
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];

    NSString *k = [[NSUserDefaults standardUserDefaults] stringForKey:@"ykz_key"];
    long expDay = 0;
    YkzKeyValid(k, &expDay);

    UILabel *info = YkzLabel(self.view, [NSString stringWithFormat:@"الكي: %@\nصالح حتى: %@", k ?: @"-", YkzExpiryString(expDay)], 14, [UIColor colorWithWhite:0.8 alpha:1]);
    UIButton *b1 = YkzButton(@"صفحة المفاتيح (keygen)", [UIColor colorWithRed:0.18 green:0.42 blue:1.0 alpha:1.0], self, @selector(openKeygen));
    UIButton *b2 = YkzButton(@"قناة Telegram", [UIColor colorWithRed:0.15 green:0.55 blue:0.85 alpha:1.0], self, @selector(openTelegram));
    [self.view addSubview:b1];
    [self.view addSubview:b2];

    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [info.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [info.topAnchor constraintEqualToAnchor:g.topAnchor constant:30],
        [info.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:20],
        [b1.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:24],
        [b1.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-24],
        [b1.topAnchor constraintEqualToAnchor:info.bottomAnchor constant:30],
        [b1.heightAnchor constraintEqualToConstant:46],
        [b2.leadingAnchor constraintEqualToAnchor:b1.leadingAnchor],
        [b2.trailingAnchor constraintEqualToAnchor:b1.trailingAnchor],
        [b2.topAnchor constraintEqualToAnchor:b1.bottomAnchor constant:12],
        [b2.heightAnchor constraintEqualToConstant:46],
    ]];
}
- (void)openKeygen { YkzOpen(@"https://nawfailwapo-svg.github.io/Rioos/keygen.html"); }
- (void)openTelegram { YkzOpen(@"https://t.me/appelmod"); }
@end

@interface InstallViewController : UIViewController
@end
@implementation InstallViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"تركيب";
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];
    UILabel *t = YkzLabel(self.view, @"كيفاش تركّب Ykz:\n\n1) فـ ESign: Import ثم دخل Free Fire IPA\n2) Inject ثم زيد Ykz.dylib\n3) Sign ثم Sign with Apple ID\n4) Install\n5) حل اللعبة و دخل الكي", 15, [UIColor whiteColor]);
    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [t.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [t.topAnchor constraintEqualToAnchor:g.topAnchor constant:24],
        [t.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:20],
        [t.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-20],
    ]];
}
@end

@interface DNSViewController : UIViewController
@end
@implementation DNSViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"DNS";
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];
    UILabel *t = YkzLabel(self.view, @"DNS ماشي مضموط فـ الـapp\n\nتقدر تبدلو من: Settings ثم Wi-Fi ثم Configure DNS (Manual)", 15, [UIColor whiteColor]);
    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [t.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [t.topAnchor constraintEqualToAnchor:g.topAnchor constant:24],
        [t.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:20],
        [t.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-20],
    ]];
}
@end

@interface LogViewController : UIViewController
@end
@implementation LogViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"السجل";
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];
    NSString *k = [[NSUserDefaults standardUserDefaults] stringForKey:@"ykz_key"];
    long expDay = 0;
    YkzKeyValid(k, &expDay);
    NSString *log = [NSString stringWithFormat:@"Ykz v1.0\nالحالة: الكي صالح\nالكي: %@\nصالح حتى: %@", k ?: @"-", YkzExpiryString(expDay)];
    UILabel *t = YkzLabel(self.view, log, 14, [UIColor whiteColor]);
    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [t.centerXAnchor constraintEqualToAnchor:g.centerXAnchor],
        [t.topAnchor constraintEqualToAnchor:g.topAnchor constant:24],
        [t.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:20],
        [t.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-20],
    ]];
}
@end

@interface SettingsViewController : UIViewController
@end
@implementation SettingsViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"إعدادات";
    self.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];
    UIButton *b = YkzButton(@"خروج (حذف الكي)", [UIColor colorWithRed:0.45 green:0.13 blue:0.16 alpha:1.0], self, @selector(logout));
    [self.view addSubview:b];
    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [b.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:24],
        [b.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-24],
        [b.topAnchor constraintEqualToAnchor:g.topAnchor constant:40],
        [b.heightAnchor constraintEqualToConstant:46],
    ]];
}
- (void)logout {
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"ykz_key"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    YkzSetRoot([[LoginViewController alloc] init]);
}
@end

@implementation YkzTabController
- (void)viewDidLoad {
    [super viewDidLoad];
    NSArray *vcs = @[
        [[HomeViewController alloc] init],
        [[InstallViewController alloc] init],
        [[DNSViewController alloc] init],
        [[LogViewController alloc] init],
        [[SettingsViewController alloc] init],
    ];
    NSArray *icons = @[@"house", @"square.and.arrow.down", @"network", @"doc.text", @"gear"];
    NSMutableArray *tabs = [NSMutableArray array];
    for (int i = 0; i < vcs.count; i++) {
        UIViewController *vc = vcs[i];
        vc.tabBarItem = [[UITabBarItem alloc] initWithTitle:vc.title image:[UIImage systemImageNamed:icons[i]] tag:i];
        [tabs addObject:vc];
    }
    self.viewControllers = tabs;
    self.tabBar.tintColor = [UIColor colorWithRed:0.18 green:0.42 blue:1.0 alpha:1.0];
}
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    NSString *k = [[NSUserDefaults standardUserDefaults] stringForKey:@"ykz_key"];
    if (YkzKeyValid(k, NULL)) {
        self.window.rootViewController = [[YkzTabController alloc] init];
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
