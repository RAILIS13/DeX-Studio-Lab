-- Inline pagination for the existing Copy action. No new source access.
local CopyTabs = {}
function CopyTabs.attach(parent, copyButton, codeFrame, copyText, Main)
    local row = Instance.new('ScrollingFrame', parent)
    row.Name = 'CopyParts'; row.Position = UDim2.new(0,0,1,-88); row.Size = UDim2.new(1,0,0,36)
    row.BackgroundColor3 = Color3.fromRGB(32,40,52); row.BorderSizePixel = 0
    row.ScrollBarThickness = 5; row.ScrollingDirection = Enum.ScrollingDirection.X
    row.CanvasSize = UDim2.new(); row.AutomaticCanvasSize = Enum.AutomaticSize.X; row.Visible = false
    local layout = Instance.new('UIListLayout',row); layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0,4); layout.SortOrder = Enum.SortOrder.LayoutOrder
    local snapshot, ranges, selected = nil, {}, 0
    local function tr(key) return Main.UIText and Main.UIText(key) or key end
    local function setVisible(show)
        row.Visible = show
        codeFrame.Frame.Size = UDim2.new(1,0,1,show and -120 or -84)
    end
    local function clear()
        for _,obj in ipairs(row:GetChildren()) do if obj:IsA('TextButton') then obj:Destroy() end end
        snapshot, ranges, selected = nil, {}, 0
        copyButton.Text=tr('Copy to Clipboard')
        setVisible(false)
    end
    local function write(text)
        local ok, err = pcall(copyText,text)
        if not ok then warn('[DeX] Copy failed: '..tostring(err)) end
        return ok
    end
    local show
    show = function(source, copySmall)
        clear()
        snapshot, ranges = source, CopyBatches.plan(source)
        if #ranges <= 1 then
            if copySmall then
                if write(source) then copyButton.Text=tr('Copied') else copyButton.Text=tr('Copy failed') end
            end
            return
        end
        setVisible(true)
        copyButton.Text=tr('Copy parts')..' ('..#ranges..')'
        row.CanvasPosition = Vector2.new(0,0)
        for i,range in ipairs(ranges) do
            local button=Instance.new('TextButton',row)
            button.Name='CopyPart'..i; button.LayoutOrder=i; button.Size=UDim2.new(0,145,1,-6)
            button.BackgroundColor3=Color3.fromRGB(45,58,76); button.BorderSizePixel=0
            button.TextColor3=Color3.fromRGB(231,240,252); button.Font=Enum.Font.SourceSans
            button.TextSize=14; button.TextWrapped=true
            local function label()
                return tr('Part')..' '..i..'/'..#ranges..' • '..tr('Lines')..' '..range.firstLine..'–'..range.lastLine..((range.continued or range.splitLine) and ' *' or '')
            end
            button.Text=label()
            button.Activated:Connect(function()
                local current=codeFrame:GetText()
                if current~=snapshot then
                    show(current,false)
                    return
                end
                if write(CopyBatches.part(snapshot,range)) then
                    selected=i
                    for _,b in ipairs(row:GetChildren()) do
                        if b:IsA('TextButton') then b.BackgroundColor3=Color3.fromRGB(45,58,76) end
                    end
                    button.BackgroundColor3=Color3.fromRGB(37,110,88)
                    copyButton.Text=tr('Copied part')..' '..selected..'/'..#ranges
                else copyButton.Text=tr('Copy failed') end
            end)
        end
    end
    copyButton.Activated:Connect(function() show(codeFrame:GetText(),true) end)
    return {prepare=function() show(codeFrame:GetText(),false) end, reset=function() clear(); if Main.BindUIText then Main.BindUIText(copyButton,'Copy to Clipboard') else copyButton.Text='Copy to Clipboard' end end,
        refreshLanguage=function()
            if row.Visible then
                for i,r in ipairs(ranges) do
                    local b=row:FindFirstChild('CopyPart'..i)
                    if b then b.Text=tr('Part')..' '..i..'/'..#ranges..' • '..tr('Lines')..' '..r.firstLine..'–'..r.lastLine..((r.continued or r.splitLine) and ' *' or '') end
                end
                copyButton.Text=selected>0 and (tr('Copied part')..' '..selected..'/'..#ranges) or (tr('Copy parts')..' ('..#ranges..')')
            end
        end}
end
return CopyTabs
