import hashlib, re
p = 'src/PanelIdentity.cpp'
s = open(p, encoding='utf-8').read()
s = re.sub(r'kTitle\[\] __attribute__\(\(used\)\)=\"[^\"]*\"', 'kTitle[] __attribute__((used))=\"YKZ\"', s)
s = re.sub(r'kChannel\[\] __attribute__\(\(used\)\)=\"[^\"]*\"', 'kChannel[] __attribute__((used))=\"https://t.me/appelmod\"', s)
arr = '{' + ','.join('0x%02x' % b for b in hashlib.sha256(b'YKZ\x00https://t.me/appelmod\x00').digest()) + '}'
s = re.sub(r'kSeal\[32\]=\{[^}]*\}', 'kSeal[32]=' + arr, s)
open(p, 'w', encoding='utf-8').write(s)
print('identity patched')
