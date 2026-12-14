from pathlib import Path
root=Path(__file__).resolve().parent
modules=[('Tokenizer','Analysis/Tokenizer'),('Rules','Analysis/IdentifierRules'),('Knowledge','Analysis/KnowledgeBase'),('ScopeParser','Analysis/Semantic/ScopeParser'),('Roles','Analysis/Semantic/RoleCatalog'),('ApiCatalog','Analysis/Semantic/ApiCatalog'),('ApiInference','Analysis/Semantic/ApiInference'),('EvidenceGraph','Analysis/Semantic/EvidenceGraph'),('RewriteVerifier','Analysis/Semantic/RewriteVerifier'),('Feedback','Analysis/Semantic/FeedbackProfile'),('ProjectGraph','Analysis/Semantic/ProjectGraph'),('Analyzer','Analysis/InferenceEngine')]
def read(p): return (root/'src'/(p+'.luau')).read_text(encoding='utf-8')
bundle=''.join(f'local {name} = (function()\n{read(path)}\nend)()\n' for name,path in modules)
(root/'dist').mkdir(exist_ok=True)
(root/'dist'/'SIRE.luau').write_text(bundle+'\nreturn Analyzer\n',encoding='utf-8')
(root/'tests'/'AnalyzerBundle.lua').write_text(bundle+'\nreturn Analyzer\n',encoding='utf-8')
addon='local function createSIREWindow(Lib)\n'+bundle+'\nlocal mount = (function()\n'+read('Integration/RenameWindow')+'\nend)()\nreturn mount(Lib, Analyzer)\nend\n'
(root/'dist'/'ScriptViewerAddon.lua').write_text(addon,encoding='utf-8')
print('Built SIRE and original-window addon')
ui=read('Integration/RenameWindow').rsplit('return mountRenameWindow',1)[0]
tests=root/'tests'
(tests/'mock-ui.luau').write_text((tests/'mock-ui-prefix.luau').read_text()+'\n'+ui+'\n'+(tests/'mock-ui-suffix.luau').read_text(),encoding='utf-8')
