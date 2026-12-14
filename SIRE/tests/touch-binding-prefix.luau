local function signal()
    local handlers={}
    local s={}
    function s:Connect(fn) local c={active=true}; handlers[c]=fn; function c:Disconnect() self.active=false; handlers[self]=nil end; return c end
    function s:Fire(...) local copy=table.clone(handlers); for c,fn in pairs(copy) do if c.active then fn(...) end end end
    function s:Count() local n=0; for _ in pairs(handlers) do n+=1 end; return n end
    return s
end
local Enum={UserInputType={Touch='Touch',MouseButton1='MouseButton1'},UserInputState={Begin='Begin',Change='Change',End='End',Cancel='Cancel'}}
local Gesture=(function()
