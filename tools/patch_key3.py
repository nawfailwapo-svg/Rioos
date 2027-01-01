p = 'src/load/load.mm'
s = open(p, encoding='utf-8').read()
if 'FF-YKZ-' in s:
    print('already')
    raise SystemExit(0)
old = 'static BOOL YkzKeyValid(NSString *key) {\n    if (!key || key.length == 0) return NO;\n    char hex[18]; int n = 0;'
new = '''static BOOL YkzKeyValid(NSString *key) {
    if (!key || key.length == 0) return NO;
    NSString *up = [key uppercaseString];
    if ([up hasPrefix:@"FF-YKZ-"]) {
        NSString *suf = [up substringFromIndex:7];
        char hx[12]; int m = 0;
        for (NSUInteger i = 0; i < suf.length && m < 12; i++) {
            unichar c = [suf characterAtIndex:i];
            if (c == '-' || c == ' ') continue;
            if (!((c >= '0' && c <= '9') || (c >= 'A' && c <= 'F'))) return NO;
            hx[m++] = (char)c;
        }
        if (m != 12) return NO;
        uint8_t b2[6];
        for (int i = 0; i < 12; i++) {
            int v = (hx[i] <= '9') ? (hx[i] - '0') : (hx[i] - 'A' + 10);
            if (i % 2 == 0) b2[i/2] = (uint8_t)(v << 4); else b2[i/2] |= (uint8_t)v;
        }
        uint8_t mac2[CC_SHA256_DIGEST_LENGTH];
        const char *sec2 = "7933cd753324b080713d2d82c2799da3";
        CCHmac(kCCHmacAlgSHA256, sec2, strlen(sec2), b2, 3, mac2);
        if (memcmp(mac2, b2 + 3, 3) != 0) return NO;
        long exp2 = ((long)b2[0] << 8) | (long)b2[1];
        long today2 = (long)((time(NULL) - 1767225600) / 86400);
        if (today2 > exp2) return NO;
        return YES;
    }
    char hex[18]; int n = 0;'''
if old in s:
    s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s)
    print('key3 ok')
else:
    print('key3 anchor not found')
