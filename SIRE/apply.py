"""Apply reversible presentation and source-text analysis patch to the exact upstream ZIP."""
from pathlib import Path
import argparse, hashlib, subprocess, sys
from patches import library,explorer,viewer,interface,localization
ROOT=Path(__file__).resolve().parent
HASHES={'ModelViewer.lua':'7d0a625b39fac5149d3daf502e78658904add19b8b75b53e64afb0adbddf1d0e','SaveInstance.lua':'9ca66111d4e515fd92119a12c1e00dca53c2484597f56a38157b78208e3a9447','Properties.lua':'9b62db040b637e91158314b8ec26f876449a793acfe3ab7bdaad97a64c8e4279','main.lua':'54c1de393c00d313f8db1048ad17d6271104f3847c73f11ab7d49a65dedb3bfe','Lib.lua': '4712c2395317e666c23d33a0397e2b91dd5bb0c046cbe640eede42203d82e9f1', 'Explorer.lua': 'ebccfebaa5a3e48124fd52db61ab3b7f02f695348dad01a69714013624818e38', 'ScriptViewer.lua': '9837740729f012d5ede61f9531808c404185f09b389b5a6d2a8f5f31d0a7b48f'}
def main():
    p=argparse.ArgumentParser(); p.add_argument('dex',type=Path); p.add_argument('--restore',action='store_true'); a=p.parse_args()
    base=a.dex.resolve(); backup=base/'.sire-touch-backup'; paths={n:(base/n if n=='main.lua' else base/'modules'/n) for n in HASHES}
    if a.restore:
        for n in paths:
            if not (backup/n).is_file(): raise SystemExit('Missing backup: '+n)
        for n,path in paths.items(): path.write_bytes((backup/n).read_bytes()); (backup/n).unlink()
        backup.rmdir(); print('Restored all upstream files.'); return
    if backup.exists(): raise SystemExit('Already applied; restore before reapplying.')
    old={n:path.read_bytes() for n,path in paths.items()}
    for n,data in old.items():
        if hashlib.sha256(data).hexdigest()!=HASHES[n]: raise SystemExit('Unknown upstream file: '+n+'; use a fresh original ZIP. No changes made.')
    subprocess.run([sys.executable,str(ROOT/'build.py')],check=True)
    sources={n:data.decode().replace('\r\n','\n') for n,data in old.items()}
    sources['Lib.lua']=library.patch(sources['Lib.lua'],ROOT)
    sources['Explorer.lua']=explorer.patch(sources['Explorer.lua'])
    sources['ScriptViewer.lua']=viewer.patch(sources['ScriptViewer.lua'],(ROOT/'dist/ScriptViewerAddon.lua').read_text())
    sources['main.lua']=interface.patch(sources['main.lua'],ROOT)
    keys=set(__import__('re').findall(r'\["([^"\n]+)"\]\s*=',(ROOT/'src/Integration/Interface/LanguageCatalog.luau').read_text()))
    sources['Explorer.lua']=localization.explorer(sources['Explorer.lua'])
    sources['Properties.lua']=localization.properties(sources['Properties.lua'])
    sources['Lib.lua']=localization.library(sources['Lib.lua'])
    sources['SaveInstance.lua']=localization.saveinstance(sources['SaveInstance.lua'])
    for name in ('Lib.lua','Properties.lua','SaveInstance.lua','ScriptViewer.lua','ModelViewer.lua'):
        sources[name]=localization.menu_literals(localization.static(sources[name],keys))
    backup.mkdir()
    for n,path in paths.items():
        (backup/n).write_bytes(old[n]); text=sources[n]
        if b'\r\n' in old[n]: text=text.replace('\n','\r\n')
        path.write_bytes(text.encode())
        print('Patched:',n)
if __name__=='__main__': main()
