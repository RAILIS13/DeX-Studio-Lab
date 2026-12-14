-- Original source-only parser. Unsupported syntax fails closed.
local P={}
local precedence={['or']=1,['and']=2,['<']=3,['>']=3,['<=']=3,['>=']=3,['~=']=3,['==']=3,['..']=4,['+']=5,['-']=5,['*']=6,['/']=6,['//']=6,['%']=6,['^']=8}
local right={['..']=true,['^']=true}
local compound={['+=']=true,['-=']=true,['*=']=true,['/=']=true,['//=']=true,['%=']=true,['^=']=true,['..=']=true}
local stop={['end']=true,['else']=true,['elseif']=true,['until']=true}
function P.parse(source,tokenLimit,step)
    local raw=Tokenizer.lex(source,step,(tokenLimit or 24000)*3)
    local t,occupied={},{}
    local i=1
    while i<=#raw do
        if step then step('Normalize tokens',i,#raw) end
        local x=raw[i]
        if x.kind=='interpolation' then error('Interpolated strings require manual review',0) end
        if x.kind=='id' then occupied[x.value]=true end
        if x.kind~='comment' then
            if x.kind=='symbol' then
                for _,n in ipairs({3,2}) do
                    local y=raw[i+n-1]
                    if y and y.kind=='symbol' and y.last-x.first+1==n then
                        local op=source:sub(x.first,y.last)
                        if precedence[op] or compound[op] or op=='...' or op=='::' or op=='->' then
                            x={kind='symbol',value=op,first=x.first,last=y.last,line=x.line}; i=i+n-1; break
                        end
                    end
                end
            end
            t[#t+1]=x
        end
        i=i+1
    end
    if #t>(tokenLimit or 24000) then error('Token budget exceeded',0) end
    local pos,depth=1,0
    local bindings,refs,scopes,assignments,calls,members,functions,loops,returns={},{},{},{},{},{},{},{},{}
    local scope={names={},parent=nil,fn=0}; scopes[1]=scope
    local function enter(fn) local s={names={},parent=scope,fn=fn or scope.fn}; scopes[#scopes+1]=s; scope=s end
    local function leave() scope=scope.parent end
    local function v(offset) local x=t[pos+(offset or 0)]; return x and x.value or '<eof>' end
    local function fail(msg) error(msg..' near token '..pos..' (line '..(t[pos] and t[pos].line or 0)..')',0) end
    local function take() if step then step('Parse references',pos,#t) end; local x=t[pos]; if not x then fail('Unexpected end') end; pos=pos+1; return x end
    local function accept(s) if v()==s then return take() end end
    local function expect(s) if v()~=s then fail('Expected '..s) end; return take() end
    local function identifier() local x=t[pos]; if not x or (x.kind~='id' and x.value~='type') then fail('Expected identifier') end; return take() end
    local function pushDepth() depth=depth+1; if depth>100 then fail('Nesting budget exceeded') end end
    local function popDepth() depth=depth-1 end
    local function lookup(name) local s=scope; while s do if s.names[name] then return s.names[name] end; s=s.parent end end
    local function bind(tok,role)
        local b={id=#bindings+1,name=tok.value,token=tok,role=role,refs={tok},fn=scope.fn,writes=0,captured=false}; bindings[#bindings+1]=b; scope.names[b.name]=b; refs[tok.first]=b.id; return b
    end
    local function reference(tok)
        local b=lookup(tok.value); if b then b.refs[#b.refs+1]=tok; refs[tok.first]=b.id; if b.fn~=scope.fn then b.captured=true end end
        return {kind='ref',name=tok.value,binding=b,token=tok}
    end
    local expr,block,func,statement
    local typeExpr
    local function typeAtom()
        pushDepth()
        local x=t[pos]
        if v()=='typeof' then fail('typeof type expression requires manual review') end
        local name
        if accept('{') then
            while v()~='}' do
                if accept('[') then typeExpr(); expect(']'); expect(':'); typeExpr()
                elseif t[pos] and (t[pos].kind=='id' or t[pos].kind=='string') and v(1)==':' then take(); take(); typeExpr()
                else typeExpr() end
                if not (accept(',') or accept(';')) then break end
            end
            expect('}')
        elseif accept('(') then
            if v()~=')' then repeat typeExpr() until not accept(',') end
            expect(')'); if accept('->') then typeExpr() end
        elseif x and (x.kind=='id' or x.kind=='string' or v()=='nil' or v()=='true' or v()=='false') then
            local tok=take(); name=tok.value
            if v()=='.' then reference(tok) end
            while accept('.') do identifier(); name=nil end
            if accept('<') then repeat typeExpr() until not accept(','); expect('>'); name=nil end
        else fail('Unsupported type annotation') end
        if accept('?') then name=nil end
        popDepth(); return name
    end
    typeExpr=function()
        local name=typeAtom()
        while v()=='|' or v()=='&' do take(); typeAtom(); name=nil end
        return name
    end
    local function annotatedName()
        local tok=identifier(); local annotation
        if accept(':') then annotation=typeExpr() end
        return {token=tok,annotation=annotation}
    end
    local function list() local out={expr(1)}; while accept(',') do out[#out+1]=expr(1) end; return out end
    local function record(lhs,rhs,decl)
        for j,l in ipairs(lhs) do
            local r=rhs[j]; local tail=rhs[#rhs]; local expands=j>#rhs and tail and tail.kind=='call'; if l.kind=='ref' and l.binding then l.binding.writes=l.binding.writes+1 end
            assignments[#assignments+1]={left=l,right=r,decl=decl,slot=expands and (j-#rhs+1) or 1,pack=not not expands,first=tail,owner=scope.fn}
        end
    end
    local function args()
        if accept('(') then local a={}; if v()~=')' then a=list() end; expect(')'); return a end
        if v()=='{' or (t[pos] and t[pos].kind=='string') then return {expr(9)} end
        fail('Expected call arguments')
    end
    local function postfix(node)
        while true do
            if accept('.') then local name=identifier().value; node={kind='member',base=node,name=name}; members[#members+1]=node
            elseif accept('[') then local key=expr(1); expect(']'); node={kind='index',base=node,key=key}
            elseif accept(':') then local name=identifier().value; node={kind='call',base=node,method=name,args=args()}; calls[#calls+1]=node
            elseif v()=='(' or v()=='{' or (t[pos] and t[pos].kind=='string') then node={kind='call',base=node,args=args()}; calls[#calls+1]=node
            else break end
        end
        return node
    end
    func=function(method)
        pushDepth(); local f={kind='function',params={}}; functions[#functions+1]=f; f.id=#functions; enter(f.id)
        if method then scope.names.self={id=0,name='self',refs={},fn=scope.fn,writes=0} end
        expect('(')
        if v()~=')' then
            repeat if accept('...') then if accept(':') then typeExpr() end; break end; local n=annotatedName(); local b=bind(n.token,'parameter'); b.annotation=n.annotation; f.params[#f.params+1]=b until not accept(',')
        end
        expect(')'); if accept(':') then f.returnAnnotation=typeExpr() end; block(); expect('end'); leave(); popDepth(); return f
    end
    expr=function(min)
        pushDepth(); local node; local x=t[pos]; local s=v()
        if s=='not' or s=='-' or s=='#' then take(); node={kind='unary',op=s,arg=expr(7)}
        elseif s=='function' then take(); node=func(false)
        elseif s=='if' then
            take(); local choices={}; expr(1); expect('then'); choices[#choices+1]=expr(1)
            while accept('elseif') do expr(1); expect('then'); choices[#choices+1]=expr(1) end
            expect('else'); choices[#choices+1]=expr(1); node={kind='choice',choices=choices}
        elseif accept('{') then
            node={kind='table'}
            while v()~='}' do
                if accept('[') then expr(1); expect(']'); expect('='); expr(1)
                elseif t[pos] and t[pos].kind=='id' and v(1)=='=' then take(); take(); expr(1)
                else expr(1) end
                if not (accept(',') or accept(';')) then break end
            end; expect('}')
        elseif accept('(') then node={kind='group',arg=expr(1)}; expect(')'); node=postfix(node)
        elseif x and (x.kind=='number' or x.kind=='string' or s=='nil' or s=='true' or s=='false' or s=='...') then take(); node={kind='literal',token=x}
        elseif x and (x.kind=='id' or s=='type') then node=postfix(reference(identifier()))
        else fail('Unsupported expression') end
        while precedence[v()] and precedence[v()]>=min do local op=take().value; local p=precedence[op]; node={kind='binary',op=op,left=node,right=expr(right[op] and p or p+1)} end
        popDepth(); return node
    end
    statement=function()
        local s=v()
        if accept(';') then return
        elseif accept('local') then
            if accept('function') then local b=bind(identifier(),'function'); local f=func(false); record({{kind='ref',binding=b}},{f},true)
            else
                local names={annotatedName()}; while accept(',') do names[#names+1]=annotatedName() end
                local rhs={}; if accept('=') then rhs=list() end
                local lhs={}; for _,n in ipairs(names) do local b=bind(n.token,'local'); b.annotation=n.annotation; lhs[#lhs+1]={kind='ref',binding=b} end; record(lhs,rhs,true)
            end
        elseif accept('function') then
            local target=reference(identifier()); local method=false
            while accept('.') do target={kind='member',base=target,name=identifier().value} end
            if accept(':') then method=true; target={kind='member',base=target,name=identifier().value} end
            record({target},{func(method)},false)
        elseif accept('if') then
            expr(1); expect('then'); enter(); block(); leave()
            while accept('elseif') do expr(1); expect('then'); enter(); block(); leave() end
            if accept('else') then enter(); block(); leave() end; expect('end')
        elseif accept('while') then expr(1); expect('do'); enter(); block(); leave(); expect('end')
        elseif accept('repeat') then enter(); block(); expect('until'); expr(1); leave()
        elseif accept('do') then enter(); block(); leave(); expect('end')
        elseif accept('for') then
            local names={identifier()}; local mode,values
            if accept('=') then mode='numeric'; values=list(); if #values<2 or #values>3 then fail('Invalid numeric loop') end
            else mode='generic'; while accept(',') do names[#names+1]=identifier() end; expect('in'); values=list() end
            expect('do'); enter(); local bs={}; for _,tok in ipairs(names) do bs[#bs+1]=bind(tok,'loop') end; loops[#loops+1]={mode=mode,values=values,bindings=bs}; block(); leave(); expect('end')
        elseif accept('return') then local values={}; if v()~='<eof>' and not stop[v()] and v()~=';' then values=list() end; returns[#returns+1]={owner=scope.fn,values=values}; accept(';')
        elseif accept('break') or accept('continue') then return
        else
            local first=expr(1); local lhs={first}; while accept(',') do lhs[#lhs+1]=expr(1) end
            if accept('=') then for _,l in ipairs(lhs) do if l.kind~='ref' and l.kind~='member' and l.kind~='index' then fail('Invalid assignment target') end end; record(lhs,list(),false)
            elseif compound[v()] then local op=take().value; if #lhs~=1 or (first.kind~='ref' and first.kind~='member' and first.kind~='index') then fail('Invalid compound assignment') end; record(lhs,{{kind='binary',op=op:sub(1,-2),left=first,right=expr(1)}},false)
            elseif #lhs~=1 or first.kind~='call' then fail('Unsupported statement '..s) end
        end
    end
    block=function() pushDepth(); while v()~='<eof>' and not stop[v()] do statement() end; popDepth() end
    block(); if pos<=#t then fail('Unexpected block terminator') end
    return {source=source,tokens=t,bindings=bindings,refs=refs,occupied=occupied,assignments=assignments,calls=calls,members=members,functions=functions,loops=loops,scopes=scopes,returns=returns}
end
return P
