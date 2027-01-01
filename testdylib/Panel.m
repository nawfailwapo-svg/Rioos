#import <UIKit/UIKit.h>

static UIWindow *gWin = nil;
static UIButton *gBtn = nil;
static UIView *gPanel = nil;

@interface YkzPanelVC : UIViewController
@end

@implementation YkzPanelVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.05 green:0.06 blue:0.10 alpha:0.95];
    UILabel *t = [[UILabel alloc] init];
    t.text = @"YKZ BY CHAMALY OB66";
    t.textColor = [UIColor whiteColor];
    t.font = [UIFont boldSystemFontOfSize:16];
    t.textAlignment = NSTextAlignmentCenter;
    t.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:t];

    UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Aim", @"ESP", @"Move", @"Misc", @"Config"]];
    seg.selectedSegmentIndex = 0;
    seg.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:seg];

    UILabel *body = [[UILabel alloc] init];
    body.text = @"Aim tab";
    body.textColor = [UIColor lightGrayColor];
    body.font = [UIFont systemFontOfSize:14];
    body.textAlignment = NSTextAlignmentCenter;
    body.translatesAutoresizingMaskIntoConstraints = NO;
    body.tag = 77;
    [self.view addSubview:body];

    [NSLayoutConstraint activateConstraints:@[
        [t.topAnchor constraintEqualToAnchor:self.view.topAnchor constant:18],
        [t.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:10],
        [t.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-10],
        [seg.topAnchor constraintEqualToAnchor:t.bottomAnchor constant:14],
        [seg.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:10],
        [seg.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-10],
        [body.topAnchor constraintEqualToAnchor:seg.bottomAnchor constant:20],
        [body.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:10],
        [body.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-10],
    ]];
}
@end

@interface YkzPanelRoot : UIViewController
@property (nonatomic, strong) YkzPanelVC *panel;
@end

@implementation YkzPanelRoot
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:@"AIM" forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    b.backgroundColor = [UIColor colorWithRed:0.10 green:0.55 blue:0.35 alpha:0.9];
    b.layer.cornerRadius = 28;
    b.frame = CGRectMake(20, 80, 56, 56);
    [b addTarget:self action:@selector(tap) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:b];
    gBtn = b;
}
- (void)tap {
    if (!self.panel) {
        self.panel = [[YkzPanelVC alloc] init];
        self.panel.view.frame = CGRectMake(90, 80, 260, 220);
        self.panel.view.layer.cornerRadius = 12;
        self.panel.view.clipsToBounds = YES;
        [self addChildViewController:self.panel];
        [self.view addSubview:self.panel.view];
    }
    self.panel.view.hidden = !self.panel.view.hidden;
}
@end

__attribute__((constructor)) static void YkzPanelInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        UIWindow *w = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        w.windowLevel = UIWindowLevelAlert + 1;
        w.backgroundColor = [UIColor clearColor];
        w.rootViewController = [[YkzPanelRoot alloc] init];
        w.hidden = NO;
        gWin = w;
    });
}
