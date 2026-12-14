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
