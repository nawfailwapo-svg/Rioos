#import <UIKit/UIKit.h>

static void YkzTestShowAlert(void) {
    UIWindow *win = nil;
    for (UIWindow *w in [UIApplication sharedApplication].windows) { if (w.isKeyWindow) { win = w; break; } }
    UIViewController *vc = win.rootViewController;
    if (!vc) return;
    UIViewController *top = vc;
    while (top.presentedViewController) top = top.presentedViewController;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Ykz Test" message:@"Dylib khedma!" preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [top presentViewController:ac animated:YES completion:nil];
}

__attribute__((constructor)) static void YkzTestInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        YkzTestShowAlert();
    });
}
