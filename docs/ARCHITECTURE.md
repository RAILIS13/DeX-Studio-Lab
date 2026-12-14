# Architecture

- `src/Analysis/Tokenizer.luau`: lexer com intervalos de bytes, linhas, comentários, strings, identificadores.
- `src/Analysis/IdentifierRules.luau`: padrões de nomes genéricos e normalização camelCase.
- `src/Analysis/KnowledgeBase.luau`: evidências de construtores, APIs Roblox, bibliotecas e propriedades.
- `src/Analysis/InferenceEngine.luau`: pontuação, seleção determinística, margem sobre segunda alternativa, colisões, propagação limitada de aliases, elegibilidade conservadora e preview.
- `src/Features/Inspection.luau`: leitura pública por classe e ordenação de propriedades.
- `src/Features/ModelPreview.luau`: representação aproximada por caixas e câmera independente.
- `src/UI/ThemeAndWidgets.luau`: tema e componentes reutilizáveis.
- `src/UI/WorkspacePanel.luau`: navegação, editor, árvore, configurações, logs e seleção.
- `src/Runtime/StudioPlugin.luau`: integração com Selection, ScriptEditorService e DockWidgetPluginGui.
- `src/Runtime/MobileClient.luau`: interface cliente instalada pelo desenvolvedor, botão reabrir, escopo DeXDebug.
- `build.py`: composição de módulos, modelo XML, hashes e bundle de testes.

## Correspondência com a referência
A referência enviada contém main.lua, build.py e os módulos Explorer, Properties, Lib, ScriptViewer, Console, ModelViewer e SaveInstance. Nesta variante, Explorer e Properties são reimplementados de maneira limitada; Lib vira componentes UI; ScriptViewer vira editor de texto e análise de nomes; Console vira log interno; ModelViewer vira preview de dimensões; SaveInstance e descompilação de runtime não foram portados. Esta separação é intencional, para uso por desenvolvedores em seus próprios projetos.

## Limites do analisador
Não possui AST Luau completo, SSA, CFG, resolução completa de escopo, verificador de tipos, parser de bytecode, pesos neurais ou aprendizado com datasets. As sugestões podem ser imprecisas, especialmente em funções aninhadas, shadowing, reatribuição e operadores incomuns. Em construções complexas, a edição automática fica desativada. A prévia não substitui análise sintática e testes no Studio. O analisador não executa o texto recebido.
