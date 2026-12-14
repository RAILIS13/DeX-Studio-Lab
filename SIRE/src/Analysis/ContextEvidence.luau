-- Local source heuristics; no bytecode, network or execution.
local E={}
function E.scan(t,i,offer)
    local function v(n) return t[n] and t[n].value or '' end
    local a,b,c=v(i),v(i+1),v(i+2)
    if b=='.' then
        if a=='workspace' and c=='CurrentCamera' then offer('camera',95,'workspace camera') end
        if c=='LocalPlayer' then offer('localPlayer',92,'local player member') end
        if c=='CharacterAdded' then offer('characterAddedSignal',84,'character event') end
    end
    if a=='#' then offer('itemCount',45,'length expression') end
end
function E.reviewBindings(t,items,occupied)
    local function v(i) return t[i] and t[i].value or '' end
    local function candidate(base)
        local name,n=base,2
        while occupied[name] do name=base..n; n=n+1 end
        occupied[name]=true; return name
    end
    local function add(tok,name,why)
        if tok and tok.kind=='id' and Rules.generic(tok.value) and #items<1500 then
            items[#items+1]={old=tok.value,new=candidate(name),line=tok.line,score=45,reason=why,safe=false,uses=0}
        end
    end
    for i,x in ipairs(t) do
        if x.kind=='keyword' and x.value=='for' then
            if v(i+2)=='=' then add(t[i+1],'index','numeric loop binding; review scope')
            elseif v(i+2)==',' and v(i+4)=='in' and (v(i+5)=='pairs' or v(i+5)=='ipairs') then
                add(t[i+1],v(i+5)=='ipairs' and 'index' or 'key','iterator binding; review scope')
                add(t[i+3],'item','iterator value; review scope')
            end
        end
    end
end
return E
