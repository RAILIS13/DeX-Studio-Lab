#!/usr/bin/env python3
"""Extract public type names and simple signatures from Luau LSP None definitions.
Usage: python tools/generate-api-catalog.py path/to/globalTypes.None.d.luau
No runtime API invocation. Complex signatures are deliberately not inferred.
"""
from pathlib import Path
import re,sys,json
base=Path(__file__).resolve().parents[1]
s=Path(sys.argv[1]).read_text(); classes={}; owner=None; lib=None; globals_=set(); libs={}; enums={}; enum=None
for line in s.splitlines():
    m=re.match(r'declare extern type (\w+)(?: extends (\w+))? with( end)?\s*$',line)
    if m:
        name,parent,closed=m.groups(); owner=None if closed else name; lib=None; enum=None
        if name.startswith("Enum") and name.endswith("_INTERNAL") and not closed:
            enum=name[4:-9]; enums.setdefault(enum,set())
        if not name.endswith('_INTERNAL') and not name.startswith('Enum'): classes[name]={'parent':parent,'members':{}}
        continue
    m=re.match(r'declare (\w+): \{\s*$',line)
    if m: lib=m[1]; libs.setdefault(lib,{}); owner=None; continue
    m=re.match(r'declare (?:function )?(\w+)',line)
    if m: globals_.add(m[1]); owner=None; lib=None
    if line.strip() in ('end','}'): owner=None; lib=None; enum=None; continue
    if enum:
        m=re.match(r'\s*(\w+):\s*Enum\w+\s*$',line)
        if m: enums[enum].add(m[1])
    if owner in classes:
        def add(name,kind):
            old=classes[owner]['members'].get(name)
            if old and old!=kind: kind=kind[:2]+'?'
            classes[owner]['members'][name]=kind
        m=re.match(r'\s*function (\w+)\b',line)
        if m and not m[1].startswith('_'):
            simple=re.match(r'\s*function (\w+)\b.*\)\s*:\s*(\w+)\??\s*$',line)
            add(m[1],'m:'+(simple[2] if simple else '?')); continue
        m=re.match(r'\s*(\w+)\s*:\s*(.+)$',line)
        if m:
            name,typ=m.groups(); simple=re.fullmatch(r'(\w+)\??',typ.strip())
            add(name,'e:RBXScriptSignal' if typ.startswith('RBXScriptSignal') else ('p:'+simple[1] if simple else 'p:?'))
    elif lib:
        m=re.match(r'\s*(\w+)\s*:',line)
        if m: libs[lib][m[1]]=True
# Built-in standard libraries not repeated in the Roblox overlay.
for n, words in {'math':'abs acos asin atan atan2 ceil clamp cos cosh deg exp floor fmod frexp ldexp log log10 max min modf noise pow rad random randomseed round sign sin sinh sqrt tan tanh', 'string':'byte char find format gmatch gsub len lower match pack packsize rep reverse split sub unpack upper', 'table':'clear clone concat create find freeze getn insert isfrozen maxn move pack remove sort unpack', 'bit32':'arshift band bnot bor btest bxor countlz countrz extract lrotate lshift replace rrotate rshift', 'buffer':'create fromstring tostring len readi8 readu8 readi16 readu16 readi32 readu32 readf32 readf64 readstring writei8 writeu8 writei16 writeu16 writei32 writeu32 writef32 writef64 writestring copy fill readbits writebits', 'coroutine':'close create isyieldable resume running status wrap yield', 'os':'clock date difftime time', 'task':'cancel defer delay desynchronize spawn synchronize wait'}.items():
    libs.setdefault(n,{}).update(dict.fromkeys(words.split(),True))
q=lambda x:json.dumps(x,ensure_ascii=True)
lines=['-- Generated from public Luau LSP None definitions; names/simple signatures only.', 'local C={types={},libraries={},globals={},enums={}}']
for n,v in sorted(classes.items()):
    members=','.join('['+q(k)+']='+q(t) for k,t in sorted(v['members'].items()))
    lines.append('C.types['+q(n)+']={parent='+ (q(v['parent']) if v['parent'] else 'nil')+',members={'+members+'}}')
for n,v in sorted(libs.items()): lines.append('C.libraries['+q(n)+']={'+','.join('['+q(k)+']=true' for k in sorted(v))+'}')
for n,v in sorted(enums.items()): lines.append('C.enums['+q(n)+']={'+','.join('['+q(k)+']=true' for k in sorted(v))+'}')
for n in sorted(globals_): lines.append('C.globals['+q(n)+']=true')
counts={'types':len(classes),'members':sum(len(v['members']) for v in classes.values()),'libraries':len(libs),'libraryMembers':sum(map(len,libs.values())),'globals':len(globals_),'enums':len(enums),'enumItems':sum(map(len,enums.values()))}
lines.append('C.counts={'+','.join(k+'='+str(v) for k,v in counts.items())+'}')
lines.append('return C')
(base/'src/Analysis/Semantic/ApiCatalog.luau').write_text('\n'.join(lines)+'\n')
(base/'docs/API-CATALOG.json').write_text(json.dumps(counts,indent=2)+'\n')
print(counts)
