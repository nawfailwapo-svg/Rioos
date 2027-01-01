#import "ui.h"
#import <QuartzCore/QuartzCore.h>

void YkzAddBg(UIView *v) {
    v.backgroundColor = [UIColor colorWithRed:0.06 green:0.08 blue:0.13 alpha:1.0];
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = v.bounds;
    g.colors = @[(id)[UIColor colorWithRed:0.05 green:0.07 blue:0.14 alpha:1].CGColor,
                 (id)[UIColor colorWithRed:0.10 green:0.14 blue:0.28 alpha:1].CGColor];
    g.startPoint = CGPointMake(0, 0);
    g.endPoint = CGPointMake(1, 1);
    g.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [v.layer insertSublayer:g atIndex:0];

    CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:@"colors"];
    a.fromValue = g.colors;
    a.toValue = @[(id)[UIColor colorWithRed:0.12 green:0.16 blue:0.32 alpha:1].CGColor,
                  (id)[UIColor colorWithRed:0.04 green:0.06 blue:0.12 alpha:1].CGColor];
    a.duration = 3.0;
    a.autoreverses = YES;
    a.repeatCount = HUGE_VAL;
    [g addAnimation:a forKey:@"bgshift"];
}
