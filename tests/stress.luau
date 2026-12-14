-- All executed sources are generated here from fixed, audited synthetic templates.
-- No input file or editor text is executed by this suite.
local A=require('./AnalyzerBundle')
local cases,passed,failed,renamed,skipped,bytes,edits=0,0,0,0,0,0,0
local maximum,maxTime=0,0
local failures={}
local function same(x,y)
    if x.n~=y.n then return false end
    for j=1,x.n do if x[j]~=y[j] then return false end end
    return true
end
local function run(name,s,mode,check,options)
    cases+=1; bytes+=#s; maximum=math.max(maximum,#s)
    local start=os.clock(); local r=A.analyze(s,nil,options); maxTime=math.max(maxTime,os.clock()-start)
    local out=A.preview(r); local issue
    local a,ae=loadstring(s); local b,be=loadstring(out)
    if mode=='invalid' then
        if a then issue='invalid fixture compiled' elseif out~=s or r.canApply then issue='invalid fixture changed' end
    elseif not a or not b then issue='compile error: '..tostring(ae or be)
    else
        local x,y=table.pack(pcall(a)),table.pack(pcall(b))
        if not x[1] or not y[1] then issue='unexpected runtime error: '..tostring(x[2])..' / '..tostring(y[2])
        elseif not same(x,y) then issue='result changed'
        elseif mode=='rewrite' and (not r.verified or not r.canApply or r.editCount<1) then issue='expected verified edit: '..r.reason
        elseif mode=='skip' and (out~=s or r.canApply) then issue='expected unchanged source'
        elseif check and not check(r) then issue='specific expectation failed'
        elseif r.canApply then
            local nextResult=A.analyze(out,nil,options)
            if not nextResult.verified then issue='output could not be reanalyzed' end
        end
    end
    if issue then
        failed+=1; if #failures<30 then failures[#failures+1]={name,issue,s,out} end
    else passed+=1; if r.canApply then renamed+=1; edits+=r.editCount else skipped+=1 end end
end
local families={
 {'hex addition', 'local o={Position=%d}; local v1=o.Position; return 0x1e+v1'},
 {'hex subtraction', 'local o={Position=%d}; local v1=o.Position; return 0xBE-v1'},
 {'binary and separators', 'local o={Position=%d}; local v1=o.Position; return 0b1010+v1+1_000'},
 {'leading decimal', 'local o={Position=%d}; local v1=o.Position; return .5+v1+2e-2'},
 {'shadowed initializer', 'local o={Position={Size=%d}}; local v1=o.Position; do local v1=v1.Size; return v1 end'},
 {'same-scope redeclaration', 'local o={Position=%d,Size=3}; local v1=o.Position; local function f() return v1 end; local v1=o.Size; return f(),v1'},
 {'closure and nested function', 'local o={Position=%d}; local v1=o.Position; local function f(v2) return function() v1+=v2; return v1 end end; local g=f(3); return g(),g()'},
 {'repeat scope', 'local o={Size=%d}; local n=0; repeat local v1=o.Size; n+=1 until n>=v1; return n'},
 {'while and continue', 'local o={Size=%d}; local v1=o.Size; local n=0; local sum=0; while n<v1 do n+=1; if n%%2==0 then continue end; sum+=n end; return sum'},
 {'numeric nested loop', 'local o={Size=%d}; local v1=o.Size; local n=0; for v1=1,v1 do for v2=1,3 do n+=v1*v2 end end; return n'},
 {'iterator scopes', 'local n=%d; for v1,v2 in ipairs({2,3,5}) do for v1,v3 in ipairs({v2,4}) do n+=v1*v3 end end; return n'},
 {'table keys contextual', 'local o={Position=%d}; local v1=o.Position; local t={type=v1,export=v1,v1=v1,[v1]=3}; return t.type,t.export,t.v1,t[v1]'},
 {'long literals and comments', 'local o={Position=%d}; local v1=o.Position; --[==[ v1 ; local v1 ]==]\nreturn v1,[=[v1]=],"v1"'},
 {'global name collision', 'local o={Position=%d}; local v1=o.Position; local position=6; return v1,position'},
 {'property assignment', 'local o={Health=0}; local v1=%d; local function f(v2) v2.Health=v1; return v2.Health end; return f(o)'},
 {'method implicit self', 'local o={Position=%d}; local v1=o.Position; local t={x=3}; function t:f(v2) return self.x+v1+v2 end; return t:f(2)'},
 {'conditional consensus', 'local o={Position=%d}; local v1=if o.Position>5 then o.Position else o.Position; return v1'},
 {'parallel assignment', 'local o={Position=%d,Size=6}; local v1,v2=o.Position,o.Size; v1,v2=v2,v1; return v1,v2'},
 {'multiple result tail', 'local v1,v2,v3=%d,pcall(function() return 3 end); return v1,v2,v3'},
 {'parenthesized result', 'local v1,v2=(pcall(function() return %d end)); return v1,v2'},
 {'varargs closure', 'local o={Position=%d}; local v1=o.Position; local function f(...) return v1, ... end; return f(2,nil,4)'},
 {'compound index', 'local o={Position=%d}; local v1=o.Position; local t={[v1]=5}; t[v1]+=3; return t[v1]'},
 {'contextual identifiers', 'local o={Position=%d}; local v1=o.Position; local type,export=2,3; return v1+type+export'},
 {'recursive closure', 'local o={Position=%d}; local v1=o.Position; local function f(n) if n==0 then return v1 end; return f(n-1)+1 end; return f(4)'},
 {'typed local', 'local o={Position=%d}; local v1:number=o.Position; return v1'},
 {'interpolation fail-closed', 'local o={Position=%d}; local v1=o.Position; return `{v1}`','skip'},
 {'conflicting evidence', 'local o={Position=%d,Size=2}; local v1; if o.Position>0 then v1=o.Position else v1=o.Size end; return v1','skip'},
 {'invalid numeric suffix','local o={Position=%d}; local v1=o.Position; return 1abc+v1','invalid'},
}
local argn,mode,firstArg,lastArg=...; local iterations=tonumber(argn) or 240
local first,last=tonumber(firstArg) or 1,tonumber(lastArg) or 128
if mode~="large" and mode~="composite" then
for k,f in ipairs(families) do
    local before=failed
    for i=1,iterations do
        -- Distinct inputs with varied values, whitespace, line positions and identifier spellings.
        local n=(i-1)*31+k
        local s=string.format(f[2],n%53+1)
        s=s:gsub('v(%d+)',function(d) return 'v'..(n*10+tonumber(d)) end)
        if i%3==0 then s='-- synthetic seed '..n..'\n'..s end
        if i%5==0 then s=s:gsub('; ',';\n') end
        s=s..'\n-- case '..n
        run(f[1]..'/'..i,s,f[3] or 'rewrite')
    end
    print('FAMILY',f[1],iterations-(failed-before),iterations,failed-before)
