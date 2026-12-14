local function createWidgets()
    local palette={bg=Color3.fromRGB(20,24,32),panel=Color3.fromRGB(32,38,49),text=Color3.fromRGB(234,240,249),muted=Color3.fromRGB(163,181,201),accent=Color3.fromRGB(38,119,190)}
    local function new(class,host,props)
        local obj=Instance.new(class)
        for k,v in pairs(props or {}) do obj[k]=v end
        obj.Parent=host; return obj
    end
    local function corner(obj) new('UICorner',obj,{CornerRadius=UDim.new(0,7)}) end
    local function label(host,text,size)
        return new('TextLabel',host,{BackgroundTransparency=1,Text=text,TextColor3=palette.text,Font=Enum.Font.Gotham,TextSize=size or 14,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
    end
    local function button(host,text,callback)
        local b=new('TextButton',host,{BackgroundColor3=palette.panel,TextColor3=palette.text,Font=Enum.Font.GothamMedium,TextSize=13,Text=text,AutoButtonColor=true}); corner(b); b.Activated:Connect(callback); return b
    end
    return {palette=palette,new=new,corner=corner,label=label,button=button}
end
return createWidgets
