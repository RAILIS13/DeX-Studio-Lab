from pathlib import Path
import xml.etree.ElementTree as ET
import hashlib
import json
base=Path(__file__).resolve().parent
src=base/'src'; dist=base/'dist'; dist.mkdir(exist_ok=True)
modules=[('Tokenizer','Analysis/Tokenizer'),('Rules','Analysis/IdentifierRules'),('Knowledge','Analysis/KnowledgeBase'),('ScopeParser','Analysis/Semantic/ScopeParser'),('Roles','Analysis/Semantic/RoleCatalog'),('ApiCatalog','Analysis/Semantic/ApiCatalog'),('ApiInference','Analysis/Semantic/ApiInference'),('EvidenceGraph','Analysis/Semantic/EvidenceGraph'),('RewriteVerifier','Analysis/Semantic/RewriteVerifier'),('Feedback','Analysis/Semantic/FeedbackProfile'),('ProjectGraph','Analysis/Semantic/ProjectGraph'),('Analyzer','Analysis/InferenceEngine'),('Widgets','UI/ThemeAndWidgets'),('Inspection','Features/Inspection'),('ModelPreview','Features/ModelPreview'),('mount','UI/WorkspacePanel')]
def read(path): return (src/(path+'.luau')).read_text(encoding='utf-8')
def bundle(mods): return ''.join('local '+name+' = (function()\n'+read(path)+'\nend)()\n' for name,path in mods)
common='-- DeX Studio Lab | Offline development tools\n'+bundle(modules)
(base/'tests'/'AnalyzerBundle.lua').write_text(bundle(modules[:12])+'\nreturn Analyzer\n',encoding='utf-8')
(dist/'SIRE.luau').write_text(bundle(modules[:12])+'\nreturn Analyzer\n',encoding='utf-8')
for name,entry in [('Studio','Runtime/StudioPlugin'),('Mobile','Runtime/MobileClient')]:
    code=common+read(entry)
    (dist/(name+'.luau')).write_text(code,encoding='utf-8')
    root=ET.Element('roblox',{'version':'4'})
    item=ET.SubElement(root,'Item',{'class':'Script' if name=='Studio' else 'LocalScript','referent':'RBX0'})
    props=ET.SubElement(item,'Properties')
    ET.SubElement(props,'string',{'name':'Name'}).text='DeX Studio Lab'
    ET.SubElement(props,'ProtectedString',{'name':'Source'}).text=code
    ET.SubElement(props,'bool',{'name':'Disabled'}).text='false'
    filename='DeXStudioLab.rbxmx' if name=='Studio' else 'DeXStudioLab-Mobile.rbxmx'
    ET.ElementTree(root).write(dist/filename,encoding='utf-8',xml_declaration=True)
files={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(dist.iterdir()) if p.is_file() and p.name!='manifest.json'}
(dist/'manifest.json').write_text(json.dumps(files,indent=2)+'\n')
print('Built:', ', '.join(files))
