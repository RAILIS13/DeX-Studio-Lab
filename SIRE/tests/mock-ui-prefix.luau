-- Small in-memory test doubles, not a Roblox runtime emulator.
local A=require('./AnalyzerBundle')
local function signal()
    local handlers={}
    return {Connect=function(_,fn) handlers[#handlers+1]=fn end,Fire=function(_,...) for _,fn in ipairs(handlers) do fn(...) end end}
end
local UDim2={new=function(...) return {...} end,fromOffset=function(...) return {...} end,fromScale=function(...) return {...} end}
local UDim={new=function(...) return {...} end}
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local Color3={fromRGB=function(...) return {...} end}
local Enum=setmetatable({}, {__index=function(_,k) return setmetatable({}, {__index=function(_,v) return k..'.'..v end}) end})
local workspace={CurrentCamera={ViewportSize=Vector2.new(390,844)}}
local task={spawn=function(fn) fn() end,wait=function() end,defer=function(fn) fn() end}
local Instance={}
function Instance.new(class)
    local props={ClassName=class,children={},signals={},Activated=signal(),FocusLost=signal()}
    local proxy
    function props:GetPropertyChangedSignal(k) if not props.signals[k] then props.signals[k]=signal() end; return props.signals[k] end
    function props:GetChildren() return table.clone(props.children) end
    function props:IsA(k) return k==class or (k=='GuiObject' and class~='UIListLayout') end
    function props:Destroy() if props.Parent then local a=props.Parent.children; local i=table.find(a,proxy); if i then table.remove(a,i) end end end
    function props:CaptureFocus() end
    proxy=setmetatable({}, {__index=props,__newindex=function(_,k,v)
        local previous=props[k]; props[k]=v
        if k=='Parent' and v then v.children[#v.children+1]=proxy end
        if previous~=v and props.signals[k] then props.signals[k]:Fire() end
    end})
    return proxy
end
local windows={}
local Lib={Window={},CodeFrame={}}
function Lib.Window.new()
    local w={GuiElems={Content=Instance.new('Frame')}}
    function w:SetTitle(s) self.Title=s end
    function w:Resize(x,y) self.Width=x; self.Height=y end
    function w:Show() self.Shown=true end
    windows[#windows+1]=w; return w
end
function Lib.CodeFrame.new()
    local f={Frame=Instance.new('Frame')}; function f:SetText(t) self.Text=t end; return f
end
local projectFixture={{id='Inventory',source='local M={}; function M.getHealth() return obj.Health end; return M'},{id='Client',source='local inventory=require("./Inventory"); local v1=inventory.getHealth(); print(v1)',imports={['./Inventory']='Inventory'}}}
local game={GetService=function(_,name) assert(name=='HttpService'); return {JSONDecode=function(_,s) assert(s=='fixture'); return projectFixture end} end}
