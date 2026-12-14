local Selection=game:GetService('Selection')
local ScriptEditorService=game:GetService('ScriptEditorService')
local bar=plugin:CreateToolbar('DeX Studio Lab')
local toggle=bar:CreateButton('DeX Studio Lab','Open local source analysis','')
local info=DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,520,620,300,300)
local widget=plugin:CreateDockWidgetPluginGui('DeXStudioLab_v1',info)
widget.Title='DeX Studio Lab'
mount(widget,Analyzer,{
    close=function() widget.Enabled=false end,
    loadProfile=function() return plugin:GetSetting('SIRE_V4_NamingPreferences') end,
    saveProfile=function(profile) plugin:SetSetting('SIRE_V4_NamingPreferences',profile) end,
    roots=function() return Selection:Get() end,
    readSource=function(selected)
        local obj=selected
        if not obj or not obj:IsA('LuaSourceContainer') then obj=Selection:Get()[1] end
        if obj and obj:IsA('LuaSourceContainer') then return ScriptEditorService:GetEditorSource(obj) end
    end,
})
toggle.Click:Connect(function() widget.Enabled=not widget.Enabled end)
