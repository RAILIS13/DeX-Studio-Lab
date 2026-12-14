-- Responsive startup presentation. Existing GUI mount function is supplied by caller.
local Startup={}
local changes={"[UI] Original windows retained", "[Input] Owned touch; hold + drag", "[SIRE] Verified inline name recovery", "[Copy] Ordered clipboard batches", "[UI] Expanded EN / PT / ES localization"}
function Startup.create(mount, initial)
    local gui=Instance.new('ScreenGui'); gui.Name='DeXStartup'; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false
    local card=Instance.new('Frame',gui); card.AnchorPoint=Vector2.new(.5,.5); card.Position=UDim2.fromScale(.5,.5); card.Size=UDim2.new(.9,0,0,218); card.BackgroundColor3=Color3.fromRGB(21,27,36); card.BorderSizePixel=0
    local limit=Instance.new('UISizeConstraint',card); limit.MaxSize=Vector2.new(430,218)
    local corner=Instance.new('UICorner',card); corner.CornerRadius=UDim.new(0,12)
    local stroke=Instance.new('UIStroke',card); stroke.Color=Color3.fromRGB(62,88,115)
    local function label(y,h,text,size,color)
        local l=Instance.new('TextLabel',card); l.BackgroundTransparency=1; l.Position=UDim2.new(0,16,0,y); l.Size=UDim2.new(1,-32,0,h); l.Text=text; l.TextSize=size; l.TextColor3=color; l.Font=Enum.Font.Gotham; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextTruncate=Enum.TextTruncate.AtEnd; return l
    end
    local light=Color3.fromRGB(233,240,250); local muted=Color3.fromRGB(154,173,196)
    label(12,27,'DeX Explorer  |  SIRE',21,light)
    local status=label(43,21,initial,13,light)
    local track=Instance.new('Frame',card); track.Position=UDim2.new(0,16,0,72); track.Size=UDim2.new(1,-32,0,5); track.BackgroundColor3=Color3.fromRGB(52,66,84); track.BorderSizePixel=0
    local fill=Instance.new('Frame',track); fill.Size=UDim2.fromScale(0,1); fill.BackgroundColor3=Color3.fromRGB(95,166,255); fill.BorderSizePixel=0
    local log=label(86,100,table.concat(changes,'\n'),12,muted); log.TextYAlignment=Enum.TextYAlignment.Top; log.TextWrapped=true
    label(190,20,'Original Dex contributors credited • Mobile update',11,muted)
    mount(gui)
    print('[DeX] '..initial); for _,line in ipairs(changes) do print('[DeX] '..line) end
    local closed=false
    return {Object=gui,SetProgress=function(text,n) if closed then return end; status.Text=text; fill.Size=UDim2.fromScale(math.clamp(n,0,1),1); print('[DeX] '..text) end,Close=function() if not closed then closed=true; gui:Destroy() end end}
end
return Startup
