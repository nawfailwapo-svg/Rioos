#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <mach/mach_time.h>

typedef struct __IOHIDEvent *IOHIDEventRef;
#define kHIDDigitizer 11
#define kHIDDisplayIntegrated (kHIDDigitizer << 16)
extern IOHIDEventRef IOHIDEventCreateDigitizerEvent(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t, uint32_t, uint32_t, float, float, float, float, float, Boolean, Boolean, uint32_t);
extern IOHIDEventRef IOHIDEventCreateDigitizerFingerEvent(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t, float, float, float, float, float, Boolean, Boolean, uint32_t);
extern void IOHIDEventAppendEvent(IOHIDEventRef, IOHIDEventRef, uint32_t);
extern void IOHIDEventSetIntegerValue(IOHIDEventRef, uint32_t, CFIndex);
@interface UIEvent (FFHID) + (UIEvent *)eventWithIOHIDEvent:(IOHIDEventRef)e; @end

static UIWindow *gWin; static UIView *gPanel; static BOOL gAimbot = NO;

static void YkzSend(IOHIDEventRef hand){ UIEvent *ev=[UIEvent eventWithIOHIDEvent:hand]; [[UIApplication sharedApplication] sendEvent:ev]; CFRelease(hand); }
static IOHIDEventRef YkzTouch(uint32_t f, CGPoint p, BOOL down){
    IOHIDEventRef finger=IOHIDEventCreateDigitizerFingerEvent(kCFAllocatorDefault, mach_absolute_time(), f, f+1, 2, p.x, p.y, 0, 1, 0, down, down, 0);
    IOHIDEventRef hand=IOHIDEventCreateDigitizerEvent(kCFAllocatorDefault, mach_absolute_time(), 3, 0, 1, 0, 0, p.x, p.y, 0, 1, 0, true, true, 0);
    IOHIDEventAppendEvent(hand, finger, 0);
    IOHIDEventSetIntegerValue(hand, kHIDDisplayIntegrated, 1);
    CFRelease(finger); return hand;
}
static void YkzHold(CGPoint p, BOOL down, uint32_t f){ YkzSend(YkzTouch(f,p,down)); }
static void YkzAt(double ms, void (^b)(void)){ dispatch_after(dispatch_time(DISPATCH_TIME_NOW,(int64_t)(ms*NSEC_PER_MSEC)), dispatch_get_main_queue(), b); }

static void YkzAim(void){
    CGRect b=gWin.bounds;
    CGPoint fire=CGPointMake(b.size.width*0.82, b.size.height*0.74);
    CGPoint c=CGPointMake(CGRectGetMidX(b), CGRectGetMidY(b));
    uint32_t f1=1000+arc4random_uniform(4000), f2=f1+5000;
    YkzHold(fire, YES, f1);
    YkzAt(30, ^{
        YkzHold(c, YES, f2);
        int steps=24;
        for(int i=1;i<=steps;i++){
            double t=(double)i/steps; double e=1.0-pow(1.0-t,2.2);
            CGPoint p=CGPointMake(c.x, c.y - 150*e);
            YkzAt(30+t*200.0, ^{ YkzHold(p, YES, f2); });
        }
        YkzAt(260, ^{ YkzHold(CGPointMake(c.x, c.y-150), NO, f2); });
    });
    YkzAt(420, ^{ YkzHold(fire, NO, f1); });
}

@interface YkzRoot : UIViewController @end
@implementation YkzRoot
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;

    UIButton *ball=[UIButton buttonWithType:UIButtonTypeCustom];
    ball.frame=CGRectMake(24, 90, 60, 60);
    ball.layer.cornerRadius=30; ball.layer.masksToBounds=YES;
    ball.backgroundColor=[UIColor whiteColor];
    NSData *ld=[[NSData alloc] initWithBase64EncodedString:@"__LOGO__" options:0];
    UIImageView *iv=[[UIImageView alloc] initWithImage:[UIImage imageWithData:ld]];
    iv.frame=CGRectMake(8,8,44,44); iv.contentMode=UIViewContentModeScaleAspectFit;
    [ball addSubview:iv];
    [ball addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:ball];

    gPanel=[[UIView alloc] initWithFrame:CGRectMake(0,0,240,180)];
    gPanel.center=CGPointMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds));
    gPanel.backgroundColor=[UIColor colorWithRed:0.04 green:0.05 blue:0.09 alpha:0.96];
    gPanel.layer.cornerRadius=18;
    gPanel.layer.borderWidth=1;
    gPanel.layer.borderColor=[UIColor colorWithRed:0.35 green:0.25 blue:0.95 alpha:1].CGColor;
    gPanel.hidden=YES;
    [self.view addSubview:gPanel];

    UILabel *t=[[UILabel alloc] initWithFrame:CGRectMake(0,14,240,24)];
    t.text=@"NOT NORMAL"; t.textColor=[UIColor whiteColor]; t.textAlignment=NSTextAlignmentCenter;
    t.font=[UIFont boldSystemFontOfSize:17];
    [gPanel addSubview:t];

    UIButton *ab=[UIButton buttonWithType:UIButtonTypeSystem];
    ab.frame=CGRectMake(20,50,200,44);
    [ab setTitle:@"AIMBOT" forState:UIControlStateNormal];
    [ab setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    ab.titleLabel.font=[UIFont boldSystemFontOfSize:15];
    ab.backgroundColor=[UIColor colorWithRed:0.35 green:0.25 blue:0.95 alpha:1];
    ab.layer.cornerRadius=12;
    [ab addTarget:self action:@selector(aimToggle) forControlEvents:UIControlEventTouchUpInside];
    [gPanel addSubview:ab];

    UIButton *rb=[UIButton buttonWithType:UIButtonTypeSystem];
    rb.frame=CGRectMake(20,108,200,44);
    [rb setTitle:@"RESET GUEST" forState:UIControlStateNormal];
    [rb setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    rb.titleLabel.font=[UIFont boldSystemFontOfSize:15];
    rb.backgroundColor=[UIColor colorWithRed:0.16 green:0.18 blue:0.28 alpha:1];
    rb.layer.cornerRadius=12;
    [rb addTarget:self action:@selector(resetGuest) forControlEvents:UIControlEventTouchUpInside];
    [gPanel addSubview:rb];
}
- (void)toggle { gPanel.hidden = !gPanel.hidden; }
- (void)aimToggle {
    gAimbot = !gAimbot;
    if (gAimbot) { for (int i=0;i<1;i++) YkzAim(); }
}
- (void)resetGuest {
    UIAlertController *ac=[UIAlertController alertControllerWithTitle:@"Reset Guest" message:@"Return to the login screen after reset." preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}
@end

__attribute__((constructor)) static void YkzPanelInit(void){
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4*NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        UIWindow *w=[[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        w.windowLevel=UIWindowLevelAlert+100; w.backgroundColor=UIColor.clearColor;
        w.rootViewController=[[YkzRoot alloc] init]; w.hidden=NO; gWin=w;
    });
}
