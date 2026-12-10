"""Check translation coverage and common inline UI literals; heuristic, not a Dart AST lint."""
import json,re,sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
locales=['en','de','es','fr','pt']; arbs={l:json.loads((root/f'lib/l10n/arb/app_{l}.arb').read_text(encoding='utf-8')) for l in locales}
keys={k for k in arbs['en'] if not k.startswith('@')}; errors=[]
for l,a in arbs.items():
    actual={k for k in a if not k.startswith('@')}
    if actual!=keys:errors.append(f'{l}: missing {keys-actual}; extra {actual-keys}')
    for k in keys & actual:
        if not isinstance(a[k],str) or not a[k].strip():errors.append(f'{l}: empty {k}')
# Exclude generated files, comments, test fixtures, non-UI constants, and dynamic interpolations.
pat=re.compile(r'''(?:\b(?:Text|SelectableText)\s*\(\s*|\b(?:labelText|hintText|tooltip|semanticLabel|message)\s*:\s*)(['"])(.*?)\1''',re.S)
for p in (root/'lib').rglob('*.dart'):
    if p.name.startswith('app_localizations') or p.name.endswith(('.g.dart','.freezed.dart')):continue
    s=re.sub(r'(?m)^\s*//[^\n]*','',p.read_text(encoding='utf-8'))
    for m in pat.finditer(s):
        val=m.group(2)
        if '$' not in val and re.search(r'[A-Za-z]',val):errors.append(f'{p.relative_to(root)}:{s.count(chr(10),0,m.start())+1}: {val}')
if errors:print('\n'.join(errors));sys.exit(1)
print(f'PASS: {len(keys)} nonempty message keys per locale; no common direct UI string literals found.')
