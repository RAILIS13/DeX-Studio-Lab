-- Responsive panel shared by Studio and developer-installed mobile UI.
local function mount(parent, Analyzer, options)
    local W=Widgets()
    local palette,new,corner,label,button=W.palette,W.new,W.corner,W.label,W.button
    local root=new('Frame',parent,{Name='DeXStudioLab',Size=UDim2.fromScale(1,1),BackgroundColor3=palette.bg,BorderSizePixel=0})
    local connections={}; local alive=true
    local function connect(signal,cb) local c=signal:Connect(cb); connections[#connections+1]=c; return c end
    local title=label(root,'DeX / Studio Lab  •  Local tools',16); title.Position=UDim2.fromOffset(10,0); title.Size=UDim2.new(1,-110,0,40)
    local close=button(root,'Close',function() options.close() end); close.AnchorPoint=Vector2.new(1,0); close.Position=UDim2.new(1,-8,0,5); close.Size=UDim2.fromOffset(86,32)
    local tabs=new('ScrollingFrame',root,{Position=UDim2.fromOffset(8,42),Size=UDim2.new(1,-16,0,46),BackgroundTransparency=1,BorderSizePixel=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),ScrollBarThickness=3})
    new('UIListLayout',tabs,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
    local body=new('Frame',root,{Position=UDim2.fromOffset(8,93),Size=UDim2.new(1,-16,1,-125),BackgroundTransparency=1})
    local status=label(root,'Ready • offline',12); status.TextColor3=palette.muted; status.Position=UDim2.new(0,10,1,-28); status.Size=UDim2.new(1,-20,0,26)
    local pages,buttons={},{}; local current='Source'; local report=nil; local selected=nil; local expanded=setmetatable({}, {__mode="k"}); local generation=0
    local function show(name)
        current=name; for k,p in pairs(pages) do p.Visible=k==name; buttons[k].BackgroundColor3=k==name and palette.accent or palette.panel end
    end
    for i,name in ipairs({'Explorer','Properties','Source','Suggestions','Learning','Batches','Preview','Model','Settings','Log'}) do
        local page=new('Frame',body,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false}); pages[name]=page
        local b=button(tabs,name,function() show(name) end); b.Size=UDim2.fromOffset(110,44); b.LayoutOrder=i; buttons[name]=b
    end
    local function list(host,top)
        local sc=new('ScrollingFrame',host,{Position=UDim2.fromOffset(0,top),Size=UDim2.new(1,0,1,-top),BackgroundColor3=palette.panel,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=5}); corner(sc)
        new('UIListLayout',sc,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,3)}); new('UIPadding',sc,{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingTop=UDim.new(0,5),PaddingBottom=UDim.new(0,5)}); return sc
    end
    local function clear(sc) for _,c in ipairs(sc:GetChildren()) do if c:IsA('GuiObject') then c:Destroy() end end end
    local function line(sc,text,height)
        local l=label(sc,text,13); l.Size=UDim2.new(1,-5,0,height or 34); return l
    end
    local function editor(host,top,editable)
        local sc=new('ScrollingFrame',host,{Position=UDim2.fromOffset(0,top),Size=UDim2.new(1,0,1,-top),BackgroundColor3=palette.panel,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=6}); corner(sc)
        local box=new('TextBox',sc,{Position=UDim2.fromOffset(8,7),Size=UDim2.new(1,-20,0,200),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,TextColor3=palette.text,Font=Enum.Font.Code,TextSize=15,Text='',PlaceholderText=editable and 'Paste your own Luau source here...' or 'Analyze source first.',ClearTextOnFocus=false,MultiLine=true,TextEditable=editable,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top}); return box
    end
    local logs=list(pages.Log,0); local logCount=0
    local function log(msg) status.Text=msg; logCount=logCount+1; if logCount>100 then clear(logs); logCount=1 end; line(logs,msg,42) end
    local source=editor(pages.Source,98,true); local preview=editor(pages.Preview,48,false)
    local profile=Analyzer.newProfile()
    if options.loadProfile then local ok,data=pcall(options.loadProfile); if ok then profile=Analyzer.restoreProfile(data) end end
    local function saveProfile()
        if options.saveProfile then local ok=pcall(options.saveProfile,profile); if not ok then log('Preference storage failed; session remains active') end end
    end
    local history={}; local largeMode=false; local giantMode=false; local activeJob=nil; local giantButton
    local function limit() return giantMode and 1000000 or (largeMode and 160000 or 100000) end
    local function checkpoint()
        if #source.Text>limit() then table.clear(history); return end
        if #history>=8 then table.remove(history,1) end
        history[#history+1]=source.Text
    end
    local undo=button(pages.Source,"Undo preview",function()
        if #history==0 then log("No preview history"); return end
        source.Text=table.remove(history); report=nil; log("Restored previous source")
    end); undo.Position=UDim2.fromOffset(0,49); undo.Size=UDim2.new(0.5,-3,0,43)
    local clearSource=button(pages.Source,"Clear editor",function() checkpoint(); source.Text=""; report=nil; log("Editor cleared") end); clearSource.Position=UDim2.new(0.5,3,0,49); clearSource.Size=UDim2.new(0.5,-3,0,43)
    local batchChunks,batchBytes={},0
    local chunkInput=editor(pages.Batches,145,true)
    chunkInput.PlaceholderText='Paste the next exact source chunk (include its original line breaks).'
    local batchStatus=label(pages.Batches,'0 chunks • 0 bytes',13); batchStatus.Size=UDim2.new(1,0,0,42)
    local function updateBatchStatus() batchStatus.Text=string.format('%d chunks • %d / 1,000,000 bytes',#batchChunks,batchBytes) end
    local addChunk=button(pages.Batches,'Append chunk',function()
        local t=chunkInput.Text; if #t==0 then log('Empty chunk'); return end
        if batchBytes+#t>1000000 or #batchChunks>=4096 then log('Chunk budget exceeded'); return end
        batchChunks[#batchChunks+1]=t; batchBytes=batchBytes+#t; chunkInput.Text=''; updateBatchStatus()
    end); addChunk.Position=UDim2.fromOffset(0,45); addChunk.Size=UDim2.new(.5,-3,0,44)
    local popChunk=button(pages.Batches,'Remove last',function() local t=table.remove(batchChunks); if t then batchBytes=batchBytes-#t end; updateBatchStatus() end); popChunk.Position=UDim2.new(.5,3,0,45); popChunk.Size=UDim2.new(.5,-3,0,44)
    local joinChunks=button(pages.Batches,'Join into Source',function()
        if #batchChunks==0 then log('No chunks queued'); return end
        if activeJob then activeJob:cancel() end
        checkpoint(); giantMode=true; if giantButton then giantButton.Text="Giant batch mode: ON" end; source.Text=table.concat(batchChunks); report=nil; preview.Text=''; show('Source'); log('Joined exact chunks; click Analyze local source')
    end); joinChunks.Position=UDim2.fromOffset(0,94); joinChunks.Size=UDim2.new(.5,-3,0,44)
    local resetChunks=button(pages.Batches,'Clear queue',function() table.clear(batchChunks); batchBytes=0; updateBatchStatus() end); resetChunks.Position=UDim2.new(.5,3,0,94); resetChunks.Size=UDim2.new(.5,-3,0,44)
    local suggestions=list(pages.Suggestions,48)
    local suggestionFilter=new('TextBox',pages.Suggestions,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,43),BackgroundColor3=palette.panel,TextColor3=palette.text,PlaceholderText='Filter suggestions by name / evidence',Text='',TextSize=14,ClearTextOnFocus=false}); corner(suggestionFilter)
    local function renderSuggestions()
        clear(suggestions); if not report then return end
        line(suggestions,report.reason,58)
        local query=suggestionFilter.Text:lower(); local shown=0
        for _,item in ipairs(report.items) do
            if query=='' or (item.old..' '..item.new..' '..item.reason):lower():find(query,1,true) then
                if shown>=200 then line(suggestions,'More matches; narrow the filter.',42); break end
                shown=shown+1
                line(suggestions,string.format('#%d • Line %d: %s → %s\nEvidence %d/99 • %s • %d refs\n%s',item.bindingId,item.line,item.old,item.new,item.score,item.safe and 'Preview eligible' or 'Review only',item.uses,item.reason),110)
            end
        end
    end
    connect(suggestionFilter.FocusLost,renderSuggestions)
    local learning=list(pages.Learning,0)
    line(learning,'Teach a preference using a binding ID shown in Suggestions. Only strong matching evidence is remembered. Learned names are review-only.',92)
    local function field(hint)
        local f=new('TextBox',learning,{Size=UDim2.new(1,-5,0,44),BackgroundColor3=palette.bg,TextColor3=palette.text,TextSize=14,Text='',PlaceholderText=hint,ClearTextOnFocus=false}); corner(f); return f
    end
    local bindingField=field('Binding ID (e.g. 3)'); local nameField=field('Preferred identifier (e.g. worldPosition)')
    local learningStatus=line(learning,'Stored preferences: '..profile.count,45)
    local teachButton=button(learning,'Teach reviewed name',function()
        if not report or report.source~=source.Text or not report.verified then log('Analyze current source first'); return end
        local id=tonumber(bindingField.Text); local item
        for _,candidate in ipairs(report.items) do if candidate.bindingId==id then item=candidate; break end end
        if not item then log('Unknown binding ID'); return end
        local ok,msg=Analyzer.teach(profile,item,nameField.Text)
        if ok then saveProfile(); learningStatus.Text='Stored preferences: '..profile.count; report=nil; preview.Text='' end
        log(msg)
    end); teachButton.Size=UDim2.new(1,-5,0,44)
    local reviewButton=button(learning,'Preview explicitly reviewed name',function()
        if not report or report.source~=source.Text or not report.verified then log('Analyze current source first'); return end
        local id=tonumber(bindingField.Text); local r=Analyzer.review(source.Text,id,nameField.Text,{large=largeMode,giant=giantMode})
        if r.canApply then report=r; preview.Text=r.output; show('Preview'); log(r.reason) else log(r.reason) end
    end); reviewButton.Size=UDim2.new(1,-5,0,44)
    local resetButton=button(learning,'Reset learned preferences',function()
        profile=Analyzer.newProfile(); saveProfile(); learningStatus.Text='Stored preferences: 0'; report=nil; preview.Text=''; log('Naming preferences reset')
    end); resetButton.Size=UDim2.new(1,-5,0,44)
    line(learning,options.saveProfile and 'Stored locally in Studio plugin settings.' or 'Session-only memory in this environment.',52)
    local properties=list(pages.Properties,0)
    local settings=list(pages.Settings,0)
    local fontSize=15
    local function setting(text,cb) local b=button(settings,text,cb); b.Size=UDim2.new(1,-5,0,44); return b end
    setting('Editor font +',function() fontSize=math.min(25,fontSize+1); source.TextSize=fontSize; preview.TextSize=fontSize end)
    setting('Editor font −',function() fontSize=math.max(11,fontSize-1); source.TextSize=fontSize; preview.TextSize=fontSize end)
    line(settings,'Offline mode • no HTTP, no source execution',50)
    line(settings,'SIRE V6 • normal: 100 KB. Large: 160 KB. Giant: 1 MB / 250k tokens; global graph uses more memory.',76)
    local largeButton
    largeButton=setting('Large source mode: OFF',function() if activeJob then activeJob:cancel() end; largeMode=not largeMode; largeButton.Text=largeMode and 'Large source mode: ON' or 'Large source mode: OFF'; report=nil; preview.Text=''; log('Source budget changed; analyze again') end)
    giantButton=setting('Giant batch mode: OFF',function() giantMode=not giantMode; giantButton.Text=giantMode and 'Giant batch mode: ON' or 'Giant batch mode: OFF'; report=nil; preview.Text=''; if activeJob then activeJob:cancel() end end)
    setting('Cancel analysis',function() if activeJob then activeJob:cancel(); log('Analysis cancelled') end end)
    line(settings,'Static API catalog: '..Analyzer.apiCounts.types..' type definitions / '..Analyzer.apiCounts.members..' member entries.',66)
    local viewport=new('ViewportFrame',pages.Model,{Position=UDim2.fromOffset(0,48),Size=UDim2.new(1,0,1,-48),BackgroundColor3=palette.panel,Ambient=Color3.fromRGB(170,170,170),LightColor=Color3.fromRGB(255,255,255)})
    local modelButton=button(pages.Model,'Preview selected bounds',function() local ok,msg=ModelPreview.render(viewport,selected); log(msg) end); modelButton.Size=UDim2.new(1,0,0,44)
    local tree=list(pages.Explorer,94)
    local filter=new('TextBox',pages.Explorer,{Position=UDim2.fromOffset(0,47),Size=UDim2.new(1,0,0,42),BackgroundColor3=palette.panel,TextColor3=palette.text,PlaceholderText='Filter visible names / classes',Text='',TextSize=14,ClearTextOnFocus=false}); corner(filter)
    local function inspect(obj)
        selected=obj; clear(properties)
        for _,row in ipairs(Inspection.read(obj)) do line(properties,row.name..'  |  '..row.value,40) end
        line(properties,'Attributes',30)
        local attrs=obj:GetAttributes(); local keys={}; for k in pairs(attrs) do keys[#keys+1]=k end; table.sort(keys)
        for i,k in ipairs(keys) do if i>100 then break end; line(properties,k..'  |  '..tostring(attrs[k]),40) end
        show('Properties')
    end
    local function refresh()
        generation=generation+1; local ticket=generation; clear(tree)
        local roots=options.roots(); local queue={}; local count,scanned=0,0; local query=filter.Text:lower()
        for i=math.min(#roots,350),1,-1 do queue[#queue+1]={obj=roots[i],depth=0} end
        task.spawn(function()
            while alive and ticket==generation and #queue>0 and count<350 and scanned<2000 do
                local item=table.remove(queue); local obj=item.obj; scanned=scanned+1
                if query=='' or (obj.Name..' '..obj.ClassName):lower():find(query,1,true) then
                count=count+1
                local row=new('Frame',tree,{Size=UDim2.new(1,-5,0,42),BackgroundTransparency=1,LayoutOrder=count})
                local toggle=button(row,expanded[obj] and '−' or '+',function() expanded[obj]=not expanded[obj]; refresh() end); toggle.Position=UDim2.fromOffset(math.min(item.depth,6)*9,0); toggle.Size=UDim2.fromOffset(38,40)
                local b=button(row,obj.Name..'  ['..obj.ClassName..']',function() inspect(obj) end); b.Position=UDim2.fromOffset(44+math.min(item.depth,6)*9,0); b.Size=UDim2.new(1,-44-math.min(item.depth,6)*9,0,40); b.TextTruncate=Enum.TextTruncate.AtEnd
                end
                if (expanded[obj] or query~="") and item.depth<20 then
                    local children=obj:GetChildren(); if #children<=2000 then table.sort(children,function(a,b) return a.Name<b.Name end) end
                    for i=math.min(#children,350,math.max(0,2000-#queue)),1,-1 do queue[#queue+1]={obj=children[i],depth=item.depth+1} end
                end
                if scanned%25==0 then task.wait() end
            end
            if alive and ticket==generation then log('Explorer: '..count..' rows (maximum 350)') end
        end)
    end
    local reload=button(pages.Explorer,'Refresh tree',refresh); reload.Size=UDim2.new(1,0,0,44)
    connect(filter.FocusLost,function() refresh() end)
    local analyze=button(pages.Source,'Analyze local source',function()
        report=nil; preview.Text=''; local snapshot=source.Text; if #snapshot>limit() then log('Source exceeds selected budget'); return end
        if activeJob then activeJob:cancel() end
        local job=Analyzer.start(snapshot,Analyzer.restoreProfile(profile),{large=largeMode,giant=giantMode,batchSize=512}); activeJob=job
        task.spawn(function()
            local start=os.clock()
            while not job.done do
                if not alive or activeJob~=job or source.Text~=snapshot then job:cancel(); break end
                local progress=job:step()
                if progress then status.Text=string.format('%s • %d/%d',progress.phase,progress.processed,progress.total); task.wait() end
            end
            if not alive or activeJob~=job then return end; activeJob=nil
            if source.Text~=snapshot then log('Source changed; analysis discarded'); return end
            local result=job.result; if not result.verified then log(result.reason); return end
            report=result; renderSuggestions(); preview.Text=Analyzer.preview(result)
            log(string.format('%d suggestions • %.1f ms',#result.items,(os.clock()-start)*1000)); show('Suggestions')
        end)
    end); analyze.Size=UDim2.new(options.readSource and .57 or 1,-3,0,42)
    if options.readSource then
        local read=button(pages.Source,'Read selection',function()
            local ok,text=pcall(options.readSource,selected); if ok and type(text)=='string' then checkpoint(); source.Text=text; report=nil; log('Studio source loaded') else log('Select a script in Studio first') end
        end); read.Position=UDim2.new(.57,3,0,0); read.Size=UDim2.new(.43,-3,0,42)
    end
    local use=button(pages.Preview,'Use preview in editor (not in game)',function()
        if not report or not report.canApply or report.source~=source.Text then log('No verified edits, or source changed: analyze again'); return end
        checkpoint(); source.Text=preview.Text; report=nil; log('Preview copied into local editor only'); show('Source')
    end); use.Size=UDim2.new(1,0,0,42)
    connect(source:GetPropertyChangedSignal('Text'),function() if report and report.source~=source.Text then status.Text='Source changed • reanalyze before using preview' end end)
    show('Source'); log('Offline analyzer ready')
    local function resize()
        local compact=root.AbsoluteSize.Y<400
        local h=compact and 34 or 40
        title.Size=UDim2.new(1,-110,0,h)
        tabs.Position=UDim2.fromOffset(8,h+2)
        body.Position=UDim2.fromOffset(8,h+53)
        body.Size=UDim2.new(1,-16,1,-h-85)
    end
    connect(root:GetPropertyChangedSignal('AbsoluteSize'),resize); resize()
    refresh()
    root.Destroying:Connect(function() alive=false; generation=generation+1; for _,c in ipairs(connections) do c:Disconnect() end end)
    return root
end
return mount
