from pathlib import Path
root=Path(__file__).resolve().parent
modules=[('Tokenizer','Analysis/Tokenizer'),('Rules','Analysis/IdentifierRules'),('Knowledge','Analysis/KnowledgeBase'),('ScopeParser','Analysis/Semantic/ScopeParser'),('Roles','Analysis/Semantic/RoleCatalog'),('ApiCatalog','Analysis/Semantic/ApiCatalog'),('ApiInference','Analysis/Semantic/ApiInference'),('EvidenceGraph','Analysis/Semantic/EvidenceGraph'),('RewriteVerifier','Analysis/Semantic/RewriteVerifier'),('Feedback','Analysis/Semantic/FeedbackProfile'),('ProjectGraph','Analysis/Semantic/ProjectGraph'),('Analyzer','Analysis/InferenceEngine')]
def read(p): return (root/'src'/(p+'.luau')).read_text(encoding='utf-8')
bundle=''.join(f'local {name} = (function()\n{read(path)}\nend)()\n' for name,path in modules)
(root/'dist').mkdir(exist_ok=True)
(root/'dist'/'SIRE.luau').write_text(bundle+'\nreturn Analyzer\n',encoding='utf-8')
(root/'tests'/'AnalyzerBundle.lua').write_text(bundle+'\nreturn Analyzer\n',encoding='utf-8')
addon='local cachedAnalyzer\nlocal function loadSIREAnalyzer()\n'+bundle+'\nreturn Analyzer\nend\nlocal automaticNames = (function()\n'+read('Integration/Viewer/AutomaticNames')+'\nend)()\nlocal function analyzeDisplaySource(source,pause,current)\n if not cachedAnalyzer then cachedAnalyzer=loadSIREAnalyzer() end\n return automaticNames.run(source,cachedAnalyzer,pause,current)\nend\n'
addon += 'local CopyBatches = (function()\n'+read('Integration/Viewer/CopyBatches')+'\nend)()\nlocal CopyTabs = (function()\n'+read('Integration/Viewer/CopyTabs')+'\nend)()\n'
(root/'dist'/'ScriptViewerAddon.lua').write_text(addon,encoding='utf-8')
print('Built SIRE and inline source presentation adapter')
tests=root/'tests'
(tests/'touch-binding.luau').write_text((tests/'touch-binding-prefix.luau').read_text()+read('Integration/Input/TouchGesture')+'\n'+(tests/'touch-binding-suffix.luau').read_text(),encoding='utf-8')
