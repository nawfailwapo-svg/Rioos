import os
b64 = os.environ.get('LOGO', '')
p = 'src/FFPanel.m'
s = open(p).read()
code = ('    NSData *ld = [[NSData alloc] initWithBase64EncodedString:@"' + b64 + '" options:0];\n'
        '    UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage imageWithData:ld]];\n'
        '    iv.frame = CGRectInset(self.ball.bounds, 9, 9);\n'
        '    iv.contentMode = UIViewContentModeScaleAspectFit;\n'
        '    [self.ball addSubview:iv];\n')
s = s.replace('    [self.ball addSubview:l];', '    [self.ball addSubview:l];\n' + code, 1)
s = s.replace('NOT NOT NORMAL', 'NOT NORMAL')
open(p, 'w').write(s)
print('logo patched', len(b64))
