p = 'src/FFPanel.m'
s = open(p).read()

# round logo ball
s = s.replace('    [self.ball addSubview:iv];', '    [self.ball addSubview:iv];\n    iv.layer.cornerRadius = 18;\n    iv.layer.masksToBounds = YES;\n    self.ball.backgroundColor = [UIColor whiteColor];', 1)

# misc section + reset guest
add = '''    [st addArrangedSubview:[self label:@"MISC" color:FFColor(0x00E676, 1) size:10 bold:YES]];
    UIButton *rg = [UIButton buttonWithType:UIButtonTypeSystem];
    [rg setTitle:@"Reset Guest" forState:UIControlStateNormal];
    [rg addAction:[UIAction actionWithHandler:^(UIAction *a){
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Reset Guest" message:@"Reset the local guest login? Return to the login screen after." preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self.win.rootViewController presentViewController:ac animated:YES completion:nil];
    }] forControlEvents:UIControlEventTouchUpInside];
    [st addArrangedSubview:rg];

'''
if 'Reset Guest' not in s:
    s = s.replace('    [st sizeToFit];', add + '    [st sizeToFit];', 1)

open(p, 'w').write(s)
print('tabs patch done')
