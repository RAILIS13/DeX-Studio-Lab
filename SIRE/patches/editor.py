from .common import once,section

def patch(text):
    # Keep desktop drag-selection; touch uses an explicit owned gesture.
    text=once(text,"""			codeFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then""", """			Lib.TouchGesture.bind(codeFrame, service.UserInputService, {
				begin = function() return {x=obj.ViewX,y=obj.ViewY} end,
				pan = function(dx,dy,start)
					obj:ScrollDelta(start.x-obj.ViewX-math.round(dx/math.ceil(obj.FontSize/2)),start.y-obj.ViewY-math.round(dy/obj.FontSize))
				end,
				tap = function(input)
					obj:ResetSelection(true)
					obj:SetEditing(true,input)
					obj.FloatCursorX=obj.CursorX
					obj:Refresh()
				end
			})
			codeFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin then""")
    start=text.index('local function setupMouseSelection(obj)'); end=text.index('local function makeFrame(obj)',start)
    block=text[start:end]
    block=once(block,'input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then','input.UserInputType == Enum.UserInputType.MouseButton1 then')
    block=once(block,'input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then','input.UserInputType == Enum.UserInputType.MouseMovement then')
    text=text[:start]+block+text[end:]
    text=once(text,'''linesFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then''','''linesFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin then''')
    return text
