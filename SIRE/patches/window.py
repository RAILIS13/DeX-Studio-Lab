from .common import once

def patch(text):
    start=text.index('\t\t\tguiTopBar.InputBegan:Connect');end=text.index('\t\t\tguiTopBar.Close.MouseButton1Click',start)
    block=text[start:end]
    block=once(block,'if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then', '''if input.UserInputState == Enum.UserInputState.Begin and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and Lib.TouchGesture.inside(guiTopBar,input.Position) and not Lib.TouchGesture.inside(guiTopBar.Close,input.Position) and not Lib.TouchGesture.inside(guiTopBar.Minimize,input.Position) and not guiDragging then
					local owner=input
					local isTouch=owner.UserInputType==Enum.UserInputType.Touch''') if block.count('if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then')==1 else block.replace('if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then','''if input.UserInputState == Enum.UserInputState.Begin and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and Lib.TouchGesture.inside(guiTopBar,input.Position) and not Lib.TouchGesture.inside(guiTopBar.Close,input.Position) and not Lib.TouchGesture.inside(guiTopBar.Minimize,input.Position) and not guiDragging then
					local owner=input
					local isTouch=owner.UserInputType==Enum.UserInputType.Touch''',1)
    block=once(block,'if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then','if (isTouch and input==owner) or (not isTouch and input.UserInputType==Enum.UserInputType.MouseButton1) then')
    block=once(block,'local releaseEvent, mouseEvent','local releaseEvent, mouseEvent, focusEvent')
    block=once(block,'releaseEvent:Disconnect()\n\t\t\t\t\t\t\t\tif mouseEvent then mouseEvent:Disconnect() end','releaseEvent:Disconnect()\n\t\t\t\t\t\t\t\tif focusEvent then focusEvent:Disconnect() end\n\t\t\t\t\t\t\t\tif mouseEvent then mouseEvent:Disconnect() end')
    block=once(block,'mouseEvent = service.UserInputService.InputChanged:Connect(function(input)','''focusEvent = service.UserInputService.WindowFocusReleased:Connect(function()
							if releaseEvent then releaseEvent:Disconnect() end
							if mouseEvent then mouseEvent:Disconnect() end
							if focusEvent then focusEvent:Disconnect() end
							guiDragging=false
							alignIndicator.Parent=nil
						end)
						mouseEvent = service.UserInputService.InputChanged:Connect(function(input)''')
    block=once(block,'if alignInsertSide then','if alignInsertSide and input.UserInputState ~= Enum.UserInputState.Cancel then')
    block=once(block,'if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and self.Draggable and not self.Closed and ButtonDown then','if ((isTouch and input==owner) or (not isTouch and input.UserInputType == Enum.UserInputType.MouseMovement)) and self.Draggable and not self.Closed and (isTouch or ButtonDown) then')
    block=once(block,'if posY < 0 then posY = 0 end','''if posY < 0 then posY = 0 end
									if isTouch then
										posX=math.clamp(posX,0,math.max(0,maxX-guiMain.AbsoluteSize.X))
										posY=math.clamp(posY,0,math.max(0,sidesGui.AbsoluteSize.Y-20))
									end''')
    text=text[:start]+block+text[end:]
    text=once(text,'self.GuiElems.Title.Text = title','self.GuiElems.Title.Text = title\n\t\t\tif Main.BindUIText then Main.BindUIText(self.GuiElems.Title,title) end')
    text=once(text,'self.SizeY = sizeY or self.SizeY\n\t\t\tself.GuiElems.Main.Size','''self.SizeY = sizeY or self.SizeY
			if service.UserInputService.TouchEnabled and not self.Aligned then
				local camera=workspace.CurrentCamera
				if camera then
					local view=camera.ViewportSize
					self.SizeX=math.min(self.SizeX,math.max(160,view.X-20))
					self.SizeY=math.min(self.SizeY,math.max(120,view.Y-48))
				end
			end
			self.GuiElems.Main.Size''')
    text=once(text,'self.ContentPane = guiMain.Content','''self.ContentPane = guiMain.Content
			if service.UserInputService.TouchEnabled then
				guiTopBar.BackgroundColor3=Color3.fromRGB(35,44,57)
				guiMain.Content.BackgroundColor3=Color3.fromRGB(25,31,41)
				guiTopBar.Title.TextColor3=Color3.fromRGB(231,240,252)
				guiMain.Content.Line.BackgroundColor3=Color3.fromRGB(62,80,101)
			end''')
    return text
