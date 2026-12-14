-- Project-local static summaries. Only explicit source text and import maps; never executes require().
local P={}
local function path(e,depth)
    depth=depth or 0
    if not e or depth>64 then return nil end
    if e.kind=='ref' and not e.binding then return e.name end
    if e.kind=='member' then local p=path(e.base,depth+1); return p and p..'.'..e.name end
    if e.kind=='literal' and e.token.kind=='string' then return e.token.value:match('^"([%w_./%-]+)"$') or e.token.value:match("^'([%w_./%-]+)'$") end
end
local function isRequire(e) return e and e.kind=='call' and not e.method and e.base.kind=='ref' and not e.base.binding and e.base.name=='require' end
local function resultName(e)
    if not e then return nil end
    if e.kind=='member' then return Roles.memberValues[e.name] or Rules.clean(e.name) end
    if e.kind=='call' and e.base.kind=='member' and path(e.base.base)=='Instance' and e.base.name=='new' then return Rules.literal(e.args[1] and e.args[1].token) end
    if e.kind=='ref' and not Rules.generic(e.name) then return e.name end
end
function P.inspect(model,imports)
    local dependencies,aliases,exports={}, {},{}
    for _,a in ipairs(model.assignments) do
        local b=a.left.binding; local e=a.right
        if b and b.writes==1 and isRequire(e) then
            local p=path(e.args[1]); local target=p and imports[p]
            if target then aliases[b.id]=target; dependencies[target]=true end
        end
    end
    local returned,ambiguous=nil,false
    for _,r in ipairs(model.returns) do
        if r.owner==0 then
            local e=r.values[1]; local b=e and e.kind=='ref' and e.binding
            if not b or (returned and returned~=b) then ambiguous=true else returned=b end
        end
    end
    if returned and not ambiguous and returned.writes==1 then
        local byFn={}
        for _,r in ipairs(model.returns) do local l=byFn[r.owner] or {}; byFn[r.owner]=l; l[#l+1]=r.values end
        local seen={}
        for _,a in ipairs(model.assignments) do
            local l,r=a.left,a.right
            if l.kind=='member' and l.base.binding==returned then
                if seen[l.name] then exports[l.name]=nil
                elseif r and r.kind=='function' then
                    local names=byFn[r.id] or {}; local n,valid=nil,#names>0
                    for _,v in ipairs(names) do local name=resultName(v[1]); if not name or (n and n~=name) then valid=false; break end; n=name end
                    if valid then exports[l.name]=n end
                elseif r then exports[l.name]=resultName(r) end
                seen[l.name]=true
            end
        end
    end
    return {dependencies=dependencies,aliases=aliases,exports=exports}
end
function P.hints(model,info,summaries)
    local out={}
    for _,a in ipairs(model.assignments) do
        local dest=a.left.binding; local e=a.right
        if dest and e then
            local receiver,member
            if e.kind=='member' then receiver,member=e.base,e.name
            elseif e.kind=='call' then
                if e.method then receiver,member=e.base,e.method
                elseif e.base.kind=='member' then receiver,member=e.base.base,e.base.name end
            end
            local b=receiver and receiver.binding; local target=b and info.aliases[b.id]; local summary=target and summaries[target]
            local n=summary and summary.exports[member]
            if n then out[#out+1]={id=dest.id,name=n,reason='project export '..target..'.'..member} end
        end
    end
    return out
end
return P
