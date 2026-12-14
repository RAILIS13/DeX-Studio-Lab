# DeX Studio Lab 1.5.1 — Mobile startup patch

Reimplementação independente, inspirada na arquitetura do DeX Explorer 2.2 enviado como referência. Ferramenta para desenvolvimento e inspeção de código próprio no Roblox Studio e testes mobile instalados pelo desenvolvedor. Não é um fork integral nem um executor. Não contém integração com descompiladores remotos, leitura de bytecode de terceiros, extração de memória, contorno de permissões, execução arbitrária de código ou SaveInstance externo.

## O que está incluído
- Dez abas: Explorer, Properties, Source, Suggestions, Learning, Batches, Preview, Model, Settings, Log.
- Navegação horizontal por toque, botões com 40–44 px, editor multilinha e ajuste de fonte.
- Explorer sob demanda, filtro em descendentes percorridos, mesmo quando recolhidos, limite de 350 linhas, 2.000 nós por atualização, cancelamento de atualizações antigas e pausa a cada 25 nós.
- Inspeção somente de propriedades públicas selecionadas e atributos.
- Prévia 3D aproximada por caixas de dimensão, não reprodução de malhas. Limite de 200 partes e 2.000 nós.
- Análise local de texto: tokenização, regras de nomes, conhecimento de APIs, evidências de uso, colisões, propagação simples de aliases, prévia sem executar ou enviar código.
- SIRE V4: parser de um subconjunto de Luau, resolução de escopos e referências, inferência contextual, reescrita por posições e verificação do grafo de referências. Sintaxes não suportadas permanecem intactas. Não é uma rede neural nem há garantia de nomes originais.

## Instalação no Roblox Studio
1. Abra seu projeto no Studio. O arquivo `dist/DeXStudioLab.rbxmx` contém um Script para instalar como plugin local. Importe-o em um lugar temporário, selecione o Script e use a opção de salvar como plugin local do Studio. Alternativamente, crie um plugin local com o conteúdo de `dist/Studio.luau`.
2. Abra a barra Plugins e clique em DeX Studio Lab. Selecione objetos no Explorer do Studio e clique Refresh tree na aba Explorer do plugin. Selecione um script próprio e use Read selection na aba Source para carregar seu código.
3. Analyze local source gera sugestões. Preview mostra apenas alterações elegíveis. O botão de uso copia a prévia para o editor local do painel, nunca sobrescreve o script no jogo. Revise antes de transferir manualmente.

## Mobile (em experiência própria)
Importe `dist/DeXStudioLab-Mobile.rbxmx` em StarterPlayer > StarterPlayerScripts no Studio, ou copie `dist/Mobile.luau` para um LocalScript nesse local. Use Play (F5), não Run. Em modo Studio funciona para testes. Em uma experiência publicada, defina o atributo numérico DeveloperUserId do LocalScript para o seu UserId para mostrar a interface somente ao desenvolvedor configurado. Essa verificação client-side é apenas de visibilidade, não uma fronteira de segurança. Não replique informações privadas no cliente. A aba Explorer usa somente a pasta opcional Workspace.DeXDebug criada pelo desenvolvedor. A aba Source recebe código colado manualmente; não lê Source de scripts no cliente. Desative/remova o LocalScript dos lançamentos públicos se não precisar dele.

## Compilação no Termux
```sh
pkg update
pkg install python unzip
termux-setup-storage
cd ~/storage/downloads
unzip DeX-Studio-Lab-1.5-SIRE-V6.zip -d "$HOME/dex-lab"
cd "$HOME/dex-lab/DeX-Studio-Lab"
bash build-termux.sh
```
Saída em Download/DeXStudioLab, inclusive DeXStudioLab-release.zip e manifest.json com SHA-256. O script empacota fontes, não compila bytecode e não publica automaticamente.

## Validação
`python build.py` gera os bundles. Com o Luau CLI oficial disponível, execute `luau tests/semantic.luau` e `luau tests/behavior.luau` a partir da raiz. O segundo executa somente exemplos sintéticos fixos para comparar os resultados antes e depois do Rename. Testes legados 1.1 estão arquivados em `tests/legacy` e não devem ser executados com o bundle V3.

Veja `docs/SIRE-V3.md` para o estudo dos nove projetos, arquitetura, limitações e `docs/VALIDATION.md` para os resultados. O Studio, Delta e dispositivos reais não foram testados.

