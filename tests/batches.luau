local A=require('./AnalyzerBundle')
local n=0
local function test(name,f) f(); n+=1; print('PASS batch '..name) end
local function same(s,r)
    assert(r.verified,r.reason); assert(r.canApply,r.reason)
    local f,e=loadstring(s); assert(f,e); local g,h=loadstring(r.output); assert(g,h); assert(f()==g(),'behavior mismatch')
end
local function split(s,k) local a={} for i=1,#s,k do a[#a+1]=s:sub(i,i+k-1) end return a end
local function runJob(s,opts)
    local j=A.start(s,nil,opts); local steps=0; local phases={}
    while not j.done do local p=j:step(); if p then steps+=1; phases[p.phase]=true end end
    assert(steps>1,'no batches'); assert(phases['Verify references'],'missing verification phase'); return j.result,steps
end
local example='local obj={Position=7}; local v1=obj.Position; local function f(v2) local v1=obj.Position; return function() return v1+v2 end end; --[[ comment v1 ]]\nreturn f(v1)()+v1'
for k=1,64 do test('chunk boundary '..k,function() local r=A.analyzeChunks(split(example,k)); same(example,r); assert(r.output==A.analyze(example).output) end) end
for i=1,128 do test('cross-batch reference '..i,function()
    local source='local obj={Position='..i..',Size=2}; local v1=obj.Position; local total=0; '..string.rep('do local v1=obj.Size; total+=v1 end; ',i%20+2)..'local function f() return v1 end; return total+f()+v1'
    local r,steps=runJob(source,{giant=true,batchSize=64+i}); same(source,r); assert(r.output==A.analyze(source).output)
end) end
local giantSizes={1000,1800,3000,4500,8000}
for _,size in ipairs(giantSizes) do test('giant program '..size,function()
    local s={'local obj={Position=7,Size=2}; local v1=obj.Position; local total=0'}
    for i=1,size do s[#s+1]='do local v2=obj.Size; local function f() return v1+v2 end; total+=f() end' end
    s[#s+1]='return total+v1'; local src=table.concat(s,'\n')
    local r,steps=runJob(src,{giant=true,batchSize=1024}); same(src,r)
    print('GIANT',#src,r.tokenCount,r.editCount,steps)
end) end
test('cancel preserves original',function() local j=A.start(example,nil,{giant=true}); assert(j:step()); j:cancel(); assert(j.done and j.result.output==example and not j.result.canApply) end)
test('budget refusal',function() local s=string.rep(' ',1000001); local r=A.analyze(s,nil,{giant=true}); assert(not r.canApply and r.output==s) end)
test('unsupported syntax preserves all chunks',function() local s='local v1: number=1; return v1'; local r=A.analyzeChunks(split(s,2)); assert(r.output==s and not r.canApply) end)
print('BATCH_TOTAL',n)
