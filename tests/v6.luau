local A=require('./AnalyzerBundle')
local count=0
local function test(name,f) f(); count+=1; print('PASS V6 '..name) end
local function same(s,r)
    assert(r.verified,r.reason)
    local a,e=loadstring(s); assert(a,e); local b,d=loadstring(r.output); assert(b,d)
    local x,y=table.pack(a()),table.pack(b()); assert(x.n==y.n)
    for i=1,x.n do assert(x[i]==y[i]) end
end
for i=1,300 do
    test('typed closure '..i,function()
        local s=string.format('local o:{Position:number, Size:number}={Position=%d, Size=2}; local v1:number=o.Position; local function f(v2:number):number local v3:number=o.Size; return v1+v2+v3 end; return f(3)',i)
        local r=A.analyze(s); same(s,r); assert(r.canApply); assert(r.output:find('position',1,true))
    end)
end
for i=1,100 do
    test('nested type '..i,function()
        local s='local o={Position='..i..'}; local v1: number? = o.Position; local v2: {number} = {v1 or 0}; local f: (number) -> number = function(v3: number): number return v3+(v1 or 0) end; return f(v2[1])'
        same(s,A.analyze(s))
    end)
end
for i=1,100 do
    test('local return summary '..i,function()
        local s='local o={Position='..i..'}; local function f() return o.Position end; local v1=f(); return v1'
        local r=A.analyze(s); same(s,r); assert(r.items[1].baseName=='position' and not r.items[1].safe)
        local review=A.review(s,r.items[1].bindingId,'worldPosition'); same(s,review); assert(review.canApply)
    end)
end
test('typed qualified import reference',function()
    local s='local v1 = require(script.Parent.Inventory); local x: v1.Item; print(v1)'
    local r=A.analyze(s); assert(r.verified and r.canApply,r.reason); assert(r.output:find('inventoryModule.Item',1,true)); assert(loadstring(r.output))
end)
test('typeof fail closed',function() local s='local v1=obj.Position; local x: typeof(v1) = v1'; local r=A.analyze(s); assert(not r.canApply and r.output==s) end)
test('review collision',function() local s='local v1 = obj.Position; local existing=5; print(v1)'; assert(not A.review(s,1,'existing').canApply); assert(not A.review(s,1,'end').canApply) end)
test('conflicting return summary',function() local r=A.analyze('local function f(flag) if flag then return obj.Position else return obj.Size end end; local v1=f(true)'); assert(#r.items==0) end)
for i=1,100 do
    test('project import '..i,function()
        local files={{id='Inventory',source='local M={}; function M.fetch() return obj.Health end; return M'},{id='Client',source='local inventory=require(script.Parent.Inventory); local v1=inventory.fetch(); print(v1)',imports={['script.Parent.Inventory']='Inventory'}}}
        local r=A.analyzeProject(files); assert(r[2].dependencies.Inventory and r[1].exports.fetch=='health'); local a=r[2].analysis; assert(a.verified and a.items[1].baseName=='health' and not a.items[1].safe)
    end)
end
test('project cycle',function()
    local r=A.analyzeProject({{id='a',source='local b=require("./b"); local M={}; M.x=obj.Size; return M',imports={['./b']='b'}},{id='b',source='local a=require("./a"); local M={}; M.x=obj.Health; return M',imports={['./a']='a'}}}); assert(r[1].dependencies.b and r[2].dependencies.a)
end)
test('unmapped import remains unresolved',function() local r=A.analyzeProject({{id='a',source='local m=require("./b"); local v1=m.foo()'}}); assert(next(r[1].dependencies)==nil and #r[1].analysis.items==0) end)
print('V6_TOTAL',count)
