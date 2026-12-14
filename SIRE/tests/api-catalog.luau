local A=require('./AnalyzerBundle')
local n=0
local function test(name,f) f(); n+=1; print('PASS api '..name) end
local function check(s,want)
    local r=A.analyze(s); assert(r.verified,r.reason); assert(r.output:find(want,1,true),r.output); assert(loadstring(r.output)); return r
end
test('catalog size',function() assert(A.apiCounts.types>900 and A.apiCounts.members>4000) end)
test('inherited property',function() assert(A.apiMember('Part','Name')=='p:string') end)
test('inherited method',function() assert(A.apiMember('TextButton','Destroy')) end)
test('event',function() assert(A.apiMember('Humanoid','HealthChanged')=='e:RBXScriptSignal') end)
test('service method return',function() check('local tweenService=game:GetService("TweenService"); local v1=tweenService:Create(part,info,props); return v1','local tween=') end)
test('aliased receiver',function() check('local tweenService=game:GetService("TweenService"); local alias=tweenService; local v1=alias:Create(part,info,props); return v1','local tween=') end)
test('ambiguous receiver',function() local s='local tweenService=game:GetService("TweenService"); tweenService=other; local v1=tweenService:Create(part,info,props); return v1'; assert(A.analyze(s).output==s) end)
test('shadowed global',function() local s='local game=custom; local t=game:GetService("TweenService"); local v1=t:Create(part,info,props); return v1'; assert(A.analyze(s).output==s) end)
test('enum inventory',function() assert(A.apiEnumItem('Material','Wood')); assert(not A.apiEnumItem('Material','MadeUpMaterial')) end)
-- Every type in the snapshot is exercised as a class/type literal, not created in Roblox.
-- Existence in the type catalog does not imply that Instance.new accepts the type.
for _,class in ipairs(A.apiTypeNames()) do
    test('type literal '..class,function()
        local s='local v1=workspace:FindFirstChildWhichIsA("'..class..'"); return function() return v1 end'
        local r=A.analyze(s); assert(r.verified and r.canApply,r.reason); assert(loadstring(r.output)); assert(r.editCount==2)
    end)
end
print('API_TOTAL',n)
