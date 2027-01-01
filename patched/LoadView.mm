#import <UIKit/UIKit.h>
#include "Includes.h"
#import "menuIcon.h"
#include "oxorany/oxorany_include.h"

#define timer(sec) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, sec * NSEC_PER_SEC), dispatch_get_main_queue(), ^

@interface MenuLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;
- (ImGuiDrawView*) GetImGuiView;
- (void)initTapGes;
@end

static MenuLoad *extraInfo;

#import <CommonCrypto/CommonHMAC.h>
#include <time.h>
#include <string.h>

// ==== YKZ KEY SYSTEM ====
static const char *RIOSS_SECRET = "7933cd753324b080713d2d82c2799da3";
static const time_t RIOSS_EPOCH = 1767225600; // 2026-01-01 UTC

static BOOL Rioss_KeyValid(NSString *key) {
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
    CCHmac(kCCHmacAlgSHA256, RIOSS_SECRET, strlen(RIOSS_SECRET), buf, 4, mac);
    if (memcmp(mac, buf + 4, 5) != 0) return NO;
    long expDay = ((long)buf[0] << 8) | (long)buf[1];
    time_t now = time(NULL);
    if (now < RIOSS_EPOCH) return NO;
    long today = (long)((now - RIOSS_EPOCH) / 86400);
    if (today > expDay) return NO;
    return YES;
}

static void Rioss_CheckBan(NSString *key, void (^cb)(BOOL)) {
    NSURL *u = [NSURL URLWithString:@"https://nawfailwapo-svg.github.io/Rioos/banned.json"];
    NSURLSessionDataTask *t = [[NSURLSession sharedSession] dataTaskWithURL:u completionHandler:^(NSData *d, NSURLResponse *r, NSError *e){
        BOOL banned = NO;
        if (d) {
            id a = [NSJSONSerialization JSONObjectWithData:d options:0 error:nil];
            if ([a isKindOfClass:[NSArray class]]) {
                for (id x in (NSArray *)a) {
                    if ([x isKindOfClass:[NSString class]] && [x isEqualToString:key]) { banned = YES; break; }
                }
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{ cb(banned); });
    }];
    [t resume];
}

static void Rioss_ShowKeyAlert(void) {
    UIWindow *win = nil;
    for (UIWindow *w in [UIApplication sharedApplication].windows) { if (w.isKeyWindow) { win = w; break; } }
    UIViewController *vc = win.rootViewController ?: [UIApplication sharedApplication].keyWindow.rootViewController;
    if (!vc) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ Rioss_ShowKeyAlert(); });
        return;
    }
    UIViewController *top = vc;
    while (top.presentedViewController) top = top.presentedViewController;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Ykz" message:@"دخل الكي ديالك" preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf){
        tf.placeholder = @"XXXX-XXXX-XXXX-XXXX-XX";
        tf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
        tf.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"تحقق" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a){
        NSString *k = ac.textFields.firstObject.text;
        if (Rioss_KeyValid(k)) {
            Rioss_CheckBan(k, ^(BOOL banned){
                if (banned) {
                    UIAlertController *err = [UIAlertController alertControllerWithTitle:@"Ykz" message:@"الكي محبوس" preferredStyle:UIAlertControllerStyleAlert];
                    [err addAction:[UIAlertAction actionWithTitle:@"عاود" style:UIAlertActionStyleDefault handler:^(UIAlertAction *b){ Rioss_ShowKeyAlert(); }]];
                    [top presentViewController:err animated:YES completion:nil];
                } else {
                    [[NSUserDefaults standardUserDefaults] setObject:k forKey:@"rioss_key"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    extraInfo = [MenuLoad new];
                    [extraInfo initTapGes];
                }
            });
        } else {
            UIAlertController *err = [UIAlertController alertControllerWithTitle:@"Ykz" message:@"الكي غالط ولا منتهي" preferredStyle:UIAlertControllerStyleAlert];
            [err addAction:[UIAlertAction actionWithTitle:@"عاود" style:UIAlertActionStyleDefault handler:^(UIAlertAction *b){ Rioss_ShowKeyAlert(); }]];
            [top presentViewController:err animated:YES completion:nil];
        }
    }]];
    [top presentViewController:ac animated:YES completion:nil];
}

static void Rioss_Start(void) {
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:@"rioss_key"];
    if (Rioss_KeyValid(saved)) {
        Rioss_CheckBan(saved, ^(BOOL banned){
            if (banned) {
                Rioss_ShowKeyAlert();
            } else {
                extraInfo = [MenuLoad new];
                [extraInfo initTapGes];
            }
        });
    } else {
        Rioss_ShowKeyAlert();
    }
}
// ==== END KEY SYSTEM ====

