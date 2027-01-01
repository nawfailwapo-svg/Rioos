import hashlib, re
p = 'src/PanelIdentity.cpp'
TI = 'YKZ RIFI'
CH = 'https://t.me/+mKz1ZpQZQjJiMmRk'
s = open(p, encoding='utf-8').read()
s = re.sub(r'kTitle\[\] __attribute__\(\(used\)\)=\"[^\"]*\"', 'kTitle[] __attribute__((used))=\"' + TI + '\"', s)
s = re.sub(r'kChannel\[\] __attribute__\(\(used\)\)=\"[^\"]*\"', 'kChannel[] __attribute__((used))=\"' + CH + '\"', s)
arr = '{' + ','.join('0x%02x' % b for b in hashlib.sha256(TI.encode() + b'\x00' + CH.encode() + b'\x00').digest()) + '}'
s = re.sub(r'kSeal\[32\]=\{[^}]*\}', 'kSeal[32]=' + arr, s)
open(p, 'w', encoding='utf-8').write(s)
print('identity patched')
