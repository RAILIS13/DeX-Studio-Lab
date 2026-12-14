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
-- Shared input ownership for GUI controls; no game data access.
local Gesture = {}
local function inside(gui, position)
    if not gui or not gui.Visible or not gui.Parent then return false end
    local p,s=gui.AbsolutePosition,gui.AbsoluteSize
    return position.X>=p.X and position.Y>=p.Y and position.X<p.X+s.X and position.Y<p.Y+s.Y
end
Gesture.inside=inside
function Gesture.new(threshold)
    local state={threshold=threshold or 12}
    function state:begin(input,x,y)
        if self.owner then return false end
        self.owner=input; self.x=x; self.y=y; self.moved=false
        return true
    end
    function state:move(input,x,y)
        if self.owner~=input then return false end
        local dx,dy=x-self.x,y-self.y
        if dx*dx+dy*dy>=self.threshold*self.threshold then self.moved=true end
        return true,self.moved
    end
    function state:finish(input,x,y,allowed)
        if not self:move(input,x,y) then return false end
        local tap=allowed and not self.moved
        self.owner=nil
        return true,tap
    end
    function state:cancel() self.owner=nil; self.moved=false end
    return state
end
function Gesture.bind(gui,uis,callbacks)
    local state=Gesture.new(callbacks.threshold or 12)
    local connections,active={},{}
    local context,startTime
    local function clean()
        state:cancel()
        for _,c in ipairs(active) do c:Disconnect() end
        table.clear(active)
    end
    local function cancel()
        if state.owner then clean(); if callbacks.cancel then callbacks.cancel(context) end end
    end
    connections[1]=gui.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.Touch or input.UserInputState~=Enum.UserInputState.Begin then return end
        local pos=input.Position
        if not inside(gui,pos) or state.owner then return end
        if callbacks.accept and not callbacks.accept(pos) then return end
        if not state:begin(input,pos.X,pos.Y) then return end
        context=callbacks.begin and callbacks.begin(input) or nil
        startTime=os.clock()
        active[1]=uis.InputChanged:Connect(function(changed)
            if changed~=state.owner then return end
            if changed.UserInputState==Enum.UserInputState.Cancel or not gui.Parent then cancel(); return end
            local p=changed.Position
            local owned,moved=state:move(changed,p.X,p.Y)
            if owned and moved and callbacks.pan then callbacks.pan(p.X-state.x,p.Y-state.y,context,changed,os.clock()-startTime) end
        end)
        active[2]=uis.InputEnded:Connect(function(ended)
            if ended~=state.owner then return end
            local p=ended.Position
            local valid=ended.UserInputState~=Enum.UserInputState.Cancel and inside(gui,p)
            local _,tap=state:finish(ended,p.X,p.Y,valid)
            clean()
            if ended.UserInputState==Enum.UserInputState.Cancel then
                if callbacks.cancel then callbacks.cancel(context) end
            elseif tap and callbacks.tap then callbacks.tap(ended,context,os.clock()-startTime) end
        end)
        active[3]=gui:GetPropertyChangedSignal('Visible'):Connect(function() if not gui.Visible then cancel() end end)
        active[4]=uis.WindowFocusReleased:Connect(cancel)
    end)
    local function disconnect()
        cancel()
        for _,c in ipairs(connections) do c:Disconnect() end
        table.clear(connections)
    end
    connections[2]=gui.Destroying:Connect(disconnect)
    return {Disconnect=disconnect}
end
return Gesture

end)()
local uis={InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal()}
local gui={InputBegan=signal(),Destroying=signal(),Visible=true,Parent={},AbsolutePosition={X=10,Y=10},AbsoluteSize={X=100,Y=100},visibility=signal()}
function gui:GetPropertyChangedSignal() return self.visibility end
local taps,pans,cancels=0,0,0
local con=Gesture.bind(gui,uis,{tap=function() taps+=1 end,pan=function() pans+=1 end,cancel=function() cancels+=1 end})
local function input(x,y,state,kind) return {Position={X=x,Y=y},UserInputState=state,UserInputType=kind or 'Touch'} end
local function move(i,x,y,state) i.Position={X=x,Y=y}; i.UserInputState=state or 'Change'; uis.InputChanged:Fire(i) end
local function finish(i,x,y,state) i.Position={X=x,Y=y}; i.UserInputState=state or 'End'; uis.InputEnded:Fire(i) end
local function clean() assert(uis.InputChanged:Count()==0 and uis.InputEnded:Count()==0 and uis.WindowFocusReleased:Count()==0) end
local a=input(0,0,'Begin'); gui.InputBegan:Fire(a); move(a,40,40); gui.InputBegan:Fire(a); finish(a,40,40); assert(taps==0); clean()
local b=input(40,40,'Begin'); gui.InputBegan:Fire(b); local c=input(41,41,'Begin'); gui.InputBegan:Fire(c); move(c,90,90); finish(c,41,41); assert(taps==0); finish(b,41,41); assert(taps==1); clean()
local d=input(40,40,'Begin'); gui.InputBegan:Fire(d); move(d,70,70); finish(d,40,40); assert(taps==1 and pans==1); clean()
local e=input(40,40,'Begin'); gui.InputBegan:Fire(e); finish(e,40,40,'Cancel'); assert(taps==1 and cancels==1); clean()
local f=input(40,40,'Begin'); gui.InputBegan:Fire(f); gui.Visible=false; gui.visibility:Fire(); finish(f,40,40); assert(taps==1 and cancels==2); clean(); gui.Visible=true
local g=input(40,40,'Begin'); gui.InputBegan:Fire(g); uis.WindowFocusReleased:Fire(); finish(g,40,40); assert(taps==1 and cancels==3); clean()
local h=input(40,40,'Begin'); gui.InputBegan:Fire(h); gui.Destroying:Fire(); assert(cancels==4); clean(); assert(gui.InputBegan:Count()==0)
print('PASS 7 simulated signal scenarios: external start, two fingers, swipe, cancel, hide, focus, destroy')