end
end
if mode~="small" and mode~="composite" then
-- Large scripts: separate lexical blocks keep each function below Luau's local-register limit.
for i=1,48 do
    local lines={'local sum=0'}
    for j=1,200+i*5 do
        local n=(i*13+j)%99+1
        lines[#lines+1]=string.format('do local o={Position=%d,Size=2}; local v1=o.Position; local function f() local v1=o.Size; return v1 end; sum+=v1+f(); end',n)
    end
    lines[#lines+1]='return sum'
    local s=table.concat(lines,'\n')
    run('large nested blocks/'..i,s,'rewrite')
end
-- Wide but valid scripts and deep nesting.
for i=1,32 do
    local l={'local total=0'}
    for j=1,100+i do l[#l+1]=string.format('do local o={Position=%d}; local v1=o.Position; for v2=1,4 do total+=v1*v2 end end',j) end
    l[#l+1]='return total'; run('wide loops/'..i,table.concat(l,'\n'),'rewrite')
end
for i=1,24 do
    local l={'local o={Position=7}; local v1=o.Position; local sum=0'}
    for j=1,i do l[#l+1]='do local v2=o.Position; sum+=v2' end
    for j=1,i do l[#l+1]='end' end
    l[#l+1]='return sum+v1'; run('deep scopes/'..i,table.concat(l,'\n'),'rewrite')
end
end
if mode~="small" and mode~="large" then
-- Composite programs: each block combines nested closures, loops, mutation, method calls,
-- multiple return values and data from another scope. Source sizes approach the editor budget.
for i=first,last do
    local l={'local total=0'}
    for j=1,(i<=96 and 105+i or 210+(i-96)*4) do
        local v=(i*97+j*17)%91+1
        l[#l+1]=string.format([=[do local o={Position=%d,Size=3}; local v1=o.Position; local v2=o.Size
local function f(v3) local v1=o.Size; return function(v4) return v1+v3+v4 end end
local g=f(v2); local v5,v6=pcall(function() return g(v1) end)
if v5 then for v7=1,2 do total+=v6+v7 end else total-=1 end
local t={type=v1,[v2]=v1}; total+=t.type+t[v2] end]=],v)
    end
    l[#l+1]='return total'; local code=table.concat(l,'\n'); run('composite large programs/'..i,code,'rewrite',nil,{large=true})
    if i>=87 and i<=96 then run('normal budget on composite/'..i,code,'skip',function(r) return r.reason:find('Token budget',1,true)~=nil end) end
end
end
for _,f in ipairs(failures) do print('FAIL',f[1],f[2],string.format('%q',f[3]),string.format('%q',f[4])) end
print('SUMMARY',cases,passed,failed,renamed,skipped,bytes,maximum,edits,string.format('%.3f',maxTime*1000))
if failed>0 then error('Stress failures: '..failed) end
