local A=require('./AnalyzerBundle')
local Inline=require('../src/Integration/Viewer/AutomaticNames')
local input=[=[
local v_u_1 = game:GetService("TextService")
local v_u_2 = script.Parent
local v3 = v_u_2:WaitForChild("Base")
local v_u_4 = v3:WaitForChild("ResponsiveScale")
local v_u_5 = v3:WaitForChild("ScrollingCode")
local v_u_6 = v_u_5:WaitForChild("ContainCode")
local v_u_7 = v_u_5:WaitForChild("LinesCode")
local v8 = v3.Frame1.ClearButton
local function v_u_24() -- name: UpdateEditor
    local v9 = v_u_6.Text
    local v10 = string.split(v9, "\n")
    local v11 = #v10
    return v11
end
print(v_u_1,v_u_4,v_u_7,v8,v_u_24())
]=]
local output,reason,count=Inline.run(input,A)
print(output,reason,count)
assert(count>0,reason)
assert(output:find('local textService',1,true))
assert(output:find('local scrollingCode',1,true))
assert(output:find('local function updateEditor',1,true))
assert(loadstring(output))
local a,b,c=Inline.run('local v_u_1 = `bad {a}`',A); assert(a=='local v_u_1 = `bad {a}`' and c==0)
local calls=0; a,b,c=Inline.run(input,A,function() calls+=1 end,function() return calls<2 end); assert(a==input and c==0)
local generated=0
for i=1,300 do
    local s=('local v_u_%d = {Position=%d}; local v%d=v_u_%d.Position; return v%d'):format(i,i,i,i,i)
    local r,_,n=Inline.run(s,A); assert(n>0); assert(loadstring(r)()==i); generated+=1
end
print('PASS 3 inline adapter cases + '..generated..' synthetic runtime equivalence cases')
