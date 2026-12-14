local A=require('./AnalyzerBundle')
local n=0
local function test(name,fn) fn(); n+=1; print('PASS regression '..name) end
local function check(s,expected)
    local r=A.analyze(s); assert(r.verified,r.reason); assert(r.output==expected,r.output); return r
end
local function unchanged(s) local r=A.analyze(s); assert(r.output==s and not r.canApply,r.reason) end
local prefix='local o={Position=7}; local v1=o.Position; '
for _,e in ipairs({'0x1e+v1','0x1e-v1','0xBE+v1','0b101+v1','.5+v1','1e-2+v1','1_000+v1','0XFE-v1'}) do
    test('numeric boundary '..e,function() local s=prefix..'return '..e; local r=A.analyze(s); assert(r.canApply and r.editCount==2,r.reason); assert(loadstring(s)()==loadstring(r.output)()) end)
end
test('contextual table fields',function() check(prefix..'return {type=v1,export=v1}', 'local o={Position=7}; local position=o.Position; return {type=position,export=position}') end)
test('contextual local',function() check(prefix..'local export=v1; return export','local o={Position=7}; local position=o.Position; local export=position; return export') end)
test('tail return expansion',function() check('local v1,v2,v3=1,pcall(f); return v1,v2,v3','local v1,success,result=1,pcall(f); return v1,success,result') end)
test('grouped call truncation',function() check('local v1,v2=(pcall(f)); return v1,v2','local success,v2=(pcall(f)); return success,v2') end)
test('malformed number',function() unchanged(prefix..'return 1abc+v1') end)
test('malformed decimal exponent',function() unchanged(prefix..'return 1e+v1') end)
test('source budget',function() unchanged(string.rep(' ',100001)..prefix) end)
test('token budget',function() unchanged(string.rep(';',24001)..prefix) end)
test('nesting budget',function() unchanged(string.rep('do ',110)..prefix..string.rep(' end',110)) end)
test('learned name stays review-only',function()
    local p=A.newProfile(); local r=A.analyze(prefix..'return v1',p); assert(A.teach(p,r.items[1],'worldPosition')); assert(p.count==1)
    local s='local v4=obj.Position; print(v4)'; local x=A.analyze(s,p); assert(x.items[1].learned and x.items[1].new=='worldPosition' and x.output==s)
end)
test('memory matches context not identifier',function()
    local p=A.newProfile(); local r=A.analyze('local v1=obj.Position'); assert(A.teach(p,r.items[1],'worldPosition'))
    local x=A.analyze('local v1=obj.Size',p); assert(x.items[1].new=='size' and not x.items[1].learned)
end)
test('conflicting user feedback rejected',function()
    local p=A.newProfile(); local r=A.analyze('local v1=obj.Position'); assert(A.teach(p,r.items[1],'worldPosition')); assert(not A.teach(p,r.items[1],'screenPosition')); assert(p.count==1)
end)
test('invalid feedback rejected',function()
    local p=A.newProfile(); local r=A.analyze('local v1=obj.Position'); for _,bad in ipairs({'end','v2','1name','a b','a.b',''}) do assert(not A.teach(p,r.items[1],bad)) end; assert(p.count==0)
end)
test('weak evidence cannot be learned',function()
    local p=A.newProfile(); local r=A.analyze('local v1=123'); assert(not A.teach(p,r.items[1],'count')); assert(p.count==0)
end)
test('profile round trip and filtering',function()
    local p=A.newProfile(); local r=A.analyze('local v1=obj.Position'); assert(A.teach(p,r.items[1],'worldPosition')); p.rules.bad='end'; local q=A.restoreProfile(p); assert(q.count==1 and not q.rules.bad); assert(A.analyze('local v2=obj.Position',q).items[1].learned)
end)
test('profile reset',function()
    local p=A.newProfile(); local r=A.analyze('local v1=obj.Position'); assert(A.teach(p,r.items[1],'worldPosition')); assert(A.analyze('local v1=obj.Position',A.newProfile()).canApply)
end)
print(n..' regression tests passed')
