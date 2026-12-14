-- Only fixed synthetic fixtures authored for this test suite are executed.
local A=require('./AnalyzerBundle')
local fixtures={
    {'shadow and closure', [=[local obj={Position=12,Size=5}
local v1=obj.Position
local function f() return v1 end
do local v1=obj.Size; assert(v1==5) end
return f()+v1]=]},
    {'table keys', [=[local obj={Position=7}
local v1=obj.Position
local x={v1=v1,[v1]=8}
return x.v1+x[v1]]=]},
    {'repeat scope', [=[local obj={Size=3}
local count=0
repeat local v1=obj.Size; count+=1 until count==v1
return count]=]},
    {'parallel assignment', [=[local obj={Size=3,Position=9}
local v1,v2=obj.Size,obj.Position
v1,v2=v2,v1
return v1*100+v2]=]},
    {'local initializer', [=[local obj={Position={Size=7}}
local v1=obj.Position
do local v1=v1.Size; return v1 end]=]},
    {'nested iterator', [=[local sum=0
for v1,v2 in ipairs({3,5,7}) do
 for v1=1,v2 do sum+=v1 end
end
return sum]=]},
    {'conditional expression', [=[local obj={Position=19}
local v1=if true then obj.Position else obj.Position
return v1]=]},
    {'recursive function', [=[local obj={Size=5}
local function f(v1)
 if v1==0 then return 1 end
 return v1*f(v1-1)
end
local v2=obj.Size
return f(v2)]=]},
    {'function parameter role', [=[local obj={Health=0}
local function f(v1,v2) v1.Health=v2; return v1.Health end
return f(obj,42)]=]},
    {'multivalue pcall', [=[local v1,v2=pcall(function() return 73 end)
return v1 and v2 or 0]=]},
    {'compound assignment', [=[local obj={Size=3}; local v1=obj.Size; v1 += 4; return v1]=]},
    {'exponent literal', [=[local obj={Size=3}; local v1=obj.Size; return v1*1e-3]=]},
}
for _,fixture in ipairs(fixtures) do
    local name,s=fixture[1],fixture[2]
    local r=A.analyze(s); assert(r.verified and r.editCount>0,name..': '..r.reason)
    local a,err=loadstring(s); assert(a,err)
    local b,err2=loadstring(A.preview(r)); assert(b,err2)
    assert(a()==b(),name..': changed result')
    print('PASS behavior '..name..' ('..r.editCount..' token edits)')
end
print(#fixtures..' behavioral tests passed')
