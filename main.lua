local MobileStartupCard = (function()
-- Responsive startup presentation. Existing GUI mount function is supplied by caller.
local Startup={}
local changes={"INTERFACE   •   compact controls", "TOUCH   •   swipe and hold gestures", "SIRE   •   verified source labels", "COPY   •   ordered code batches", "LANGUAGE   •   EN / PT / ES"}
function Startup.create(mount, initial)
    local gui=Instance.new('ScreenGui'); gui.Name='DeXStartup'; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false
    local card=Instance.new('Frame',gui); card.AnchorPoint=Vector2.new(.5,.5); card.Position=UDim2.fromScale(.5,.5); card.Size=UDim2.new(.9,0,0,244); card.BackgroundColor3=Color3.fromRGB(17,24,36); card.BorderSizePixel=0
    local limit=Instance.new('UISizeConstraint',card); limit.MaxSize=Vector2.new(460,244)
    local corner=Instance.new('UICorner',card); corner.CornerRadius=UDim.new(0,16)
    local stroke=Instance.new('UIStroke',card); stroke.Color=Color3.fromRGB(46,82,104); stroke.Thickness=1.2
    local gradient=Instance.new('UIGradient',card); gradient.Color=ColorSequence.new(Color3.fromRGB(24,38,56),Color3.fromRGB(14,20,31)); gradient.Rotation=24
    local accent=Instance.new('Frame',card); accent.BorderSizePixel=0; accent.BackgroundColor3=Color3.fromRGB(42,201,190); accent.Size=UDim2.new(0,4,1,-28); accent.Position=UDim2.new(0,0,0,14)
    local accentCorner=Instance.new('UICorner',accent); accentCorner.CornerRadius=UDim.new(1,0)
    local function label(y,h,text,size,color)
        local l=Instance.new('TextLabel',card); l.BackgroundTransparency=1; l.Position=UDim2.new(0,16,0,y); l.Size=UDim2.new(1,-32,0,h); l.Text=text; l.TextSize=size; l.TextColor3=color; l.Font=Enum.Font.Gotham; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextTruncate=Enum.TextTruncate.AtEnd; return l
    end
    local light=Color3.fromRGB(233,240,250); local muted=Color3.fromRGB(154,173,196)
    local eyebrow=label(13,16,'FIELD TOOLS     /     STARTUP',10,Color3.fromRGB(80,220,204)); eyebrow.Font=Enum.Font.GothamBold
    local title=label(31,29,'DeX  /  Explorer',22,light); title.Font=Enum.Font.GothamBold
    local status=label(62,20,initial,13,light)
    local track=Instance.new('Frame',card); track.Position=UDim2.new(0,16,0,91); track.Size=UDim2.new(1,-32,0,6); track.BackgroundColor3=Color3.fromRGB(43,57,75); track.BorderSizePixel=0
    local trackCorner=Instance.new('UICorner',track); trackCorner.CornerRadius=UDim.new(1,0)
    local fill=Instance.new('Frame',track); fill.Size=UDim2.fromScale(0,1); fill.BackgroundColor3=Color3.fromRGB(42,201,190); fill.BorderSizePixel=0
    local fillCorner=Instance.new('UICorner',fill); fillCorner.CornerRadius=UDim.new(1,0)
    local section=Instance.new('Frame',card); section.Position=UDim2.new(0,16,0,111); section.Size=UDim2.new(1,-32,0,105); section.BackgroundColor3=Color3.fromRGB(21,31,45); section.BackgroundTransparency=.12; section.BorderSizePixel=0
    local sectionCorner=Instance.new('UICorner',section); sectionCorner.CornerRadius=UDim.new(0,10)
    local log=label(120,88,table.concat(changes,'\n'),11,muted); log.Position=UDim2.new(0,28,0,120); log.Size=UDim2.new(1,-56,0,88); log.TextYAlignment=Enum.TextYAlignment.Top; log.TextWrapped=true; log.Font=Enum.Font.Code
    label(222,14,'DEX  •  MOBILE BUILD',9,Color3.fromRGB(108,137,164))
    mount(gui)
    print('[DeX] '..initial); for _,line in ipairs(changes) do print('[DeX] '..line) end
    local closed=false
    return {Object=gui,SetProgress=function(text,n) if closed then return end; status.Text=text; fill.Size=UDim2.fromScale(math.clamp(n,0,1),1); print('[DeX] '..text) end,Close=function() if not closed then closed=true; gui:Destroy() end end}
end
return Startup

end)()
local LanguageCatalog = (function()
return {
    ["Explorer"] = {PT="Explorador", ES="Explorador"},
    ["Properties"] = {PT="Propriedades", ES="Propiedades"},
    ["Notepad"] = {PT="Editor", ES="Editor"},
    ["Console"] = {PT="Console", ES="Consola"},
    ["Save Instance"] = {PT="Salvar instância", ES="Guardar instancia"},
    ["3D Viewer"] = {PT="Visualizador 3D", ES="Visor 3D"},
    ["3D Preview"] = {PT="Prévia 3D", ES="Vista 3D"},
    ["Click part to select"] = {PT="Selecionar peça", ES="Seleccionar pieza"},
    ["Close"] = {PT="Fechar", ES="Cerrar"},
    ["Copy to Clipboard"] = {PT="Copiar", ES="Copiar"},
    ["Save to File"] = {PT="Salvar arquivo", ES="Guardar archivo"},
    ["Dump Functions"] = {PT="Funções", ES="Funciones"},
    ["Execute"] = {PT="Executar", ES="Ejecutar"},
    ["Clear"] = {PT="Limpar", ES="Limpiar"},
    ["Copy parts"] = {PT="Copiar partes", ES="Copiar partes"},
    ["Copied"] = {PT="Copiado", ES="Copiado"},
    ["Copy failed"] = {PT="Falha ao copiar", ES="Error al copiar"},
    ["Copied part"] = {PT="Parte copiada", ES="Parte copiada"},
    ["Part"] = {PT="Parte", ES="Parte"},
    ["Lines"] = {PT="Linhas", ES="Líneas"},
    ["Search"] = {PT="Pesquisar", ES="Buscar"},
    ["Search workspace"] = {PT="Pesquisar objetos", ES="Buscar objetos"},
    ["Search properties"] = {PT="Pesquisar propriedades", ES="Buscar propiedades"},
    ["Cut"] = {PT="Recortar", ES="Cortar"},
    ["Copy"] = {PT="Copiar", ES="Copiar"},
    ["Paste Into"] = {PT="Colar dentro", ES="Pegar dentro"},
    ["Duplicate"] = {PT="Duplicar", ES="Duplicar"},
    ["Delete"] = {PT="Excluir", ES="Eliminar"},
    ["Delete Children"] = {PT="Excluir filhos", ES="Eliminar hijos"},
    ["Rename"] = {PT="Renomear", ES="Renombrar"},
    ["Group"] = {PT="Agrupar", ES="Agrupar"},
    ["Ungroup"] = {PT="Desagrupar", ES="Desagrupar"},
    ["Select Children"] = {PT="Selecionar filhos", ES="Seleccionar hijos"},
    ["Jump to Parent"] = {PT="Ir ao objeto pai", ES="Ir al objeto padre"},
    ["Teleport To"] = {PT="Teleportar até", ES="Teletransportar a"},
    ["Play Tween"] = {PT="Reproduzir interpolação", ES="Reproducir interpolación"},
    ["Load Animation"] = {PT="Carregar animação", ES="Cargar animación"},
    ["Stop Animation"] = {PT="Parar animação", ES="Detener animación"},
    ["Expand All"] = {PT="Expandir tudo", ES="Expandir todo"},
    ["Collapse All"] = {PT="Recolher tudo", ES="Contraer todo"},
    ["Clear Search and Jump to"] = {PT="Limpar busca e ir até", ES="Limpiar búsqueda e ir a"},
    ["Copy Path"] = {PT="Copiar caminho", ES="Copiar ruta"},
    ["Insert Object"] = {PT="Inserir objeto", ES="Insertar objeto"},
    ["Call Function"] = {PT="Chamar função", ES="Llamar función"},
    ["Get Lua References"] = {PT="Referências Lua", ES="Referencias Lua"},
    ["View Connections"] = {PT="Ver conexões", ES="Ver conexiones"},
    ["Block From Firing"] = {PT="Bloquear disparo", ES="Bloquear activación"},
    ["Unblock"] = {PT="Desbloquear", ES="Desbloquear"},
    ["Copy Roblox API Page URL"] = {PT="Copiar URL da API Roblox", ES="Copiar URL de API Roblox"},
    ["3D Preview Object"] = {PT="Prévia 3D do objeto", ES="Vista 3D del objeto"},
    ["View Object (Right click to reset)"] = {PT="Ver objeto (clique direito para redefinir)", ES="Ver objeto (clic derecho para restablecer)"},
    ["View Script"] = {PT="Ver script", ES="Ver script"},
    ["Fire TouchTransmitter"] = {PT="Ativar TouchTransmitter", ES="Activar TouchTransmitter"},
    ["Fire ClickDetector"] = {PT="Ativar ClickDetector", ES="Activar ClickDetector"},
    ["Fire ProximityPrompt"] = {PT="Ativar ProximityPrompt", ES="Activar ProximityPrompt"},
    ["Save Script"] = {PT="Salvar script", ES="Guardar script"},
    ["Save Script Bytecode"] = {PT="Salvar bytecode", ES="Guardar bytecode"},
    ["Select Character"] = {PT="Selecionar personagem", ES="Seleccionar personaje"},
    ["View Player"] = {PT="Ver jogador", ES="Ver jugador"},
    ["Select Local Player"] = {PT="Selecionar jogador local", ES="Seleccionar jugador local"},
    ["Select All Characters"] = {PT="Selecionar todos os personagens", ES="Seleccionar todos los personajes"},
    ["Refresh Nil Instances"] = {PT="Atualizar instâncias sem pai", ES="Actualizar instancias sin padre"},
    ["Hide Nil Instances"] = {PT="Ocultar instâncias sem pai", ES="Ocultar instancias sin padre"},
    ["Edit"] = {PT="Editar", ES="Editar"},
    ["Add Attribute"] = {PT="Adicionar atributo", ES="Añadir atributo"},
    ["Name"] = {PT="Nome", ES="Nombre"},
    ["Type"] = {PT="Tipo", ES="Tipo"},
    ["Cancel"] = {PT="Cancelar", ES="Cancelar"},
    ["Save"] = {PT="Salvar", ES="Guardar"},
    ["Save As"] = {PT="Salvar como", ES="Guardar como"},
    ["Color Picker"] = {PT="Seletor de cores", ES="Selector de colores"},
    ["ColorSequence Editor"] = {PT="Editor de sequência de cores", ES="Editor de secuencia de colores"},
    ["ColorSequence Color Picker"] = {PT="Seletor de sequência de cores", ES="Selector de secuencia de colores"},
    ["NumberSequence Editor"] = {PT="Editor de sequência numérica", ES="Editor de secuencia numérica"},
    ["- Select -"] = {PT="- Selecionar -", ES="- Seleccionar -"},
    ["Basic Colors"] = {PT="Cores básicas", ES="Colores básicos"},
    ["Custom Colors (RC = Set)"] = {PT="Cores personalizadas", ES="Colores personalizados"},
    ["More Colors"] = {PT="Mais cores", ES="Más colores"},
    ["Red:"] = {PT="Vermelho:", ES="Rojo:"},
    ["Green:"] = {PT="Verde:", ES="Verde:"},
    ["Blue:"] = {PT="Azul:", ES="Azul:"},
    ["Hue:"] = {PT="Matiz:", ES="Tono:"},
    ["Sat:"] = {PT="Saturação:", ES="Saturación:"},
    ["Val:"] = {PT="Valor:", ES="Valor:"},
    ["Color"] = {PT="Cor", ES="Color"},
    ["Envelope"] = {PT="Envelope", ES="Envolvente"},
    ["Time"] = {PT="Tempo", ES="Tiempo"},
    ["Value"] = {PT="Valor", ES="Valor"},
    ["Reset"] = {PT="Redefinir", ES="Restablecer"},
    ["Objects"] = {PT="Objetos", ES="Objetos"},
    ["Window"] = {PT="Janela", ES="Ventana"},
    ["OK"] = {PT="OK", ES="OK"},
    ["Stop Viewing"] = {PT="Parar visualização", ES="Detener vista"},
    ["Exit"] = {PT="Sair", ES="Salir"},
    ["Refresh"] = {PT="Atualizar", ES="Actualizar"},
    ["Enable Auto Refresh"] = {PT="Ativar atualização automática", ES="Activar actualización automática"},
    ["Disable Auto Refresh"] = {PT="Desativar atualização automática", ES="Desactivar actualización automática"},
    ["Enable Auto Rotate"] = {PT="Ativar rotação automática", ES="Activar rotación automática"},
    ["Disable Auto Rotate"] = {PT="Desativar rotação automática", ES="Desactivar rotación automática"},
    ["Lock Camera"] = {PT="Bloquear câmera", ES="Bloquear cámara"},
    ["Unlock Camera"] = {PT="Desbloquear câmera", ES="Desbloquear cámara"},
    ["Zoom In"] = {PT="Aproximar", ES="Acercar"},
    ["Zoom Out"] = {PT="Afastar", ES="Alejar"},
    ["Failed to view model: No PrimaryPart is found."] = {PT="Falha ao visualizar: PrimaryPart ausente.", ES="No se pudo visualizar: falta PrimaryPart."},
    ["Save Instance - Error"] = {PT="Salvar instância - erro", ES="Guardar instancia - error"},
    ["Save Instance - Saving"] = {PT="Salvando instância", ES="Guardando instancia"},
    ["Save Instance - Saved"] = {PT="Instância salva", ES="Instancia guardada"},
    ["Decompile Scripts (LocalScript and ModuleScript)"] = {PT="Descompilar scripts (LocalScript e ModuleScript)", ES="Descompilar scripts (LocalScript y ModuleScript)"},
    ["Decompile Timeout (s)"] = {PT="Tempo limite da descompilação (s)", ES="Tiempo límite de descompilación (s)"},
    ["Decompiler Max Threads"] = {PT="Máximo de tarefas do descompilador", ES="Máximo de tareas del descompilador"},
    ["Decompile Ignore"] = {PT="Ignorar na descompilação", ES="Ignorar en descompilación"},
    ["Save Nil Instances"] = {PT="Salvar instâncias sem pai", ES="Guardar instancias sin padre"},
    ["Remove Player Characters"] = {PT="Remover personagens dos jogadores", ES="Quitar personajes de jugadores"},
    ["Save Player Instance"] = {PT="Salvar instância do jogador", ES="Guardar instancia del jugador"},
    ["Isolate StarterPlayer"] = {PT="Isolar StarterPlayer", ES="Aislar StarterPlayer"},
    ["Ignore Default Properties"] = {PT="Ignorar propriedades padrão", ES="Ignorar propiedades predeterminadas"},
    ["Show Status"] = {PT="Exibir estado", ES="Mostrar estado"},
    ["[Setting: ON]"] = {PT="[Configuração: ON]", ES="[Ajuste: ON]"},
    ["[Setting: OFF]"] = {PT="[Configuração: OFF]", ES="[Ajuste: OFF]"},
    ["[SETTING: OFF]"] = {PT="[Configuração: OFF]", ES="[Ajuste: OFF]"},
    ["Source unavailable"] = {PT="Código indisponível", ES="Código no disponible"},
    ["SIRE ready"] = {PT="SIRE pronto", ES="SIRE listo"},
    ["SIRE: analyzing source..."] = {PT="SIRE: analisando código...", ES="SIRE: analizando código..."},
    ["SIRE: original preserved"] = {PT="SIRE: original preservado", ES="SIRE: original conservado"},
    ["verified token edits"] = {PT="alterações verificadas", ES="cambios verificados"},
    ["Attributes"] = {PT="Atributos", ES="Atributos"},
    ["Appearance"] = {PT="Aparência", ES="Apariencia"},
    ["Data"] = {PT="Dados", ES="Datos"},
    ["Behavior"] = {PT="Comportamento", ES="Comportamiento"},
    ["Transform"] = {PT="Transformação", ES="Transformación"},
    ["Physics"] = {PT="Física", ES="Física"},
    ["Collision"] = {PT="Colisão", ES="Colisión"},
    ["Rendering"] = {PT="Renderização", ES="Renderizado"},
    ["Animation"] = {PT="Animação", ES="Animación"},
    ["Localization"] = {PT="Localização", ES="Localización"},
    ["Camera"] = {PT="Câmera", ES="Cámara"},
    ["Input"] = {PT="Entrada", ES="Entrada"},
    ["Text"] = {PT="Texto", ES="Texto"},
    ["Layout"] = {PT="Layout", ES="Diseño"},
    ["Image"] = {PT="Imagem", ES="Imagen"},
    ["Sound"] = {PT="Som", ES="Sonido"},
    ["Surface"] = {PT="Superfície", ES="Superficie"},
}

end)()
local ObjectVocabulary = (function()
return {
    ["part"] = {PT="peça", ES="pieza"},
    ["base"] = {PT="base", ES="base"},
    ["mesh"] = {PT="malha", ES="malla"},
    ["union"] = {PT="união", ES="unión"},
    ["operation"] = {PT="operação", ES="operación"},
    ["folder"] = {PT="pasta", ES="carpeta"},
    ["model"] = {PT="modelo", ES="modelo"},
    ["script"] = {PT="script", ES="script"},
    ["local"] = {PT="local", ES="local"},
    ["module"] = {PT="módulo", ES="módulo"},
    ["screen"] = {PT="tela", ES="pantalla"},
    ["gui"] = {PT="GUI", ES="GUI"},
    ["frame"] = {PT="quadro", ES="marco"},
    ["button"] = {PT="botão", ES="botón"},
    ["text"] = {PT="texto", ES="texto"},
    ["label"] = {PT="rótulo", ES="etiqueta"},
    ["image"] = {PT="imagem", ES="imagen"},
    ["scrolling"] = {PT="rolagem", ES="desplazamiento"},
    ["value"] = {PT="valor", ES="valor"},
    ["string"] = {PT="texto", ES="texto"},
    ["number"] = {PT="número", ES="número"},
    ["bool"] = {PT="booleano", ES="booleano"},
    ["object"] = {PT="objeto", ES="objeto"},
    ["player"] = {PT="jogador", ES="jugador"},
    ["character"] = {PT="personagem", ES="personaje"},
    ["humanoid"] = {PT="humanoide", ES="humanoide"},
    ["root"] = {PT="raiz", ES="raíz"},
    ["head"] = {PT="cabeça", ES="cabeza"},
    ["body"] = {PT="corpo", ES="cuerpo"},
    ["left"] = {PT="esquerda", ES="izquierda"},
    ["right"] = {PT="direita", ES="derecha"},
    ["arm"] = {PT="braço", ES="brazo"},
    ["leg"] = {PT="perna", ES="pierna"},
    ["hand"] = {PT="mão", ES="mano"},
    ["foot"] = {PT="pé", ES="pie"},
    ["upper"] = {PT="superior", ES="superior"},
    ["lower"] = {PT="inferior", ES="inferior"},
    ["torso"] = {PT="torso", ES="torso"},
    ["camera"] = {PT="câmera", ES="cámara"},
    ["light"] = {PT="luz", ES="luz"},
    ["point"] = {PT="ponto", ES="punto"},
    ["spot"] = {PT="foco", ES="foco"},
    ["surface"] = {PT="superfície", ES="superficie"},
    ["sound"] = {PT="som", ES="sonido"},
    ["effect"] = {PT="efeito", ES="efecto"},
    ["particle"] = {PT="partícula", ES="partícula"},
    ["emitter"] = {PT="emissor", ES="emisor"},
    ["attachment"] = {PT="anexo", ES="accesorio"},
    ["constraint"] = {PT="restrição", ES="restricción"},
    ["weld"] = {PT="solda", ES="soldadura"},
    ["motor"] = {PT="motor", ES="motor"},
    ["door"] = {PT="porta", ES="puerta"},
    ["window"] = {PT="janela", ES="ventana"},
    ["wall"] = {PT="parede", ES="pared"},
    ["floor"] = {PT="piso", ES="suelo"},
    ["roof"] = {PT="telhado", ES="techo"},
    ["house"] = {PT="casa", ES="casa"},
    ["room"] = {PT="sala", ES="habitación"},
    ["spawn"] = {PT="nascimento", ES="aparición"},
    ["location"] = {PT="localização", ES="ubicación"},
    ["checkpoint"] = {PT="checkpoint", ES="punto de control"},
    ["inventory"] = {PT="inventário", ES="inventario"},
    ["weapon"] = {PT="arma", ES="arma"},
    ["tool"] = {PT="ferramenta", ES="herramienta"},
    ["shop"] = {PT="loja", ES="tienda"},
    ["menu"] = {PT="menu", ES="menú"},
    ["settings"] = {PT="configurações", ES="ajustes"},
    ["health"] = {PT="saúde", ES="salud"},
    ["speed"] = {PT="velocidade", ES="velocidad"},
    ["walk"] = {PT="caminhada", ES="caminar"},
    ["jump"] = {PT="salto", ES="salto"},
    ["power"] = {PT="potência", ES="potencia"},
    ["damage"] = {PT="dano", ES="daño"},
    ["position"] = {PT="posição", ES="posición"},
    ["rotation"] = {PT="rotação", ES="rotación"},
    ["size"] = {PT="tamanho", ES="tamaño"},
    ["color"] = {PT="cor", ES="color"},
    ["transparency"] = {PT="transparência", ES="transparencia"},
    ["anchored"] = {PT="ancorado", ES="anclado"},
    ["can"] = {PT="pode", ES="puede"},
    ["collide"] = {PT="colidir", ES="colisionar"},
    ["collision"] = {PT="colisão", ES="colisión"},
    ["group"] = {PT="grupo", ES="grupo"},
    ["visible"] = {PT="visível", ES="visible"},
    ["active"] = {PT="ativo", ES="activo"},
    ["enabled"] = {PT="ativado", ES="activado"},
    ["disabled"] = {PT="desativado", ES="desactivado"},
    ["parent"] = {PT="pai", ES="padre"},
    ["name"] = {PT="nome", ES="nombre"},
    ["class"] = {PT="classe", ES="clase"},
    ["id"] = {PT="ID", ES="ID"},
    ["material"] = {PT="material", ES="material"},
    ["mass"] = {PT="massa", ES="masa"},
    ["less"] = {PT="menor", ES="menor"},
    ["cast"] = {PT="projetar", ES="proyectar"},
    ["shadow"] = {PT="sombra", ES="sombra"},
    ["reflectance"] = {PT="refletância", ES="reflectancia"},
    ["orientation"] = {PT="orientação", ES="orientación"},
    ["velocity"] = {PT="velocidade", ES="velocidad"},
    ["linear"] = {PT="linear", ES="lineal"},
    ["angular"] = {PT="angular", ES="angular"},
    ["assembly"] = {PT="conjunto", ES="conjunto"},
    ["network"] = {PT="rede", ES="red"},
    ["owner"] = {PT="proprietário", ES="propietario"},
    ["attribute"] = {PT="atributo", ES="atributo"},
    ["controller"] = {PT="controlador", ES="controlador"},
    ["editor"] = {PT="editor", ES="editor"},
    ["code"] = {PT="código", ES="código"},
    ["responsive"] = {PT="responsivo", ES="adaptable"},
    ["scale"] = {PT="escala", ES="escala"},
    ["layout"] = {PT="layout", ES="diseño"},
    ["contain"] = {PT="conteúdo", ES="contenido"},
    ["lines"] = {PT="linhas", ES="líneas"},
    ["clear"] = {PT="limpar", ES="limpiar"},
    ["execute"] = {PT="executar", ES="ejecutar"},
    ["tab"] = {PT="aba", ES="pestaña"},
    ["list"] = {PT="lista", ES="lista"},
    ["main"] = {PT="principal", ES="principal"},
    ["background"] = {PT="fundo", ES="fondo"},
    ["border"] = {PT="borda", ES="borde"},
    ["font"] = {PT="fonte", ES="fuente"},
    ["alignment"] = {PT="alinhamento", ES="alineación"},
    ["anchor"] = {PT="âncora", ES="ancla"},
    ["automatic"] = {PT="automático", ES="automático"},
    ["reset"] = {PT="redefinir", ES="restablecer"},
    ["order"] = {PT="ordem", ES="orden"},
    ["index"] = {PT="índice", ES="índice"},
    ["priority"] = {PT="prioridade", ES="prioridad"},
    ["team"] = {PT="equipe", ES="equipo"},
    ["remote"] = {PT="remoto", ES="remoto"},
    ["event"] = {PT="evento", ES="evento"},
    ["function"] = {PT="função", ES="función"},
    ["animation"] = {PT="animação", ES="animación"},
    ["track"] = {PT="trilha", ES="pista"},
    ["terrain"] = {PT="terreno", ES="terreno"},
    ["water"] = {PT="água", ES="agua"},
    ["fire"] = {PT="fogo", ES="fuego"},
    ["smoke"] = {PT="fumaça", ES="humo"},
    ["beam"] = {PT="feixe", ES="haz"},
    ["trail"] = {PT="rastro", ES="rastro"},
}

end)()
local MobileLanguage = (function()
-- Label and display-name localization; never mutates actual Instance.Name or API keys.
local LanguageCatalog=LanguageCatalog or require("./LanguageCatalog")
local ObjectVocabulary=ObjectVocabulary or require("./ObjectVocabulary")
local Language={}
function Language.translate(lang,key)
    local entry=LanguageCatalog[key]
    return (entry and entry[lang]) or key
end
function Language.has(key) return LanguageCatalog[key]~=nil end
function Language.next(lang) return lang=='EN' and 'PT' or lang=='PT' and 'ES' or 'EN' end
function Language.displayName(lang,name,preserve)
    if preserve or lang=='EN' or type(name)~='string' then return name end
    if #name>120 or name:find('[^%w_ %-]') then return name end
    local separated=name:gsub('(%u)(%u%l)','%1 %2'):gsub('(%l)(%u)','%1 %2'):gsub('(%a)(%d)','%1 %2'):gsub('[_%-]',' ')
    local words,changed={},false
    for word in separated:gmatch('%S+') do
        local entry=ObjectVocabulary[word:lower()]
        if entry and entry[lang] then
            words[#words+1]=entry[lang]; changed=true
        elseif word:match('^%d+$') then words[#words+1]=word
        else return name end -- preserve proper names and unknown identifiers
    end
    return changed and table.concat(words,' ') or name
end
return Language

end)()

local oldgame = oldgame or game

cloneref = cloneref or function(ref)
	if not getreg then return ref end
	
	local InstanceList
	
	local a = Instance.new("Part")
	for _, c in pairs(getreg()) do
		if type(c) == "table" and #c then
			if rawget(c, "__mode") == "kvs" then
				for d, e in pairs(c) do
					if e == a then
						InstanceList = c
						break
					end
				end
			end
		end
	end
	local f = {}
	function f.invalidate(g)
		if not InstanceList then
			return
		end
		for b, c in pairs(InstanceList) do
			if c == g then
				InstanceList[b] = nil
				return g
			end
		end
	end
	return f.invalidate
end

local isFsSupported = readfile and writefile and isfile and isfolder and listfiles and delfile and delfolder

-- Main vars
local Main, Explorer, Properties, ScriptViewer, Console, SaveInstance, ModelViewer--[[, SecretServicePanel]], DefaultSettings, Notebook, Serializer, Lib local ggv = getgenv or nil
local API, RMD

-- Default Settings
DefaultSettings = (function()
	local rgb = Color3.fromRGB	
	
	return {
		Explorer = {
			_Recurse = true,
			Sorting = true,
			TeleportToOffset = Vector3.new(0,0,0),
			ClickToRename = true,
			AutoUpdateSearch = true,
			AutoUpdateMode = 0, -- 0 Default, 1 no tree update, 2 no descendant events, 3 frozen
			PartSelectionBox = true,
			GuiSelectionBox = true,
			CopyPathUseGetChildren = true
		},
		Properties = {
			_Recurse = true,
			MaxConflictCheck = 50,
			ShowDeprecated = true,
			ShowHidden = false,
			ClearOnFocus = false,
			LoadstringInput = true,
			NumberRounding = 3,
			ShowAttributes = true,
			MaxAttributes = 50,
			ScaleType = 0 -- 0 Full Name Shown, 1 Equal Halves
		},
		Theme = {
			_Recurse = true,
			Main1 = rgb(52,52,52),
			Main2 = rgb(45,45,45),
			Outline1 = rgb(33,33,33), -- Mainly frames
			Outline2 = rgb(55,55,55), -- Mainly button
			Outline3 = rgb(30,30,30), -- Mainly textbox
			TextBox = rgb(38,38,38),
			Menu = rgb(32,32,32),
			ListSelection = rgb(11,90,175),
			Button = rgb(60,60,60),
			ButtonHover = rgb(68,68,68),
			ButtonPress = rgb(40,40,40),
			Highlight = rgb(75,75,75),
			Text = rgb(255,255,255),
			PlaceholderText = rgb(100,100,100),
			Important = rgb(255,0,0),
			ExplorerIconMap = "",
			MiscIconMap = "",
			Syntax = {
				Text = rgb(204,204,204),
				Background = rgb(36,36,36),
				Selection = rgb(255,255,255),
				SelectionBack = rgb(11,90,175),
				Operator = rgb(204,204,204),
				Number = rgb(255,198,0),
				String = rgb(173,241,149),
				Comment = rgb(102,102,102),
				Keyword = rgb(248,109,124),
				Error = rgb(255,0,0),
				FindBackground = rgb(141,118,0),
				MatchingWord = rgb(85,85,85),
				BuiltIn = rgb(132,214,247),
				CurrentLine = rgb(45,50,65),
				LocalMethod = rgb(253,251,172),
				LocalProperty = rgb(97,161,241),
				Nil = rgb(255,198,0),
				Bool = rgb(255,198,0),
				Function = rgb(248,109,124),
				Local = rgb(248,109,124),
				Self = rgb(248,109,124),
				FunctionName = rgb(253,251,172),
				Bracket = rgb(204,204,204)
			},
		},
		Window = {
			TitleOnMiddle = false,
			Transparency = .2
		},
		RemoteBlockWriteAttribute = false, -- writes attribute to remote instance if remote is blocked/unblocked
		ClassIcon = "NewDark",
		-- What available icons:
		-- > Vanilla3
		-- > Old
		-- > NewDark
	}
end)()

-- Vars
local Settings = DefaultSettings or {}
local Apps = {}
local env = {}

local service = setmetatable({},{__index = function(self,name)
	local serv = cloneref(game:GetService(name))
	self[name] = serv
	return serv
end})
local plr = service.Players.LocalPlayer or service.Players.PlayerAdded:wait()

local create = function(data)
	local insts = {}
	for i,v in pairs(data) do insts[v[1]] = Instance.new(v[2]) end

	for _,v in pairs(data) do
		for prop,val in pairs(v[3]) do
			if type(val) == "table" then
				insts[v[1]][prop] = insts[val[1]]
			else
				insts[v[1]][prop] = val
				if Main and Main.BindUIProperty and type(val)=="string" and (prop=="PlaceholderText" or (prop=="Text" and Main.IsFixedCaption(val))) then
					Main.BindUIProperty(insts[v[1]],prop,val)
				end
			end
		end
	end

	return insts[1]
end

local createSimple = function(class,props)
	local inst = Instance.new(class)
	for i,v in next,props do
		inst[i] = v
	end
	return inst
end

Main = (function()
	local Main = {}

	Main.ModuleList = {"Explorer","Properties","ScriptViewer","Console","SaveInstance","ModelViewer"}
	Main.Elevated = false
	Main.AllowDraggableOnMobile = true
	Main.MissingEnv = {}
	Main.Version = "2.2 + SIRE Mobile 1.4"
	Main.Mouse = plr:GetMouse()
	Main.AppControls = {}
	Main.Apps = Apps
	Main.MenuApps = {}
	Main.GitRepoName = "AZYsGithub/DexPlusPlus"

	Main.DisplayOrders = {
		SideWindow = 8,
		Window = 10,
		Menu = 100000,
		Core = 101000
	}
	
	--[[Main.LoadAdonisBypass = function()
		-- skidded off reddit :pensive:
		local getinfo = getinfo or debug.getinfo
		local DEBUG = false
		local Hooked = {}

		local Detected, Kill

		setthreadidentity(2)

		for i, v in getgc(true) do
			if typeof(v) == "table" then
				local DetectFunc = rawget(v, "Detected")
				local KillFunc = rawget(v, "Kill")

				if typeof(DetectFunc) == "function" and not Detected then
					Detected = DetectFunc

					local Old; Old = hookfunction(Detected, function(Action, Info, NoCrash)
						if Action ~= "_" then
							if DEBUG then
								warn(`Adonis AntiCheat flagged\nMethod: {Action}\nInfo: {Info}`)
							end
						end

						return true
					end)

					table.insert(Hooked, Detected)
				end

				if rawget(v, "Variables") and rawget(v, "Process") and typeof(KillFunc) == "function" and not Kill then
					Kill = KillFunc
					local Old; Old = hookfunction(Kill, function(Info)
						if DEBUG then
							warn(`Adonis AntiCheat tried to kill (fallback): {Info}`)
						end
					end)

					table.insert(Hooked, Kill)
				end
			end
		end

		local Old; Old = hookfunction(getrenv().debug.info, newcclosure(function(...)
			local LevelOrFunc, Info = ...

			if Detected and LevelOrFunc == Detected then
				if DEBUG then
					warn(`Adonis AntiCheat sanity check detected and broken`)
				end

				return coroutine.yield(coroutine.running())
			end

			return Old(...)
		end))
		-- setthreadidentity(9)
		setthreadidentity(7)
	end
	
	Main.LoadGCBypass = function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/secretisadev/Babyhamsta_Backup/refs/heads/main/Universal/Bypasses.lua", true))()
	end]]
	
	Main.GetRandomString = function()
		local output = ""
		for i = 2, 25 do
			output = output .. string.char(math.random(1,250))
		end
		
		return output
	end
	
	Main.SecureGui = function(gui)
		--warn("Secured: "..gui.Name)
		gui.Name = Main.GetRandomString()
		-- service already using cloneref
		if gethui then
			gui.Parent = gethui()
		elseif syn and syn.protect_gui then
			syn.protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protect_gui then
			protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protectgui then
			protectgui(gui)
			gui.Parent = service.CoreGui
		else
			if Main.Elevated then
				gui.Parent = service.CoreGui
			else
				gui.Parent = service.Players.LocalPlayer:WaitForChild("PlayerGui")
			end
		end
	end

	Main.GetInitDeps = function()
		return {
			Main = Main,
			Lib = Lib,
			Apps = Apps,
			Settings = Settings,

			API = API,
			RMD = RMD,
			env = env,
			service = service,
			plr = plr,
			create = create,
			createSimple = createSimple
		}
	end

	Main.Error = function(str)
		if rconsoleprint then
			rconsoleprint("DEX ERROR: "..tostring(str).."\n")
			wait(9e9)
		else
			error(str)
		end
	end

	Main.LoadModule = function(name)
		if Main.Elevated then -- If you don't have filesystem api then ur outta luck tbh
			local control

			if EmbeddedModules then -- Offline Modules
				control = EmbeddedModules[name]()

				-- TODO: Remove when open source
				if gethsfuncs then
					control = _G.moduleData
				end

				if not control then Main.Error("Missing Embedded Module: "..name) end
			elseif _G.DebugLoadModel then -- Load Debug Model File
				local model = Main.DebugModel
				if not model then model = oldgame:GetObjects(getsynasset("AfterModules.rbxm"))[1] end

				control = loadstring(model.Modules[name].Source)()
				print("Locally Loaded Module",name,control)
			else
				-- Get hash data
				local hashs = Main.ModuleHashData
				if not hashs then
					local s,hashDataStr = pcall(oldgame.HttpGet, game, "https://api.github.com/repos/"..Main.GitRepoName.."/ModuleHashs.dat")
					if not s then Main.Error("Failed to get module hashs") end

					local s,hashData = pcall(service.HttpService.JSONDecode,service.HttpService,hashDataStr)
					if not s then Main.Error("Failed to decode module hash JSON") end

					hashs = hashData
					Main.ModuleHashData = hashs
				end

				-- Check if local copy exists with matching hashs
				local hashfunc = (syn and syn.crypt.hash) or function() return "" end
				local filePath = "dex/ModuleCache/"..name..".lua"
				local s,moduleStr = pcall(env.readfile,filePath)

				if s and hashfunc(moduleStr) == hashs[name] then
					control = loadstring(moduleStr)()
				else
					-- Download and cache
					local s,moduleStr = pcall(oldgame.HttpGet, game, "https://api.github.com/repos/"..Main.GitRepoName.."/Modules/"..name..".lua")
					if not s then Main.Error("Failed to get external module data of "..name) end

					env.writefile(filePath,moduleStr)
					control = loadstring(moduleStr)()
				end
			end

			Main.AppControls[name] = control
			control.InitDeps(Main.GetInitDeps())

			local moduleData = control.Main()
			Apps[name] = moduleData
			return moduleData
		else
			local module = script:WaitForChild("Modules"):WaitForChild(name,2)
			if not module then Main.Error("CANNOT FIND MODULE "..name) end

			local control = require(module)
			Main.AppControls[name] = control
			control.InitDeps(Main.GetInitDeps())

			local moduleData = control.Main()
			Apps[name] = moduleData
			return moduleData
		end
	end

	Main.LoadModules = function()
		for i,v in pairs(Main.ModuleList) do
			local s,e = pcall(Main.LoadModule,v)
			if not s then
				Main.Error("FAILED LOADING " .. v .. " CAUSE " .. e)
			end
		end

		-- Init Major Apps and define them in modules
		Explorer = Apps.Explorer
		Properties = Apps.Properties
		ScriptViewer = Apps.ScriptViewer
		Console = Apps.Console
		SaveInstance = Apps.SaveInstance
		ModelViewer = Apps.ModelViewer
		Notebook = Apps.Notebook
		
		--SecretServicePanel = Apps.SecretServicePanel
		local appTable = {
			Explorer = Explorer,
			Properties = Properties,
			ScriptViewer = ScriptViewer,
			Console = Console,
			SaveInstance = SaveInstance,
			ModelViewer = ModelViewer,
			Notebook = Notebook,
			
			--SecretServicePanel = SecretServicePanel,
		}

		Main.AppControls.Lib.InitAfterMain(appTable)
		for i,v in pairs(Main.ModuleList) do
			local control = Main.AppControls[v]
			if control then
				control.InitAfterMain(appTable)
			end
		end
	end

	Main.InitEnv = function()
		setmetatable(env,{__newindex = function(self,name,func)
			if not func then Main.MissingEnv[#Main.MissingEnv+1] = name return end
			rawset(self,name,func)
		end})

		env.isonmobile = game:GetService("UserInputService").TouchEnabled
		
		env.loadstring = (pcall(loadstring,"local a = 1") and loadstring) or (game:GetService("RunService"):IsStudio() and script.Modules:FindFirstChild("Loadstring") and require(script.Modules:FindFirstChild("Loadstring")))

		-- file
		env.isfile = isfile
		env.isfolder = isfolder
		env.readfile = readfile
		env.writefile = writefile
		env.appendfile = appendfile
		env.makefolder = makefolder
		env.listfiles = listfiles
		env.loadfile = loadfile
		env.saveinstance = saveinstance or (function()
			--warn("No built-in saveinstance exists, using SynSaveInstance and wrapper...")
			if game:GetService("RunService"):IsStudio() then return function() error("Cannot run in Roblox Studio!") end end
			local Params = {
				RepoURL = "https://raw.githubusercontent.com/luau/SynSaveInstance/main/",
				SSI = "saveinstance",
			}
			local synsaveinstance = loadstring(oldgame:HttpGet(Params.RepoURL .. Params.SSI .. ".luau", true), Params.SSI)()
		
			local function wrappedsaveinstance(obj, filepath, options)
				options["FilePath"] = filepath
				--options["ReadMe"] = false
				options["Object"] = obj
				return synsaveinstance(options)
			end
			
			getgenv().saveinstance = wrappedsaveinstance
			return wrappedsaveinstance
		end)()
		
		env.parsefile = function(name)
			return tostring(name):gsub("[*\\?:<>|]+", ""):sub(1, 175)
		end

		-- debug
		env.getupvalues = debug.getupvalues or getupvalues or getupvals
		env.getconstants = debug.getconstants or getconstants or getconsts
		env.islclosure = islclosure or is_l_closure
		env.checkcaller = checkcaller
		env.getreg = getreg
		env.getgc = getgc
		
		-- hooks
		env.hookfunction = hookfunction
		env.hookmetamethod = hookmetamethod

		-- other
		env.getscriptbytecode = getscriptbytecode
		env.setfflag = setfflag
		env.protectgui = protect_gui or (syn and syn.protect_gui)
		env.gethui = gethui
		env.setclipboard = setclipboard
		env.getnilinstances = getnilinstances or get_nil_instances
		env.getloadedmodules = getloadedmodules
		
		env.isViableDecompileScript = function(obj)
			if obj:IsA("ModuleScript") then
				return true
			elseif obj:IsA("LocalScript") and (obj.RunContext == Enum.RunContext.Client or obj.RunContext == Enum.RunContext.Legacy) then
				return true
			elseif obj:IsA("Script") and obj.RunContext == Enum.RunContext.Client then
				return true
			end
			return false
		end
		env.request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
		
		env.decompile = decompile or (function()
			-- by lovrewe
			--warn("No built-in decompiler exists, using Konstant decompiler...")
			--assert(getscriptbytecode, "Exploit not supported.")
			
			if not env.getscriptbytecode then --[[warn('Konstant decompiler is not supported. "getscriptbytecode" is missing.')]] return end

			local API = "http://api.plusgiant5.com"

			local last_call = 0

			local request = env.request

			local function call(konstantType, scriptPath)
				local success, bytecode = pcall(env.getscriptbytecode, scriptPath)

				if (not success) then
					return `-- Failed to get script bytecode, error:\n\n--[[\n{bytecode}\n--]]`
				end

				local time_elapsed = os.clock() - last_call
				if time_elapsed <= .5 then
					task.wait(.5 - time_elapsed)
				end

				local httpResult = request({
					Url = API .. konstantType,
					Body = bytecode,
					Method = "POST",
					Headers = {
						["Content-Type"] = "text/plain"
					}
				})

				last_call = os.clock()

				if (httpResult.StatusCode ~= 200) then
					return `-- Error occurred while requesting Konstant API, error:\n\n--[[\n{httpResult.Body}\n--]]`
				else
					return httpResult.Body
				end
			end

			local function decompile(scriptPath)
				return call("/konstant/decompile", scriptPath)
			end

			getgenv().decompile = decompile
			
			env.decompile = decompile
			return decompile
		end)()

		if identifyexecutor then
			Main.Executor = identifyexecutor()
		end

		Main.GuiHolder = Main.Elevated and service.CoreGui or plr:FindFirstChildOfClass("PlayerGui")

		setmetatable(env,nil)
	end

	Main.IncompatibleTest = function()
		--[[local function incompatibleMessage(reason, tolerated)
			local msg = Instance.new("ScreenGui")
			msg.IgnoreGuiInset = true
			local t = Instance.new("TextLabel",msg)
			t.BackgroundColor3 = Color3.fromRGB(50,50,50)
			t.Position = UDim2.new(0,0,0,0)
			t.Size = UDim2.new(1,0,1,0)
			t.TextColor3 = Color3.new(1,1,1)
			t.TextWrapped = true
			t.TextScaled = true
			t.Text = "\n\n\n\n\n\n\n\nHello Skidsploit user,\nZinnia, Chillz and the Secret Service does not approve of Dex being used on your skidsploit.\nPlease consider getting something better.\n\nIncompatible Reason: "..reason.."\n\n\n\n\n\n\n\n"
			
			-- This sound wont work!!!
			local sound = Instance.new("Sound",msg)
			sound.SoundId = "rbxassetid://175964948"
			sound.Volume = 1
			sound.Looped = true
			sound.Playing = true
			
			if not tolerated then
				Lib.ShowGui(msg)
				
				if os and os.execute then pcall(os.execute,'explorer "https://weao.xyz"') end
				if pcall(game.GetService, game,"MessageBusService") and game:GetService("MessageBusService").Publish then pcall(game:GetService("MessageBusService").Publish, game:GetService("MessageBusService"), game:GetService("MessageBusService"):GetMessageId("Linking", "openURLRequest"), {url = 'explorer "https://weao.xyz"'}) end
			else
				warn(msg)
			end			
		end
		
																																													local yummy, evilList = "\105\100\101\110\116\105\102\121\101\120\101\99\117\116\111\114", { "\120\101\110\111", "\115\111\108\97\114\97", "\119\97\118\101" }
																																													if ggv and ggv()[yummy] then local wow = ggv()[yummy] if table.find(evilList, string.lower(wow)) then incompatibleMessage("\83\72\73\84\84\89\32\69\88\69\67\85\84\79\82") end end
																																													
		local t = {}
		t[1] = t
		local x = unpack(t) or incompatibleMessage("WRAPPER FAILED TO CYCLIC #1")
		if x[1] ~= t then incompatibleMessage("WRAPPER FAILED TO CYCLIC #2") end
		
		if game ~= workspace.Parent then
			incompatibleMessage("WRAPPER NO CACHE (game ≠ workspace.Parent)", true)
			game = workspace.Parent
		end
		
		if Main.Elevated and not loadstring("for i = 1,1 do continue end") then incompatibleMessage("CAN'T CONTINUE OR NO LOADSTRING")end
		
		local obj = newproxy(true)
		local mt = getmetatable(obj)
		mt.__index = function() incompatibleMessage("CAN'T NAMECALL (__index triggered instead of __namecall)") end
		mt.__namecall = function() end
		obj:No()
		
		local fEnv = setmetatable({zin = 5},{__index = getfenv()})
		local caller = function(f) f() end
		setfenv(caller,fEnv)
		caller(function() if not getfenv(2).zin then incompatibleMessage("RERU WILL BE FILING A LAWSUIT AGAINST YOU SOON") end end)
		
		local second = false
		coroutine.wrap(function() local start = tick() wait(5) if tick() - start < 0.1 or not second then incompatibleMessage("SKIDDED YIELDING") end end)()
		second = true]]
	end
	
	local function serialize(val)
		if typeof(val) == "Color3" then
			local serializedColor = {}
			serializedColor.R = val.R
			serializedColor.G = val.G
			serializedColor.B = val.B
			return serializedColor
		else
			return val
		end
	end
	
	local function deserialize(val)
		if typeof(val) == "table" then
			if val.R and val.G and val.B then
				return Color3.new(val.R, val.G, val.B)
			else
				return val
			end
		else
			return val
		end
	end
	
	Main.ExportSettings = function()
		local rawData = Settings or DefaultSettings

		local function recur(tbl)
			local newTbl = {}
			for i, v in pairs(tbl) do
				if typeof(v) == "table" then
					newTbl[i] = recur(v)
				else
					newTbl[i] = serialize(v)
				end
			end
			return newTbl
		end

		-- serialize color3 sebelum encode
		local serializedData = recur(rawData)

		local s, json = pcall(service.HttpService.JSONEncode, service.HttpService, serializedData)
		if s and json then
			return json
		end
	end


	--warn(Main.ExportSettings())

	Main.LoadSettings = function()
		local s, data = pcall(env.readfile or error, "DexSettings.json")
		if s and data and data ~= "" then
			local s, decoded = pcall(service.HttpService.JSONDecode, service.HttpService, data)
			if s and decoded then

				local function recur(tbl)
					local newTbl = {}
					for i, v in pairs(tbl) do
						if typeof(v) == "table" then
							newTbl[i] = deserialize(recur(v))
						else
							newTbl[i] = deserialize(v)
						end
					end
					return newTbl
				end

				local deserializedData = recur(decoded)
				for k, v in pairs(deserializedData) do
					Settings[k] = v
				end

			else
				warn("failed to decode settings json")
			end
		else
			Main.ResetSettings()
		end
	end

	
	

	Main.ResetSettings = function()
		local function recur(t,res)
			for set,val in pairs(t) do
				if type(val) == "table" and val._Recurse then
					if type(res[set]) ~= "table" then
						res[set] = {}
					end
					recur(val,res[set])
				else
					res[set] = val
				end
			end
			return res
		end
		recur(DefaultSettings,Settings)
	end

	Main.FetchAPI = function(callbackiflong, callbackiftoolong, XD)
		local downloaded = false
		local api,rawAPI
		if Main.Elevated then
			if Main.LocalDepsUpToDate() then
				local localAPI = Lib.ReadFile("dex/rbx_api.dat")
				if localAPI then 
					rawAPI = localAPI
				else
					Main.DepsVersionData[1] = ""
				end
			end
			task.spawn(function()
				task.wait(10)
				if not downloaded and callbackiflong then callbackiflong() end

				task.wait(20) -- 30
				if not downloaded and callbackiftoolong then callbackiftoolong() end

				task.wait(30) -- 60
				if not downloaded and XD then XD() end
			end)
			-- lmfao async makes it work to load big file
			rawAPI = rawAPI or game:HttpGet("http://setup.roblox.com/"..Main.RobloxVersion.."-API-Dump.json")
		else
			if script:FindFirstChild("API") then
				rawAPI = require(script.API)
			else
				error("NO API EXISTS")
			end
		end
		downloaded = true
		
		Main.RawAPI = rawAPI
		api = service.HttpService:JSONDecode(rawAPI)

		local classes,enums = {},{}
		local categoryOrder,seenCategories = {},{}

		local function insertAbove(t,item,aboveItem)
			local findPos = table.find(t,item)
			if not findPos then return end
			table.remove(t,findPos)

			local pos = table.find(t,aboveItem)
			if not pos then return end
			table.insert(t,pos,item)
		end

		for _,class in pairs(api.Classes) do
			local newClass = {}
			newClass.Name = class.Name
			newClass.Superclass = class.Superclass
			newClass.Properties = {}
			newClass.Functions = {}
			newClass.Events = {}
			newClass.Callbacks = {}
			newClass.Tags = {}

			if class.Tags then for c,tag in pairs(class.Tags) do newClass.Tags[tag] = true end end
			for __,member in pairs(class.Members) do
				local newMember = {}
				newMember.Name = member.Name
				newMember.Class = class.Name
				newMember.Security = member.Security
				newMember.Tags ={}
				if member.Tags then for c,tag in pairs(member.Tags) do newMember.Tags[tag] = true end end

				local mType = member.MemberType
				if mType == "Property" then
					local propCategory = member.Category or "Other"
					propCategory = propCategory:match("^%s*(.-)%s*$")
					if not seenCategories[propCategory] then
						categoryOrder[#categoryOrder+1] = propCategory
						seenCategories[propCategory] = true
					end
					newMember.ValueType = member.ValueType
					newMember.Category = propCategory
					newMember.Serialization = member.Serialization
					table.insert(newClass.Properties,newMember)
				elseif mType == "Function" then
					newMember.Parameters = {}
					newMember.ReturnType = member.ReturnType.Name
					for c,param in pairs(member.Parameters) do
						table.insert(newMember.Parameters,{Name = param.Name, Type = param.Type.Name})
					end
					table.insert(newClass.Functions,newMember)
				elseif mType == "Event" then
					newMember.Parameters = {}
					for c,param in pairs(member.Parameters) do
						table.insert(newMember.Parameters,{Name = param.Name, Type = param.Type.Name})
					end
					table.insert(newClass.Events,newMember)
				end
			end

			classes[class.Name] = newClass
		end

		for _,class in pairs(classes) do
			class.Superclass = classes[class.Superclass]
		end

		for _,enum in pairs(api.Enums) do
			local newEnum = {}
			newEnum.Name = enum.Name
			newEnum.Items = {}
			newEnum.Tags = {}

			if enum.Tags then for c,tag in pairs(enum.Tags) do newEnum.Tags[tag] = true end end
			for __,item in pairs(enum.Items) do
				local newItem = {}
				newItem.Name = item.Name
				newItem.Value = item.Value
				table.insert(newEnum.Items,newItem)
			end

			enums[enum.Name] = newEnum
		end

		local function getMember(class,member)
			if not classes[class] or not classes[class][member] then return end
			local result = {}

			local currentClass = classes[class]
			while currentClass do
				for _,entry in pairs(currentClass[member]) do
					result[#result+1] = entry
				end
				currentClass = currentClass.Superclass
			end

			table.sort(result,function(a,b) return a.Name < b.Name end)
			return result
		end

		insertAbove(categoryOrder,"Behavior","Tuning")
		insertAbove(categoryOrder,"Appearance","Data")
		insertAbove(categoryOrder,"Attachments","Axes")
		insertAbove(categoryOrder,"Cylinder","Slider")
		insertAbove(categoryOrder,"Localization","Jump Settings")
		insertAbove(categoryOrder,"Surface","Motion")
		insertAbove(categoryOrder,"Surface Inputs","Surface")
		insertAbove(categoryOrder,"Part","Surface Inputs")
		insertAbove(categoryOrder,"Assembly","Surface Inputs")
		insertAbove(categoryOrder,"Character","Controls")
		categoryOrder[#categoryOrder+1] = "Unscriptable"
		categoryOrder[#categoryOrder+1] = "Attributes"

		local categoryOrderMap = {}
		for i = 1,#categoryOrder do
			categoryOrderMap[categoryOrder[i]] = i
		end

		return {
			Classes = classes,
			Enums = enums,
			CategoryOrder = categoryOrderMap,
			GetMember = getMember
		}
	end

	Main.FetchRMD = function()
		local rawXML
		if Main.Elevated then
			if Main.LocalDepsUpToDate() then
				local localRMD = Lib.ReadFile("dex/rbx_rmd.dat")
				if localRMD then 
					rawXML = localRMD
				else
					Main.DepsVersionData[1] = ""
				end
			end
			rawXML = rawXML or game:HttpGet("https://raw.githubusercontent.com/CloneTrooper1019/Roblox-Client-Tracker/roblox/ReflectionMetadata.xml")
		else
			if script:FindFirstChild("RMD") then
				rawXML = require(script.RMD)
			else
				error("NO RMD EXISTS")
			end
		end
		Main.RawRMD = rawXML
		local parsed = Lib.ParseXML(rawXML)
		local classList = parsed.children[1].children[1].children
		local enumList = parsed.children[1].children[2].children
		local propertyOrders = {}

		local classes,enums = {},{}
		for _,class in pairs(classList) do
			local className = ""
			for _,child in pairs(class.children) do
				if child.tag == "Properties" then
					local data = {Properties = {}, Functions = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					className = data.Name
					classes[className] = data
				elseif child.attrs.class == "ReflectionMetadataProperties" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								if data.PropertyOrder then
									local orders = propertyOrders[className]
									if not orders then orders = {} propertyOrders[className] = orders end
									orders[data.Name] = tonumber(data.PropertyOrder)
								end
								classes[className].Properties[data.Name] = data
							end
						end
					end
				elseif child.attrs.class == "ReflectionMetadataFunctions" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								classes[className].Functions[data.Name] = data
							end
						end
					end
				end
			end
		end

		for _,enum in pairs(enumList) do
			local enumName = ""
			for _,child in pairs(enum.children) do
				if child.tag == "Properties" then
					local data = {Items = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					enumName = data.Name
					enums[enumName] = data
				elseif child.attrs.class == "ReflectionMetadataEnumItem" then
					local data = {}
					if child.children[1].tag == "Properties" then
						local props = child.children[1].children
						for _,prop in pairs(props) do
							local name = prop.attrs.name
							name = name:sub(1,1):upper()..name:sub(2)
							data[name] = prop.children[1].text
						end
						enums[enumName].Items[data.Name] = data
					end
				end
			end
		end

		return {Classes = classes, Enums = enums, PropertyOrders = propertyOrders}
	end

	Main.ShowGui = Main.SecureGui

	Main.CreateIntro = function(initStatus)
		return MobileStartupCard.create(Main.ShowGui,initStatus)
	end

	local languageBindings = setmetatable({}, {__mode="k"})
	local function getLanguage()
		local lang=Settings.UILanguage
		return (lang=="PT" or lang=="ES") and lang or "EN"
	end
	Main.GetUILanguage = getLanguage
	Main.DisplayPropertyName = function(key)
		local translated=MobileLanguage.translate(getLanguage(),key)
		if translated~=key then return translated end
		return MobileLanguage.displayName(getLanguage(),key,false)
	end
	Main.DisplayObjectName = function(obj)
		local raw=tostring(obj)
		local ok,root=pcall(function() return obj.Parent==game or obj==game end)
		return MobileLanguage.displayName(getLanguage(),raw,not ok or root)
	end
	Main.UIText = function(key) return MobileLanguage.translate(getLanguage(),key) end
	Main.BindUIText = function(obj,key)
		if type(obj)=="table" then obj=obj.Gui end
		if not obj then return end
		languageBindings[obj]={key=key,prop="Text"}
		obj.Text=Main.UIText(key)
	end
	local fixedCaptions={ ["Basic Colors"]=true,["Custom Colors (RC = Set)"]=true,["More Colors"]=true,["Red:"]=true,["Green:"]=true,["Blue:"]=true,["Hue:"]=true,["Sat:"]=true,["Val:"]=true,Color=true,Envelope=true,Time=true,Value=true,Reset=true,Delete=true,OK=true, ["Add Attribute"]=true }
	Main.IsFixedCaption=function(key) return fixedCaptions[key]==true end
	Main.BindUIProperty = function(obj,prop,key)
		if not MobileLanguage.has(key) then return end
		if prop=="Text" and obj:IsA("TextBox") then return end
		languageBindings[obj]={key=key,prop=prop}
		obj[prop]=Main.UIText(key)
	end
	Main.CycleLanguage = function()
		local language=MobileLanguage.next(getLanguage())
		Settings.UILanguage=language
		for obj,b in pairs(languageBindings) do if obj.Parent then obj[b.prop]=Main.UIText(b.key) end end
		if Explorer and Explorer.Update then pcall(function() Explorer.Update(); Explorer.Refresh() end) end
		if Properties and Properties.Update then pcall(function() Properties.Update(); Properties.Refresh() end) end
		if ScriptViewer and ScriptViewer.RefreshLanguage then ScriptViewer.RefreshLanguage() end
		if env.writefile then pcall(function() env.writefile("DexSettings.json",Main.ExportSettings()) end) end
		return language
	end

	Main.CreateApp = function(data)
		if Main.MenuApps[data.Name] then return end -- TODO: Handle conflict
		local control = {}

		local app = Main.AppTemplate:Clone()

		local iconIndex = data.Icon
		if data.IconMap and iconIndex then
			if type(iconIndex) == "number" then
				data.IconMap:Display(app.Main.Icon,iconIndex)
			elseif type(iconIndex) == "string" then
				data.IconMap:DisplayByKey(app.Main.Icon,iconIndex)
			end
		elseif type(iconIndex) == "string" then
			app.Main.Icon.Image = iconIndex
		else
			app.Main.Icon.Image = ""
		end

		local function updateState()
			app.Main.BackgroundTransparency = data.Open and 0 or (Lib.CheckMouseInGui(app.Main) and 0 or 1)
			app.Main.Highlight.Visible = data.Open
		end

		local function enable(silent)
			if data.Open then return end
			data.Open = true
			updateState()
			if not silent then
				if data.Window then data.Window:Show() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		local function disable(silent)
			if not data.Open then return end
			data.Open = false
			updateState()
			if not silent then
				if data.Window then data.Window:Hide() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		updateState()

		local ySize = service.TextService:GetTextSize(data.Name,14,Enum.Font.SourceSans,Vector2.new(62,999999)).Y
		app.Main.Size = UDim2.new(1,0,0,math.clamp(46+ySize,60,74))
		Main.BindUIText(app.Main.AppName,data.Name)

		app.Main.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				app.Main.BackgroundTransparency = 0
				app.Main.BackgroundColor3 = Settings.Theme.ButtonHover
			end
		end)
		

		app.Main.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				app.Main.BackgroundTransparency = data.Open and 0 or 1
				app.Main.BackgroundColor3 = Settings.Theme.Button
			end
		end)

		app.Main.MouseButton1Click:Connect(function()
			if data.Open then disable() else enable() end
		end)

		local window = data.Window
		if window then
			window.OnActivate:Connect(function() enable(true) end)
			window.OnDeactivate:Connect(function() disable(true) end)
		end

		app.Visible = true
		app.Parent = Main.AppsContainer
		Main.AppsFrame.CanvasSize = UDim2.new(0,0,0,Main.AppsContainerGrid.AbsoluteCellCount.Y*82 + 8)

		control.Enable = enable
		control.Disable = disable
		Main.MenuApps[data.Name] = control
		return control
	end

	Main.SetMainGuiOpen = function(val)
		Main.MainGuiOpen = val

		Main.MainGui.OpenButton.Text = val and Main.UIText("Close") or "Dex++"
		if val then Main.MainGui.OpenButton.MainFrame.Visible = true end
		Main.MainGui.OpenButton.MainFrame:TweenSize(val and UDim2.new(0,224,0,200) or UDim2.new(0,0,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.2,true)
		--Main.MainGui.OpenButton.BackgroundTransparency = val and 0 or (Lib.CheckMouseInGui(Main.MainGui.OpenButton) and 0 or 0.2)
		service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = val and 0 or (Lib.CheckMouseInGui(Main.MainGui.OpenButton) and 0 or 0.2)}):Play()

		if Main.MainGuiMouseEvent then Main.MainGuiMouseEvent:Disconnect() end

		if not val then
			local startTime = tick()
			Main.MainGuiCloseTime = startTime
			coroutine.wrap(function()
				Lib.FastWait(0.2)
				if not Main.MainGuiOpen and startTime == Main.MainGuiCloseTime then Main.MainGui.OpenButton.MainFrame.Visible = false end
			end)()
		else
			Main.MainGuiMouseEvent = service.UserInputService.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton.MainFrame) then

					Main.SetMainGuiOpen(false)
				end
			end)
		end
	end

	Main.CreateMainGui = function()
		local gui = create({
			{1,"ScreenGui",{IgnoreGuiInset=true,Name="MainMenu",}},
			{2,"TextButton",{AnchorPoint=Vector2.new(0.5,0),AutoButtonColor=false,BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,Font=4,Name="OpenButton",Parent={1},Position=UDim2.new(0.5,0,0,2),Size=UDim2.new(0,55,0,32),Text="Dex++",TextColor3=Color3.new(1,1,1),TextSize=16,TextTransparency=0.20000000298023,}},
			{3,"UICorner",{CornerRadius=UDim.new(0,4),Parent={2},}},
			{4,"Frame",{AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),ClipsDescendants=true,Name="MainFrame",Parent={2},Position=UDim2.new(0.5,0,1,-4),Size=UDim2.new(0,224,0,200),}},
			{5,"UICorner",{CornerRadius=UDim.new(0,4),Parent={4},}},
			{6,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),Name="BottomFrame",Parent={4},Position=UDim2.new(0,0,1,-24),Size=UDim2.new(1,0,0,24),}},
			{7,"UICorner",{CornerRadius=UDim.new(0,4),Parent={6},}},
			{8,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderSizePixel=0,Name="CoverFrame",Parent={6},Size=UDim2.new(1,0,0,4),}},
			{9,"Frame",{BackgroundColor3=Color3.new(0.1294117718935,0.1294117718935,0.1294117718935),BorderSizePixel=0,Name="Line",Parent={8},Position=UDim2.new(0,0,0,-1),Size=UDim2.new(1,0,0,1),}},
			{10,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Settings",Parent={6},Position=UDim2.new(1,-48,0,0),Size=UDim2.new(0,24,1,0),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{11,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6578871732",ImageTransparency=0.20000000298023,Name="Icon",Parent={10},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),}},
			{12,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Information",Parent={6},Position=UDim2.new(1,-24,0,0),Size=UDim2.new(0,24,1,0),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{13,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6578933307",ImageTransparency=0.20000000298023,Name="Icon",Parent={12},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),}},
			{14,"ScrollingFrame",{Active=true,AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderColor3=Color3.new(0.1294117718935,0.1294117718935,0.1294117718935),BorderSizePixel=0,Name="AppsFrame",Parent={4},Position=UDim2.new(0.5,0,0,0),ScrollBarImageColor3=Color3.new(0,0,0),ScrollBarThickness=4,Size=UDim2.new(0,222,1,-25),}},
			{15,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Container",Parent={14},Position=UDim2.new(0,7,0,8),Size=UDim2.new(1,-14,0,2),}},
			{16,"UIGridLayout",{CellSize=UDim2.new(0,66,0,74),Parent={15},SortOrder=2,}},
			{17,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="App",Parent={1},Size=UDim2.new(0,100,0,100),Visible=false,}},
			{18,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderSizePixel=0,Font=3,Name="Main",Parent={17},Size=UDim2.new(1,0,0,60),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
			{19,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6579106223",ImageRectSize=Vector2.new(32,32),Name="Icon",Parent={18},Position=UDim2.new(0.5,-16,0,4),ScaleType=4,Size=UDim2.new(0,32,0,32),}},
			{20,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="AppName",Parent={18},Position=UDim2.new(0,2,0,38),Size=UDim2.new(1,-4,1,-40),Text="Explorer",TextColor3=Color3.new(1,1,1),TextSize=14,TextTransparency=0.10000000149012,TextTruncate=1,TextWrapped=true,TextYAlignment=0,}},
			{21,"Frame",{BackgroundColor3=Color3.new(0,0.66666668653488,1),BorderSizePixel=0,Name="Highlight",Parent={18},Position=UDim2.new(0,0,1,-2),Size=UDim2.new(1,0,0,2),}},
		})
		Main.MainGui = gui
		Main.AppsFrame = gui.OpenButton.MainFrame.AppsFrame
		Main.AppsContainer = Main.AppsFrame.Container
		Main.AppsContainerGrid = Main.AppsContainer.UIGridLayout
		Main.AppTemplate = gui.App
		Main.MainGuiOpen = false

		local openButton = gui.OpenButton
		openButton.BackgroundTransparency = 0.2
		openButton.MainFrame.Size = UDim2.new(0,0,0,0)
		openButton.MainFrame.Visible = false
		openButton.MouseButton1Click:Connect(function()
			Main.SetMainGuiOpen(not Main.MainGuiOpen)
		end)

		openButton.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = 0}):Play()
			end
		end)

		openButton.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = Main.MainGuiOpen and 0 or 0.2}):Play()
			end
		end)
		
		local infoDexIntro, isInfoCD
		
		local languageButton = openButton.MainFrame.BottomFrame.Settings
		languageButton.Visible = true
		languageButton.Icon.Visible = false
		languageButton.Size = UDim2.new(0,48,1,0)
		languageButton.Position = UDim2.new(1,-76,0,0)
		languageButton.Text = getLanguage()
		languageButton.Activated:Connect(function()
			languageButton.Text = Main.CycleLanguage()
			Main.MainGui.OpenButton.Text = Main.MainGuiOpen and Main.UIText("Close") or "Dex++"
		end)
		
		openButton.MainFrame.BottomFrame.Information.MouseButton1Click:Connect(function()
			local duration = 1
			local Infos = {
				"Contributors >>",
				"Toon (IY Dex and PRs)",
				"Moon (Dex)",
				"Cazan (3D Preview)",
			}
			
			if isInfoCD then return end
			isInfoCD = true
			if not infoDexIntro then
				infoDexIntro = Main.CreateIntro("Running")
				
				coroutine.wrap(function()
					while infoDexIntro do
						for i,text in Infos do
							if not infoDexIntro then break end
							infoDexIntro.SetProgress(text,(1 / #Infos) * i)
							task.wait(duration)
						end
					end
				end)()
				
				Lib.FastWait(1.5)
				isInfoCD = false
			else
				coroutine.wrap(function()
					infoDexIntro.Close()
					infoDexIntro = nil
					
					Lib.FastWait(1.5)
					isInfoCD = false
				end)()
			end
		end)

		-- Create Main Apps
		Main.CreateApp({Name = "Explorer", IconMap = Main.LargeIcons, Icon = "Explorer", Open = true, Window = Explorer.Window})

		Main.CreateApp({Name = "Properties", IconMap = Main.LargeIcons, Icon = "Properties", Open = true, Window = Properties.Window})

		local cptsOnMouseClick = nil
		Main.CreateApp({Name = "Click part to select", IconMap = Main.LargeIcons, Icon = 6, OnClick = function(callback)
			if callback then
				local mouse = Main.Mouse
				cptsOnMouseClick = mouse.Button1Down:Connect(function()
					pcall(function()
						local object = mouse.Target
						if nodes[object] then
							selection:Set(nodes[object])
							Explorer.ViewNode(nodes[object])
						end
					end)
				end)
			else if cptsOnMouseClick ~= nil then cptsOnMouseClick:Disconnect() cptsOnMouseClick = nil end end
		end})

		Main.CreateApp({Name = "Notepad", IconMap = Main.LargeIcons, Icon = "Script_Viewer", Window = ScriptViewer.Window})
		
		Main.CreateApp({Name = "Console", IconMap = Main.LargeIcons, Icon = "Output", Window = Console.Window})
		
		Main.CreateApp({Name = "Save Instance", IconMap = Main.LargeIcons, Icon = "Watcher", Window = SaveInstance.Window})
		
		Main.CreateApp({Name = "3D Viewer", IconMap = Explorer.LegacyClassIcons, Icon = 54, Window = ModelViewer.Window})

		--Main.CreateApp({Name = "Secret Service Panel", IconMap = Main.LargeIcons, Icon = "Output", Window = SecretServicePanel.Window})


		Lib.ShowGui(gui)
	end

	Main.SetupFilesystem = function()
		if not env.writefile or not env.makefolder then return end

		local writefile,makefolder = env.writefile,env.makefolder

		makefolder("dex")
		makefolder("dex/assets")
		makefolder("dex/saved")
		makefolder("dex/plugins")
		makefolder("dex/ModuleCache")
	end

	Main.LocalDepsUpToDate = function()
		return Main.DepsVersionData and Main.ClientVersion == Main.DepsVersionData[1]
	end

	Main.Init = function()
		Main.Elevated = pcall(function() local a = game:GetService("CoreGui"):GetFullName() end)
		
		if writefile and isfile and not isfile("DexSettings.json") then
			writefile("DexSettings.json", Main.ExportSettings())
		end
		
		Main.InitEnv()
		Main.LoadSettings()
		if service.UserInputService.TouchEnabled and Settings.Window then Settings.Window.Transparency=0 end
		Main.SetupFilesystem()

		-- Load Lib
		local intro = Main.CreateIntro("Initializing Library")
		Lib = Main.LoadModule("Lib")
		Lib.FastWait()

		-- Init other stuff
		Main.IncompatibleTest()

		-- Init icons
		Main.MiscIcons = Lib.IconMap.new("rbxassetid://6511490623",256,256,16,16)
		Main.MiscIcons:SetDict({
			Reference = 0,             Cut = 1,                         Cut_Disabled = 2,      Copy = 3,               Copy_Disabled = 4,    Paste = 5,                Paste_Disabled = 6,
			Delete = 7,                Delete_Disabled = 8,             Group = 9,             Group_Disabled = 10,    Ungroup = 11,         Ungroup_Disabled = 12,    TeleportTo = 13,
			Rename = 14,               JumpToParent = 15,               ExploreData = 16,      Save = 17,              CallFunction = 18,    CallRemote = 19,          Undo = 20,
			Undo_Disabled = 21,        Redo = 22,                       Redo_Disabled = 23,    Expand_Over = 24,       Expand = 25,          Collapse_Over = 26,       Collapse = 27,
			SelectChildren = 28,       SelectChildren_Disabled = 29,    InsertObject = 30,     ViewScript = 31,        AddStar = 32,         RemoveStar = 33,          Script_Disabled = 34,
			LocalScript_Disabled = 35, Play = 36,                       Pause = 37,            Rename_Disabled = 38,   Empty = 1000
		})
		Main.LargeIcons = Lib.IconMap.new("rbxassetid://6579106223",256,256,32,32)
		Main.LargeIcons:SetDict({
			Explorer = 0, Properties = 1, Script_Viewer = 2, Watcher = 3, Output = 4
		})
		
		--[[ Loading bypasses
		intro.SetProgress("Loading Adonis Bypass",0.1)
		pcall(Main.LoadAdonisBypass)
		
		intro.SetProgress("Loading GC Bypass",0.2)
		pcall(Main.LoadGCBypass)]]

		-- Fetch version if needed
		intro.SetProgress("Fetching Roblox Version",0.3)
		if Main.Elevated then
			local fileVer = Lib.ReadFile("dex/deps_version.dat")
			Main.ClientVersion = Version()
			if fileVer then
				Main.DepsVersionData = string.split(fileVer,"\n")
				if Main.LocalDepsUpToDate() then
					Main.RobloxVersion = Main.DepsVersionData[2]
				end
			end
			
			Main.RobloxVersion = Main.RobloxVersion or oldgame:HttpGet("https://clientsettings.roblox.com/v2/client-version/WindowsStudio64/channel/LIVE"):match("(version%-[%w]+)")
		end

		-- Fetch external deps
		intro.SetProgress("Fetching API",0.35)
		API = Main.FetchAPI(
			function()
				intro.SetProgress("Downloading API definitions",0.4)
			end,
			function()
				intro.SetProgress("Downloading API definitions",0.45)
			end,
			function()
				intro.SetProgress("Still downloading API definitions",0.475)
			end
		)
		Lib.FastWait()
		intro.SetProgress("Fetching RMD",0.5)
		RMD = Main.FetchRMD()
		Lib.FastWait()

		-- Save external deps locally if needed
		if Main.Elevated and env.writefile and not Main.LocalDepsUpToDate() then
			env.writefile("dex/deps_version.dat",Main.ClientVersion.."\n"..Main.RobloxVersion)
			env.writefile("dex/rbx_api.dat",Main.RawAPI)
			env.writefile("dex/rbx_rmd.dat",Main.RawRMD)
		end

		-- Load other modules
		intro.SetProgress("Loading Modules",0.75)
		Main.AppControls.Lib.InitDeps(Main.GetInitDeps()) -- Missing deps now available
		Main.LoadModules()
		Lib.FastWait()

		-- Init other modules
		intro.SetProgress("Initializing Modules",0.9)
		Explorer.Init()
		Properties.Init()
		ScriptViewer.Init()
		Console.Init()
		SaveInstance.Init()
		ModelViewer.Init()
		
		--SecretServicePanel.Init()
		
		Lib.FastWait()

		-- Done
		intro.SetProgress("Complete",1)
		coroutine.wrap(function()
			Lib.FastWait(1.25)
			intro.Close()
		end)()

		-- Init window system, create main menu, show explorer and properties
		Lib.Window.Init()
		Main.CreateMainGui()
		Explorer.Window:Show({Align = "right", Pos = 1, Size = 0.5, Silent = true})
		Properties.Window:Show({Align = "right", Pos = 2, Size = 0.5, Silent = true})
		
		Lib.DeferFunc(function() Lib.Window.ToggleSide("right") end)
	end

	return Main
end)()

-- Start
Main.Init()

--for i,v in pairs(Main.MissingEnv) do print(i,v) end