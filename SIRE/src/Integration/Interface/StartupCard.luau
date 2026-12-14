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
