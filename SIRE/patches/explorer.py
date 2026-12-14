from .common import once
from . import rowlayout

def patch(text):
    start=text.index('Explorer.NewListEntry = function(index)'); end=text.index('Explorer.Refresh = function()',start)
    b=text[start:end]
    # Ignore touch-enter hover and preserve desktop mouse hover.
    b=b.replace('(input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch)','input.UserInputType ~= Enum.UserInputType.MouseMovement')
    b=once(b,'if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then','if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and Lib.TouchGesture.inside(newEntry,input.Position) and not Lib.TouchGesture.inside(newEntry.Indent.Expand,input.Position) then') if b.count('if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then')==1 else b.replace('if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then','if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and Lib.TouchGesture.inside(newEntry,input.Position) and not Lib.TouchGesture.inside(newEntry.Indent.Expand,input.Position) then',1)
    b=once(b,'if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then','if input.UserInputType == Enum.UserInputType.MouseButton1 then')
    b=once(b,'if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then','if input.UserInputType == Enum.UserInputType.MouseMovement then')
    b=once(b,'newEntry.Indent.Expand.MouseButton1Down:Connect(function()','local function toggleExpand()')
    anchor='\t\t\tExplorer.Refresh()\n\t\tend)\n\n\t\tnewEntry.Parent = treeFrame'
    replacement='\t\t\tExplorer.Refresh()\n\t\tend\n\t\tnewEntry.Indent.Expand.InputBegan:Connect(function(input)\n\t\t\tif input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and Lib.TouchGesture.inside(newEntry.Indent.Expand,input.Position) then toggleExpand() end\n\t\tend)\n\t\tLib.TouchGesture.bind(newEntry.Indent.Expand,service.UserInputService,{\n\t\t\tbegin=function() return tree[index+Explorer.Index] end,\n\t\t\ttap=function(_,node) if node and node==tree[index+Explorer.Index] then toggleExpand() end end\n\t\t})\n\n\t\tnewEntry.Parent = treeFrame'
    b=once(b,anchor,replacement)
    text=text[:start]+b+text[end:]
    # Restore the original drag action using the same touch object for the full gesture.
    start=text.index('Explorer.StartDrag = function'); end=text.index('Explorer.NewListEntry = function',start)
    block=text[start:end]
    block=once(block,'Explorer.StartDrag = function(offX,offY)','Explorer.StartDrag = function(offX,offY,touchOwner)')
    block=once(block,'local function move()\n\t\t\tlocal posX = mouse.X - offX\n\t\t\tlocal posY = mouse.Y - offY','''local function position()
			return touchOwner and touchOwner.Position or Vector2.new(mouse.X,mouse.Y)
		end
		local function hits(entry)
			if touchOwner then return Lib.TouchGesture.inside(entry,position()) and Lib.TouchGesture.inside(treeFrame,position()) end
			return Lib.CheckMouseInGui(entry)
		end
		local function move()
			local pos = position()
			local posX = pos.X - offX
			local posY = pos.Y - offY''')
    block=block.replace('Lib.CheckMouseInGui(entry) then','hits(entry) then').replace('Lib.CheckMouseInGui(listEntries[i]) then','hits(listEntries[i]) then')
    block=once(block,'local mouseEvent,releaseEvent','local mouseEvent,releaseEvent,focusEvent\n\t\tlocal closed = false')
    block=once(block,'if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then','if (touchOwner and input == touchOwner) or (not touchOwner and input.UserInputType == Enum.UserInputType.MouseMovement) then')
    old='''		releaseEvent = input.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				releaseEvent:Disconnect()
				mouseEvent:Disconnect()
				newGui:Destroy()
				dragOutline:Destroy()
				Explorer.Dragging = false'''
    new='''		local function cleanup()
			if closed then return false end
			closed = true
			if releaseEvent then releaseEvent:Disconnect() end
			if mouseEvent then mouseEvent:Disconnect() end
			if focusEvent then focusEvent:Disconnect() end
			newGui:Destroy()
			dragOutline:Destroy()
			Explorer.Dragging = false
			return true
		end
		focusEvent = input.WindowFocusReleased:Connect(cleanup)
		releaseEvent = input.InputEnded:Connect(function(input)
			if (touchOwner and input == touchOwner) or (not touchOwner and input.UserInputType == Enum.UserInputType.MouseButton1) then
				if not cleanup() or input.UserInputState == Enum.UserInputState.Cancel then return end'''
    block=once(block,old,new)
    block=once(block,'\t\tend)\n\tend\n\n\t','\t\tend)\n\t\treturn cleanup\n\tend\n\n\t')
    text=text[:start]+block+text[end:]
    text=once(text,'sys.AllowedButtons = {1,2}',"""sys.AllowedButtons = {1,2}
		sys.TouchAccept=function(item,pos) return not Explorer.Dragging and not Lib.TouchGesture.inside(item.Indent.Expand,pos) end
		sys.TouchIdentity=function(item) local i=table.find(listEntries,item); return i and tree[i+Explorer.Index] end
		sys.TouchDragStart=function(item,input,node,dx,dy)
			local i=table.find(listEntries,item)
			if not i or not node or tree[i+Explorer.Index]~=node or Explorer.Dragging then return nil end
			if not selection.Map[node] then selection:Set(node); selection.Piviot=node; Explorer.Refresh() end
			return Explorer.StartDrag(input.Position.X-dx-treeFrame.AbsolutePosition.X,input.Position.Y-dy-treeFrame.AbsolutePosition.Y,input)
		end
		sys.TouchPanStart=function() return {x=scrollH.Index,y=scrollV.Index} end
		sys.TouchPan=function(dx,dy,start)
			if not start or Explorer.Dragging then return end
			scrollV:ScrollTo(start.y-math.round(dy/20))
			scrollH:ScrollTo(start.x-math.round(dx))
		end""")
    # Touch scrolling must not leave mouse-hover colors on recycled rows.
    start=text.index('Explorer.Refresh = function()'); end=text.index('Explorer.ViewNode = function',start)
    block=text[start:end]
    block=once(block,'if Lib.CheckMouseInGui(entry) then','if service.UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch and Lib.CheckMouseInGui(entry) then')
    block=once(block,'entry.Indent.BackgroundColor3 = Settings.Theme.Button','entry.Indent.BackgroundColor3 = Settings.Theme.Button\n\t\t\t\t\t\tentry.Indent.BackgroundTransparency = 0')
    block=once(block,'if Lib.CheckMouseInGui(entry.Indent.Expand) then','if service.UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch and Lib.CheckMouseInGui(entry.Indent.Expand) then')
    text=text[:start]+block+text[end:]
    # Touch taps do not start delayed object-name editing; use the existing context action.
    text=once(text,'local id = sys.ClickId','if position then return end -- completed touch tap\n\t\t\t\tlocal id = sys.ClickId')
    return rowlayout.patch(text)
