p = 'src/load/load.mm'
s = open(p, encoding='utf-8').read()
i = s.find('static BOOL YkzGate(void) {')
if i < 0:
    print('no gate')
    raise SystemExit(0)
j = s.find('\n}\n', i)
new = '''static BOOL YkzGate(void) {
    if (gYkzState == 2) return YES;
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:@"ykz_key"];
    if (!YkzKeyValid(saved)) { YkzPromptOnce(); return NO; }
    gYkzState = 2;
    YkzCheckBan(saved, ^(BOOL banned){
        if (banned) {
            [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"ykz_key"];
            gYkzState = 0;
            gYkzShown = NO;
            YkzPromptOnce();
        }
    });
    return YES;
}'''
s = s[:i] + new + s[j+2:]
open(p, 'w', encoding='utf-8').write(s)
print('gate2 ok')