## V4: testes e aprendizagem local
Veja `docs/SIRE-V4.md` e `docs/VALIDATION-V4.md`. Modo normal: 100.000 bytes / 24.000 tokens. Modo ampliado opcional nas configurações: 160.000 bytes / 48.000 tokens. A aba Learning registra preferências explícitas; elas são somente sugestões revisáveis. Studio persiste as preferências em configurações locais do plugin; mobile mantém memória durante a sessão. Teste completo: `python run-tests.py --luau /path/to/luau --compiler /path/to/luau-compile`.

## V5: lotes e catálogo de APIs
A aba Batches aceita pedaços consecutivos do mesmo texto. Preserve os separadores e quebras de linha originais; não adicione marcadores artificiais. Append chunk enfileira o texto; Join into Source concatena os pedaços exatamente e ativa Giant batch mode. Analyze local source processa o grafo global em etapas cooperativas e permite cancelamento. O limite máximo é 1.000.000 bytes / 250.000 tokens; o maior programa validado tem 592.083 bytes. A memória continua proporcional ao programa inteiro; não é um analisador de memória constante. O editor do Roblox e os dispositivos reais não foram testados.

O catálogo estático foi extraído do arquivo public-facing `scripts/globalTypes.None.d.luau` do Luau LSP enviado pelo usuário. Consulte `docs/SIRE-V5.md` e `docs/API-CATALOG.json`. Não é um catálogo oficial integral nem concede acesso a APIs. Métodos complexos/ambíguos ficam sem tipo de retorno inferido. A aprendizagem por preferências revisadas da V4 foi preservada.


## V6: análise de projeto e publicação
- Anotações de tipo comuns em declarações locais, parâmetros e retornos (tipos simples, opcionais, união/interseção, tabelas, tipos de função simples e algumas formas genéricas). Referências a aliases importados em tipos qualificados são verificadas. Declarações `type`, tipos `typeof`, casts, genéricos de função e strings interpoladas continuam fora do subconjunto suportado.
- Resumos conservadores de retornos de funções locais e exportações de módulos. `SIRE.analyzeProject(files, profile)` recebe uma lista de `{id,source,imports}`. O mapa `imports` associa a expressão literal de importação ao ID do arquivo fornecido. Não executa `require`, nem acessa objetos do jogo. Resumos entre módulos são sugestões, não prova de tipo nem CFG/SSA. Limite de 128 arquivos, 4 MB no total e limites Giant por arquivo.
- `SIRE.review(source,bindingId,newName,options)` aplica uma renomeação explicitamente revisada à prévia, rejeitando colisões e verificando o grafo novamente. Na aba Learning, use ID e nome, depois Preview explicitly reviewed name. Nenhuma alteração é gravada diretamente no jogo.
- `dist/SIRE.luau` é o motor independente, sem interface ou APIs de executor. `luau examples/AnalyzeProject.luau` demonstra a análise usando o CLI oficial. Não execute o código analisado; a análise é estática.

### Publicação pelo Termux
Instale `git`, `gh`, `python`, `unzip` e configure `gh auth login --hostname github.com --web`. Configure a identidade de commit do Git. Execute `bash publish-termux.sh DeX-Studio-Lab private` para criar um repositório novo privado; troque `private` por `public` somente se quiser disponibilizar todo o código ao público. O script cria um repositório novo na conta autenticada e faz push, sem substituir repositórios existentes. Não coloque tokens, senhas ou scripts privados dentro da pasta. O link raw público do motor é exibido após sucesso; não é um carregador para executores. O fluxo recomendado é importar o módulo no CLI oficial ou usar o plugin/LocalScript de uma experiência própria. O script de publicação foi validado sintaticamente, mas não foi executado contra uma conta GitHub real.

Resultados e limites: `docs/SIRE-V6.md`, `tests/reports/v6`. Os documentos anteriores descrevem versões históricas.

Licenças: preserve LICENSE-upstream.txt e LICENSE-api-catalog.txt (referência de metadados Luau LSP).

## Patch 1.5.1
Inicialização mobile com espera limitada por LocalPlayer e PlayerGui, mensagens no Output e painel de diagnóstico caso a montagem falhe. Preserva a verificação de desenvolvedor, as dez abas e o SIRE V6. O modelo mobile é um LocalScript importável no Studio. Não é um carregador de executor. Não foi testado no cliente Roblox real.
