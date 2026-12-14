-- Scores are deterministic evidence weights, not calibrated probabilities.
local G={}
local function binding(e) return e and e.kind=='ref' and e.binding and e.binding.id>0 and e.binding or nil end
local function global(e) return e and e.kind=='ref' and not e.binding and e.name or nil end
local function path(e,depth)
    depth=depth or 0; if not e or depth>32 then return nil end
    if e.kind=='ref' then return global(e) end
    if e.kind=='member' then local b=path(e.base,depth+1); return b and b..'.'..e.name end
end
local function signature(e) return e and e.kind=='call' and (e.method or path(e.base)) or nil end
local function lit(e) return e and e.kind=='literal' and Rules.literal(e.token) or nil end
local function offer(b,name,weight,reason)
    if not b or not name or not Rules.generic(b.name) then return end
    name=Rules.clean(name); if not name or #name>64 or Rules.generic(name) then return end
    b.evidence=b.evidence or {}; local rec=b.evidence[name] or {weight=0,reasons={}}; b.evidence[name]=rec
    if not rec.reasons[reason] then rec.reasons[reason]=weight; rec.weight=rec.weight+weight end
end
local function rank(b)
    local a={}; for n,r in pairs(b.evidence or {}) do a[#a+1]={name=n,weight=r.weight,reasons=r.reasons} end
    table.sort(a,function(x,y) return x.weight==y.weight and x.name<y.name or x.weight>y.weight end); return a
end
local function guess(e,slot)
    if not e then return nil end
    if e.kind=='group' then if not slot or slot==1 then return guess(e.arg,1) end; return nil end
    if e.kind=='call' then
        local p=signature(e); local pack=Roles.resultPacks[p]; if pack and pack[slot or 1] then return pack[slot or 1],90,'return role '..p end
        if slot and slot>1 then return nil end
        if e.method then
            if e.method=='GetService' and global(e.base)=='game' then return lit(e.args[1]),98,'service literal' end
            if e.method=='WaitForChild' or e.method=='FindFirstChild' or e.method=='FindFirstChildOfClass' or e.method=='FindFirstChildWhichIsA' then return lit(e.args[1]),100,'child/class literal' end
            if e.method=='GetAttribute' then return lit(e.args[1]),87,'attribute literal' end
            if Knowledge.methods[e.method] then return Knowledge.methods[e.method],85,'method result '..e.method end
        elseif p=='Instance.new' then return lit(e.args[1]),98,'instance class'
        elseif p=='require' then local a=e.args[1]; if a and a.kind=='member' then return a.name..'Module',88,'module member' end
        elseif p=='string.split' and e.args[2] and e.args[2].kind=='literal' and (e.args[2].token.value=='"\\n"' or e.args[2].token.value=="'\\n'") then return 'lines',98,'newline split'
        elseif Roles.constructors[p] then return Roles.constructors[p],90,'constructor '..p
        elseif Knowledge.calls[p] then return Knowledge.calls[p],85,'call result '..p
        elseif e.base.kind=='member' then
            local lib=global(e.base.base); local m=e.base.name
            if lib and m=='new' and Knowledge.constructors[lib] then return Knowledge.constructors[lib],90,'constructor '..lib end
            if lib and Knowledge.libraries[lib] and Knowledge.libraries[lib][m] then return Knowledge.libraries[lib][m],85,'library result '..p end
        end
    elseif e.kind=='member' then
        if path(e)=='script.Parent' then return 'scriptParent',96,'script parent' end
        if path(e)=='workspace.CurrentCamera' then return 'camera',98,'current camera' end
        if Roles.constructors[path(e)] then return Roles.constructors[path(e)],85,'known member' end
        return Roles.memberValues[e.name] or e.name,82,'member value '..e.name
    elseif e.kind=='unary' and e.op=='#' then return 'itemCount',82,'length result'
    elseif e.kind=='table' then return 'items',30,'table literal'
    elseif e.kind=='literal' then
        if e.token.kind=='number' then return 'numberValue',20,'numeric literal' end
        if e.token.kind=='string' then return 'textValue',25,'string literal' end
        if e.token.value=='true' or e.token.value=='false' then return 'enabled',25,'boolean literal' end
    elseif e.kind=='choice' then
        local name,weight
        for _,c in ipairs(e.choices) do local n,w=guess(c); if not n or (name and name~=n) then return nil end; name=n; weight=math.min(weight or w,w) end
        return name,weight,'conditional consensus'
    end
end
function G.collect(model,step,hints)
    for _,h in ipairs(hints or {}) do offer(model.bindings[h.id],h.name,65,h.reason) end
    local infer=ApiInference.new(model,step)
    local links,fnBindings={},{}
    for _,b in ipairs(model.bindings) do
        -- Exact same-line function metadata, never a general comment replacement.
        if b.role=='function' and Rules.generic(b.name) and model.source then
            local finish=model.source:find('\n',b.token.last+1,true) or (#model.source+1)
            local tail=model.source:sub(b.token.last+1,finish-1)
            local declared=tail:match('^%s*%([^()]*%)%s*%-%-%s*name:%s*([%a_][%w_]*)%s*$')
            if declared then offer(b,declared,98,'explicit function name metadata') end
        end
        if b.annotation and ApiCatalog.types[b.annotation] then
            local n=Roles.typeRoles[b.annotation] or b.annotation
            -- A type is useful evidence, not a guarantee of semantic role.
            offer(b,n,45,'declared type '..b.annotation)
        end
    end
    for i,a in ipairs(model.assignments) do
        if step then step('Assignment evidence',i,#model.assignments) end
        local b,r=binding(a.left),a.right
        if b then
            local n,w,why=guess(r or (a.pack and a.first),a.pack and a.slot or 1); if not n and r then local class=infer(r); if class then n,w,why=class,82,'catalog result type '..class end end; offer(b,n,w,why)
            local other=binding(r)
            if other and other~=b then links[#links+1]={b,other}
            elseif r and r.kind=='ref' and not other and not Rules.generic(r.name) then offer(b,r.name,45,'alias of named value')
            elseif r and r.kind=='function' then fnBindings[b.id]=r end
        elseif a.left.kind=='member' and r then
            offer(binding(r),Roles.memberValues[a.left.name] or a.left.name,95,'assigned to property '..a.left.name)
            offer(binding(a.left.base),Knowledge.members[a.left.name],76,'property receiver '..a.left.name)
        end
    end
    -- A local function that writes one well-known property gets a reviewable role hint.
    local properties={}
    for _,a in ipairs(model.assignments) do
        if a.owner>0 and a.left.kind=='member' and Roles.memberValues[a.left.name] then
            local p=properties[a.owner] or {}; properties[a.owner]=p; p[a.left.name]=true
        end
    end
    for id,f in pairs(fnBindings) do
        local p=properties[f.id]; if p then local name,count=nil,0; for n in pairs(p) do name=n; count=count+1 end
            if count==1 then offer(model.bindings[id],'update'..name,65,'function writes property '..name) end
        end
    end
    for i,m in ipairs(model.members) do if step then step('Member evidence',i,#model.members) end; offer(binding(m.base),Knowledge.members[m.name],76,'member usage '..m.name) end
    for _,loop in ipairs(model.loops) do
        if loop.mode=='numeric' then offer(loop.bindings[1],'index',86,'numeric iterator')
        else
            local sig=signature(loop.values[1]); if sig=='pairs' or sig=='ipairs' then
                offer(loop.bindings[1],sig=='ipairs' and 'index' or 'key',88,'iterator key'); offer(loop.bindings[2],'item',88,'iterator value')
            end
        end
    end
    for i,c in ipairs(model.calls) do
        if step then step('Call evidence',i,#model.calls) end
        local sig=signature(c); local roles=c.method and Roles.methodArguments[c.method] or Roles.arguments[sig]
        if roles then for i,n in ipairs(roles) do offer(binding(c.args[i]),n,84,'argument '..sig..' #'..i) end end
        if c.method=='Connect' and c.base.kind=='member' then
            local f=c.args[1]; local names=Roles.events[c.base.name]; if f and f.kind=='function' and names then for i,n in ipairs(names) do offer(f.params[i],n,95,'event '..c.base.name..' #'..i) end end
        end
        local target=binding(c.base); local f=not c.method and target and fnBindings[target.id]
        if f and target.writes==1 then
            for i,p in ipairs(f.params) do local arg=c.args[i]; local other=binding(arg)
                if other then links[#links+1]={p,other} else local n,w=guess(arg); if n and w>=80 then offer(p,n,65,'call argument evidence') end end
            end
        end
    end
    -- Direct local-call return summaries; no assumptions about arbitrary dynamic dispatch.
    local byFunction={}
    for _,ret in ipairs(model.returns or {}) do
        local list=byFunction[ret.owner] or {}; byFunction[ret.owner]=list; list[#list+1]=ret.values
    end
    for i,a in ipairs(model.assignments) do
        if step then step('Local return evidence',i,#model.assignments) end
        local dest=binding(a.left); local call=a.right or (a.pack and a.first)
        if dest and call and call.kind=='call' and not call.method then
            local target=binding(call.base); local fn=target and target.writes==1 and fnBindings[target.id]
            local rets=fn and byFunction[fn.id]; local slot=a.pack and a.slot or 1
            if rets and #rets>0 then
                local consensus,valid=nil,true
                for _,values in ipairs(rets) do
                    local value=values[slot]; local n,w=guess(value)
                    if not n and value then local b=binding(value); local top=b and rank(b)[1]; if top then n,w=top.name,top.weight end end
                    if not n or not w or w<80 or (consensus and consensus~=n) then valid=false; break end
                    consensus=n
                end
                if valid then offer(dest,consensus,70,'local function return consensus') end
            end
        end
    end
    -- Bounded propagation across single-write aliases; never infer a runtime type.
    for pass=1,4 do
        local pending={}
        for i,pair in ipairs(links) do
            if step then step('Alias pass '..pass,i,#links) end
            local dest,src=pair[1],pair[2]
            if dest.writes<=1 and src.writes<=1 then
                local ranked=rank(src); local first=ranked[1]; if first and first.weight>=80 and (not ranked[2] or first.weight-ranked[2].weight>=20) then
                    pending[#pending+1]={dest,first.name,72,'alias evidence from binding '..src.id}
                elseif not Rules.generic(src.name) then pending[#pending+1]={dest,src.name,72,'named alias from binding '..src.id} end
            end
        end
        for _,p in ipairs(pending) do offer(p[1],p[2],p[3],p[4]) end
    end
    return rank
end
return G