UIButton* InvisibleMenuButton;
UIButton* VisibleMenuButton;
MenuInteraction* menuTouchView;
UITextField* hideRecordTextfield;
UIView* hideRecordView;
ImVec2 menuPos, menuSize;

@interface MenuInteraction()
@end

@implementation MenuInteraction

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}

@end

@implementation MenuLoad

- (ImGuiDrawView*) GetImGuiView
{
    return _vna;
}

static void didFinishLaunching(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef info)
{
timer(2) {
            Rioss_Start();
    });
}

__attribute__((constructor)) static void initialize()
{
    CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), NULL, &didFinishLaunching, (CFStringRef)UIApplicationDidFinishLaunchingNotification, NULL, CFNotificationSuspensionBehaviorDrop);
}

-(void)initTapGes
{
    UIView* mainView = [UIApplication sharedApplication].windows[0].rootViewController.view;
    hideRecordTextfield = [[UITextField alloc] init];
    hideRecordView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height)];
    [hideRecordView setBackgroundColor:[UIColor clearColor]];
    [hideRecordView setUserInteractionEnabled:YES];
    hideRecordTextfield.secureTextEntry = true;
    [hideRecordView addSubview:hideRecordTextfield];
    CALayer *layer = hideRecordTextfield.layer;
    if ([layer.sublayers.firstObject.delegate isKindOfClass:[UIView class]]) {
        hideRecordView = (UIView *)layer.sublayers.firstObject.delegate;
    } else {
        hideRecordView = nil;
    }

    [[UIApplication sharedApplication].keyWindow addSubview:hideRecordView];

    if (!_vna) {
         ImGuiDrawView *vc = [[ImGuiDrawView alloc] init];
         _vna = vc;
    }

    [ImGuiDrawView showChange:false];
    [hideRecordView addSubview:_vna.view];

    menuTouchView = [[MenuInteraction alloc] initWithFrame:mainView.frame];
    [[UIApplication sharedApplication].windows[0].rootViewController.view addSubview:menuTouchView];

    NSData* data = [[NSData alloc] initWithBase64EncodedString:menuIcon options:0];
    UIImage* menuIconImage = [UIImage imageWithData:data];

    InvisibleMenuButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    InvisibleMenuButton.frame = CGRectMake(10, 10, 50, 50);
    InvisibleMenuButton.backgroundColor = [UIColor clearColor];
    [InvisibleMenuButton addTarget:self action:@selector(buttonDragged:withEvent:) forControlEvents:UIControlEventTouchDragInside];
    UITapGestureRecognizer *tapGestureRecognizer = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(showMenu:)];
    [InvisibleMenuButton addGestureRecognizer:tapGestureRecognizer];
    [[UIApplication sharedApplication].windows[0].rootViewController.view addSubview:InvisibleMenuButton];

    VisibleMenuButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    VisibleMenuButton.frame = CGRectMake(10, 10, 50, 50);
    VisibleMenuButton.backgroundColor = [UIColor clearColor];
    VisibleMenuButton.layer.cornerRadius = VisibleMenuButton.frame.size.width * 0.5f;
    [VisibleMenuButton setBackgroundImage:menuIconImage forState:UIControlStateNormal];
    [hideRecordView addSubview:VisibleMenuButton];

}

-(void)showMenu:(UITapGestureRecognizer *)tapGestureRecognizer {
    if(tapGestureRecognizer.state == UIGestureRecognizerStateEnded) {
        if (!Rioss_KeyValid([[NSUserDefaults standardUserDefaults] stringForKey:@"rioss_key"])) { Rioss_ShowKeyAlert(); return; }
        [ImGuiDrawView showChange:![ImGuiDrawView isMenuShowing]];
    }
}

- (void)buttonDragged:(UIButton *)button withEvent:(UIEvent *)event
{
    UITouch *touch = [[event touchesForView:button] anyObject];

    CGPoint previousLocation = [touch previousLocationInView:button];
    CGPoint location = [touch locationInView:button];
    CGFloat delta_x = location.x - previousLocation.x;
    CGFloat delta_y = location.y - previousLocation.y;

    button.center = CGPointMake(button.center.x + delta_x, button.center.y + delta_y);

    VisibleMenuButton.center = button.center;
    VisibleMenuButton.frame = button.frame;

}

@end
