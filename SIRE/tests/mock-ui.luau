-- Small in-memory test doubles, not a Roblox runtime emulator.
local A=require('./AnalyzerBundle')
local function signal()
    local handlers={}
    return {Connect=function(_,fn) handlers[#handlers+1]=fn end,Fire=function(_,...) for _,fn in ipairs(handlers) do fn(...) end end}
end
local UDim2={new=function(...) return {...} end,fromOffset=function(...) return {...} end,fromScale=function(...) return {...} end}
local UDim={new=function(...) return {...} end}
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local Color3={fromRGB=function(...) return {...} end}
local Enum=setmetatable({}, {__index=function(_,k) return setmetatable({}, {__index=function(_,v) return k..'.'..v end}) end})
local workspace={CurrentCamera={ViewportSize=Vector2.new(390,844)}}
local task={spawn=function(fn) fn() end,wait=function() end,defer=function(fn) fn() end}
local Instance={}
function Instance.new(class)
    local props={ClassName=class,children={},signals={},Activated=signal(),FocusLost=signal()}
    local proxy
    function props:GetPropertyChangedSignal(k) if not props.signals[k] then props.signals[k]=signal() end; return props.signals[k] end
    function props:GetChildren() return table.clone(props.children) end
    function props:IsA(k) return k==class or (k=='GuiObject' and class~='UIListLayout') end
    function props:Destroy() if props.Parent then local a=props.Parent.children; local i=table.find(a,proxy); if i then table.remove(a,i) end end end
    function props:CaptureFocus() end
    proxy=setmetatable({}, {__index=props,__newindex=function(_,k,v)
        local previous=props[k]; props[k]=v
        if k=='Parent' and v then v.children[#v.children+1]=proxy end
        if previous~=v and props.signals[k] then props.signals[k]:Fire() end
    end})
    return proxy
end
local windows={}
local Lib={Window={},CodeFrame={}}
function Lib.Window.new()
    local w={GuiElems={Content=Instance.new('Frame')}}
    function w:SetTitle(s) self.Title=s end
    function w:Resize(x,y) self.Width=x; self.Height=y end
    function w:Show() self.Shown=true end
    windows[#windows+1]=w; return w
end
function Lib.CodeFrame.new()
    local f={Frame=Instance.new('Frame')}; function f:SetText(t) self.Text=t end; return f
end
local projectFixture={{id='Inventory',source='local M={}; function M.getHealth() return obj.Health end; return M'},{id='Client',source='local inventory=require("./Inventory"); local v1=inventory.getHealth(); print(v1)',imports={['./Inventory']='Inventory'}}}
local game={GetService=function(_,name) assert(name=='HttpService'); return {JSONDecode=function(_,s) assert(s=='fixture'); return projectFixture end} end}

-- Manual source workspace mounted in the original DeX window library.
-- Input is independent of the game tree and Notepad's current script.
local function mountRenameWindow(Lib, A)
    local window=Lib.Window.new()
    window:SetTitle('SIRE V6 | Rename Workspace')
    local cam=workspace.CurrentCamera
    local view=cam and cam.ViewportSize or Vector2.new(700,540)
    window:Resize(math.max(250,math.min(660,view.X-32)),math.max(230,math.min(540,view.Y-90)))
    local host=window.GuiElems.Content
    local bg=Color3.fromRGB(38,38,38)
    local panel=Color3.fromRGB(49,49,49)
    local text=Color3.fromRGB(230,230,230)
    local accent=Color3.fromRGB(65,105,155)
    local function new(class,parent,props)
        local obj=Instance.new(class)
        for k,v in pairs(props) do obj[k]=v end
        obj.Parent=parent
        return obj
    end
    local function button(parent,name,pos,size,fn)
        local b=new('TextButton',parent,{Position=pos,Size=size,Text=name,TextColor3=text,TextSize=13,Font=Enum.Font.SourceSans,BackgroundColor3=panel,BorderSizePixel=0,AutoButtonColor=true})
        b.Activated:Connect(fn)
        return b
    end
    local function label(parent,value,pos,size)
        return new('TextLabel',parent,{Position=pos,Size=size,Text=value,TextColor3=text,TextSize=13,Font=Enum.Font.SourceSans,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1})
    end
    local function input(parent,hint,pos,size,multi)
        return new('TextBox',parent,{Position=pos,Size=size,Text='',PlaceholderText=hint,TextColor3=text,TextSize=14,Font=Enum.Font.Code,BackgroundColor3=bg,BorderSizePixel=0,ClearTextOnFocus=false,MultiLine=multi or false,TextWrapped=multi or false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center})
    end
    local function editor(parent,hint,top)
        local sc=new('ScrollingFrame',parent,{Position=UDim2.fromOffset(0,top),Size=UDim2.new(1,0,1,-top),BackgroundColor3=bg,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=5,ScrollingDirection=Enum.ScrollingDirection.Y})
        local box=input(sc,hint,UDim2.fromOffset(4,3),UDim2.new(1,-13,0,180),true)
        box.AutomaticSize=Enum.AutomaticSize.Y
        return box
    end
    local tabs=new('ScrollingFrame',host,{Size=UDim2.new(1,0,0,36),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.X,ScrollingDirection=Enum.ScrollingDirection.X,ScrollBarThickness=3,BackgroundTransparency=1,BorderSizePixel=0})
    new('UIListLayout',tabs,{FillDirection=Enum.FillDirection.Horizontal,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,3)})
    local body=new('Frame',host,{Position=UDim2.fromOffset(0,38),Size=UDim2.new(1,0,1,-70),BackgroundTransparency=1})
    local status=label(host,'Paste source manually. Nothing is executed.',UDim2.new(0,4,1,-30),UDim2.new(1,-8,0,30))
    local pages,buttons={},{}
    local function show(name)
        for k,p in pairs(pages) do p.Visible=k==name; buttons[k].BackgroundColor3=k==name and accent or panel end
    end
    for i,name in ipairs({'Source','Suggestions','Preview','Batches','Learning','Project'}) do
        pages[name]=new('Frame',body,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false})
        local b=button(tabs,name,UDim2.new(),UDim2.fromOffset(100,32),function() show(name) end)
        b.LayoutOrder=i; buttons[name]=b
    end
    local function say(s) status.Text=tostring(s) end
    local source=editor(pages.Source,'Paste your own Luau code here',68)
    local resultBox=editor(pages.Preview,'No verified preview yet',68)
    resultBox.TextEditable=false
    local profile=A.newProfile()
    local report,activeJob,history=nil,nil,{}
    local activeSource=nil
    local revision=0
    local mode=1
    local modeNames={'Normal','Large','Giant'}
    local function opts() return {large=mode>=2,giant=mode==3} end
    local function checkpoint()
        if #source.Text>1000000 then return end
        if #history>=4 then table.remove(history,1) end
        history[#history+1]=source.Text
    end
    local function invalidate()
        if activeJob then activeJob:cancel(); activeJob=nil end
        activeSource=nil; report=nil; resultBox.Text=''
    end
    local function row(parent,y,left,right,fn1,fn2)
        button(parent,left,UDim2.fromOffset(0,y),UDim2.new(.5,-2,0,32),fn1)
        return button(parent,right,UDim2.new(.5,2,0,y),UDim2.new(.5,-2,0,32),fn2)
    end
    local filter=input(pages.Suggestions,'Filter by name or evidence',UDim2.fromOffset(0,0),UDim2.new(1,0,0,34),false)
    local suggestions=new('ScrollingFrame',pages.Suggestions,{Position=UDim2.fromOffset(0,36),Size=UDim2.new(1,0,1,-36),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=5,BackgroundColor3=bg,BorderSizePixel=0})
    new('UIListLayout',suggestions,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,3)})
    local function render()
        for _,o in ipairs(suggestions:GetChildren()) do if o:IsA('GuiObject') then o:Destroy() end end
        if not report then return end
        local q=filter.Text:lower(); local count=0
        for _,item in ipairs(report.items) do
            local line=string.format('#%d | Line %d | %s -> %s\n%d/99 | %s | %s',item.bindingId,item.line,item.old,item.new,item.score,item.safe and 'Preview eligible' or 'Review only',item.reason)
            if q=='' or line:lower():find(q,1,true) then
                count+=1; if count>150 then label(suggestions,'More results: refine filter.',UDim2.new(),UDim2.new(1,-8,0,35)); break end
                local entry=label(suggestions,line,UDim2.new(),UDim2.new(1,-8,0,76)); entry.LayoutOrder=count
            end
        end
    end
    filter.FocusLost:Connect(render)
    source:GetPropertyChangedSignal('Text'):Connect(function()
        if (report and report.source==source.Text) or (activeJob and activeSource==source.Text) then return end
        revision+=1; invalidate()
    end)
    local function analyze()
        invalidate()
        if source.Text=='' then say('Paste source first.'); return end
        local original=source.Text
        local job=A.start(original,profile,opts()); activeJob=job; activeSource=original
        task.spawn(function()
            while activeJob==job and not job.done do
                local phase,r=job:step()
                if phase then say(phase.phase..' '..tostring(phase.processed)..' / '..tostring(phase.total)) end
                if r and activeJob==job then
                    activeJob=nil; activeSource=nil
                    if source.Text~=original then return end
                    report=r; resultBox.Text=A.preview(r); render(); say(r.reason); show('Suggestions'); return
                end
                task.wait()
            end
        end)
    end
    row(pages.Source,0,'Analyze','Cancel',analyze,function() invalidate(); say('Cancelled') end)
    local modeButton
    modeButton=row(pages.Source,34,'Undo','Mode: Normal',function() if #history>0 then source.Text=table.remove(history); say('Previous source restored') else say('No undo history') end end,function() mode=mode%3+1; modeButton.Text='Mode: '..modeNames[mode]; invalidate(); say('Mode changed') end)
    local highlightWindow,highlightEditor
    row(pages.Preview,0,'Use in Source','Select result',function()
        if not report or not report.verified or not report.canApply or report.source~=source.Text then say('No verified current preview'); return end
        local output=report.output; checkpoint(); source.Text=output; show('Source'); say('Preview copied to workspace only')
    end,function()
        if resultBox.Text~='' then resultBox.TextEditable=true; resultBox:CaptureFocus(); resultBox.SelectionStart=1; resultBox.CursorPosition=#resultBox.Text+1 end
    end)
    resultBox.FocusLost:Connect(function() resultBox.TextEditable=false; if report then resultBox.Text=report.output end end)
    row(pages.Preview,34,'Highlight','Original',function()
        if not report then say('Analyze first'); return end
        if #report.output>40000 then say('Highlighted viewer limited to 40 KB; exact preview is still available.'); return end
        if not highlightWindow then
            highlightWindow=Lib.Window.new(); highlightWindow:SetTitle('SIRE | Highlighted Preview')
            highlightWindow:Resize(math.max(250,math.min(600,view.X-32)),math.max(230,math.min(460,view.Y-90)))
            highlightEditor=Lib.CodeFrame.new(); highlightEditor.Frame.Size=UDim2.fromScale(1,1); highlightEditor.Frame.Parent=highlightWindow.GuiElems.Content
        end
        highlightEditor:SetText(report.output); highlightWindow:Show(); say('Highlighted display only; exact text remains in Preview')
    end,function() if report then resultBox.Text=report.source; say('Showing original; use Highlight for renamed output') end end)
    local chunks,bytes={},0
    local chunk=editor(pages.Batches,'Paste exact consecutive chunks',104)
    local chunkStatus=label(pages.Batches,'0 chunks / 0 bytes',UDim2.fromOffset(0,0),UDim2.new(1,0,0,34))
    local function updateChunks() chunkStatus.Text=string.format('%d chunks / %d bytes',#chunks,bytes) end
    row(pages.Batches,35,'Append','Remove last',function()
        local t=chunk.Text; if #t==0 or #chunks>=4096 or bytes+#t>1000000 then say('Empty chunk or budget exceeded'); return end
        chunks[#chunks+1]=t; bytes+=#t; chunk.Text=''; updateChunks()
    end,function() local t=table.remove(chunks); if t then bytes-=#t end; updateChunks() end)
    row(pages.Batches,69,'Join into Source','Clear queue',function()
        if #chunks==0 then say('No chunks'); return end
        checkpoint(); mode=3; modeButton.Text='Mode: Giant'; source.Text=table.concat(chunks); show('Source'); say('Joined; analyze to resolve shared references')
    end,function() table.clear(chunks); bytes=0; updateChunks() end)
    local learn=pages.Learning
    local id=input(learn,'Binding ID',UDim2.fromOffset(0,0),UDim2.new(1,0,0,34),false)
    local name=input(learn,'Preferred identifier',UDim2.fromOffset(0,36),UDim2.new(1,0,0,34),false)
    label(learn,'Enter the binding ID from Suggestions. Learning is local to this session and requires review.',UDim2.fromOffset(0,106),UDim2.new(1,0,0,75))
    row(learn,72,'Teach name','Review rename',function()
        if not report or not report.verified or report.source~=source.Text then say('Analyze current source first'); return end
        for _,item in ipairs(report.items) do if item.bindingId==tonumber(id.Text) then local _,msg=A.teach(profile,item,name.Text); say(msg); return end end
        say('Unknown binding ID')
    end,function()
        if source.Text=='' then return end
        local r=A.review(source.Text,tonumber(id.Text),name.Text,opts()); say(r.reason)
        if r.verified and r.canApply then invalidate(); report=r; resultBox.Text=r.output; show('Preview') end
    end)
    button(learn,'Reset learned preferences',UDim2.fromOffset(0,184),UDim2.new(1,0,0,32),function() profile=A.newProfile(); invalidate(); say('Learning reset') end)
    local project=editor(pages.Project,'JSON array of {id, source, imports} (manual source only)',36)
    local projectResults,projectIndex=nil,0
    local function showProjectFile(index)
        local file=projectResults and projectResults[index]; if not file then return end
        projectIndex=index; checkpoint(); source.Text=file.analysis.source; report=file.analysis; resultBox.Text=A.preview(report); render(); show('Suggestions'); say(file.id..' | '..report.reason)
    end
    row(pages.Project,0,'Analyze JSON','Next file',function()
        if #project.Text>4000000 then say('Project budget exceeded'); return end
        local success,data=pcall(function() return game:GetService('HttpService'):JSONDecode(project.Text) end)
        if not success or type(data)~='table' then say('Invalid JSON array'); return end
        say('Analyzing project; this may take time')
        local snapshot=project.Text
        local sourceSnapshot=source.Text
        local startRevision=revision
        task.defer(function()
            local ok,res=pcall(A.analyzeProject,data,profile)
            if project.Text~=snapshot or source.Text~=sourceSnapshot or revision~=startRevision then return end
            if ok and #res>0 then projectResults=res; showProjectFile(1) else say(ok and 'Empty project' or tostring(res)) end
        end)
    end,function() if projectResults and #projectResults>0 then showProjectFile(projectIndex%#projectResults+1) else say('Analyze a project first') end end)
    show('Source')
    return window
end

local w=mountRenameWindow(Lib,A)
assert(w.Width<=390 and w.Height<=844,'window sizing')
local function search(root,pred)
    for _,c in ipairs(root:GetChildren()) do if pred(c) then return c end; local r=search(c,pred); if r then return r end end
end
local root=w.GuiElems.Content
local function button(name) local b=search(root,function(c) return c.ClassName=='TextButton' and c.Text==name end); assert(b,'missing button '..name); return b end
local function click(name) button(name).Activated:Fire() end
local function field(hint) local b=search(root,function(c) return c.ClassName=='TextBox' and c.PlaceholderText==hint end); assert(b,'missing field '..hint); return b end
local source=field('Paste your own Luau code here')
local output=field('No verified preview yet')
source.Text='local v1 = obj.Position\nprint(v1)'
click('Analyze'); assert(output.Text:find('local position',1,true),'renamed output')
click('Highlight'); assert(#windows==2 and windows[2].Shown,'highlighted preview')
click('Use in Source'); assert(source.Text:find('local position',1,true),'apply local source')
click('Undo'); assert(source.Text:find('local v1',1,true),'undo source')
click('Analyze'); field('Binding ID').Text='1'; field('Preferred identifier').Text='worldPosition'; click('Teach name'); click('Review rename'); assert(output.Text:find('local worldPosition',1,true),'review name')
local chunk=field('Paste exact consecutive chunks'); chunk.Text='local v1 = obj.Pos'; click('Append'); chunk.Text='ition\nreturn v1'; click('Append'); click('Join into Source'); assert(source.Text=='local v1 = obj.Position\nreturn v1','batch merge'); click('Analyze'); assert(output.Text~='','batch preview')
field('JSON array of {id, source, imports} (manual source only)').Text='fixture'; click('Analyze JSON'); assert(source.Text==projectFixture[1].source,'first project file'); click('Next file'); assert(source.Text==projectFixture[2].source,'second project file')
print('PASS mock UI: mount, analyze, preview, original CodeFrame, apply, undo, learning, review, chunks, project')
