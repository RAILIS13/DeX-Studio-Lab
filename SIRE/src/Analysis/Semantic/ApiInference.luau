-- Static metadata lookup only; no API calls or privileged runtime access.
local A={counts=ApiCatalog.counts}
function A.typeNames() local names={} for n in pairs(ApiCatalog.types) do names[#names+1]=n end; table.sort(names); return names end
function A.enumItem(enum,item) return ApiCatalog.enums[enum] and ApiCatalog.enums[enum][item] or false end
function A.member(class,name)
    for _=1,64 do
        local rec=ApiCatalog.types[class]; if not rec then return nil end
        local m=rec.members[name]; if m then return m end
        class=rec.parent
    end
end
local function literal(e) return e and e.kind=='literal' and Rules.literal(e.token) end
local function global(e) return e and e.kind=='ref' and not e.binding and e.name end
local function className(n) return n and ApiCatalog.types[n] and n or nil end
function A.new(model,step)
    local init,cache,active={},{},{}
    for i,a in ipairs(model.assignments) do
        if step then step('API context',i,#model.assignments) end
        local b=a.left.binding
        if b and b.writes==1 and a.right then init[b.id]=a.right end
    end
    local infer
    infer=function(e,depth)
        depth=depth or 0; if not e or depth>24 then return nil end
        if e.kind=='group' then return infer(e.arg,depth+1) end
        if e.kind=='ref' then
            if not e.binding then if e.name=='workspace' then return 'Workspace' elseif e.name=='game' then return 'DataModel' end; return nil end
            local id=e.binding.id; if e.binding.annotation and className(e.binding.annotation) then return e.binding.annotation end; if cache[id]~=nil then return cache[id] or nil end
            if active[id] then return nil end; active[id]=true
            local v=infer(init[id],depth+1); active[id]=nil; cache[id]=v or false; return v
        elseif e.kind=='call' then
            local b=e.base
            if e.method then
                if e.method=='GetService' and global(b)=='game' then return className(literal(e.args[1])) end
                if e.method=='FindFirstChildOfClass' or e.method=='FindFirstChildWhichIsA' then return className(literal(e.args[1])) end
                local c=infer(b,depth+1); if not c then return nil end
                local m=A.member(c,e.method); return m and m:sub(1,2)=='m:' and className(m:sub(3)) or nil
            elseif b.kind=='member' then
                local g=global(b.base)
                if g=='Instance' and b.name=='new' then return className(literal(e.args[1])) end
                if b.name=='new' and ApiCatalog.libraries[g] and ApiCatalog.libraries[g].new then return className(g) end
            end
        elseif e.kind=='member' then
            local c=infer(e.base,depth+1); if not c then return nil end
            local m=A.member(c,e.name); return m and m:sub(1,2)=='p:' and className(m:sub(3)) or nil
        end
    end
    return infer
end
return A
