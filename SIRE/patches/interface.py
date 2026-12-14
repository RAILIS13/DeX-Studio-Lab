from .common import once,section

def patch(text,root):
    modules=''
    for name in ['StartupCard','LanguageCatalog','ObjectVocabulary','Language']:
        modules+='local '+(name if name in ('LanguageCatalog','ObjectVocabulary') else 'Mobile'+name)+' = (function()\n'+(root/'src/Integration/Interface'/(name+'.luau')).read_text()+'\nend)()\n'
    text=modules+'\n'+text
    text=once(text,'Main.Version = "2.2"','Main.Version = "2.2 + SIRE Mobile 1.4"')
    text=once(text,'\tMain.CreateApp = function(data)', '''	local languageBindings = setmetatable({}, {__mode="k"})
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

	Main.CreateApp = function(data)''')
    text=section(text,'\tMain.CreateIntro = function','\tlocal languageBindings', '''	Main.CreateIntro = function(initStatus)
		return MobileStartupCard.create(Main.ShowGui,initStatus)
	end

''')
    text=once(text,'app.Main.AppName.Text = data.Name','Main.BindUIText(app.Main.AppName,data.Name)')
    text=once(text,'Main.MainGui.OpenButton.Text = val and "Close" or "Dex++"','Main.MainGui.OpenButton.Text = val and Main.UIText("Close") or "Dex++"')
    text=once(text,'openButton.MainFrame.BottomFrame.Settings.Visible = false -- hide it for now','''local languageButton = openButton.MainFrame.BottomFrame.Settings
		languageButton.Visible = true
		languageButton.Icon.Visible = false
		languageButton.Size = UDim2.new(0,48,1,0)
		languageButton.Position = UDim2.new(1,-76,0,0)
		languageButton.Text = getLanguage()
		languageButton.Activated:Connect(function()
			languageButton.Text = Main.CycleLanguage()
			Main.MainGui.OpenButton.Text = Main.MainGuiOpen and Main.UIText("Close") or "Dex++"
		end)''')
    text=once(text,'Main.LoadSettings()\n\t\t\n\t\tMain.SetupFilesystem()','Main.LoadSettings()\n\t\tif service.UserInputService.TouchEnabled and Settings.Window then Settings.Window.Transparency=0 end\n\t\tMain.SetupFilesystem()')
    text=text.replace('Fetching API, Please Wait Due To Huge API File To Download.','Downloading API definitions').replace('Fetching API, LOL STILL DOWNlOADING? bad wifi xD','Still downloading API definitions').replace('Fetching API, Please Wait.','Downloading API definitions')
    text=once(text,'insts[v[1]][prop] = val','insts[v[1]][prop] = val\n\t\t\t\tif Main and Main.BindUIProperty and type(val)=="string" and (prop=="PlaceholderText" or (prop=="Text" and Main.IsFixedCaption(val))) then\n\t\t\t\t\tMain.BindUIProperty(insts[v[1]],prop,val)\n\t\t\t\tend')
    text=text.replace('for i,v in next,props do inst[i] = v end','for i,v in next,props do\n\t\tinst[i] = v\n\t\tif Main and Main.BindUIProperty and type(v)=="string" and (i=="PlaceholderText" or (i=="Text" and Main.IsFixedCaption(v))) then Main.BindUIProperty(inst,i,v) end\n\tend',1)
    return text
