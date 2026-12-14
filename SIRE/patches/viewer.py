from .common import once

def patch(text, addon):
    text=once(text,'local function main()\n',addon+'\n\nlocal function main()\n')
    text=once(text,'local window, codeFrame','local window, codeFrame\n\tlocal sourceGeneration = 0\n\tlocal statusLabel\n\tlocal copyTabs')
    text=once(text,'window:Resize(500,400)', '''local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
		local mobile = service.UserInputService.TouchEnabled
		window:Resize(mobile and math.min(650, math.floor(view.X * .86)) or 600, mobile and math.min(440, math.floor(view.Y * .72)) or 440)''')
    text=once(text,'codeFrame.Frame.Position = UDim2.new(0,0,0,20)','codeFrame.Frame.Position = UDim2.new(0,0,0,32)')
    text=once(text,'codeFrame.Frame.Size = UDim2.new(1,0,1,-40)','codeFrame.Frame.Size = UDim2.new(1,0,1,-84)')
    text=text.replace('0,0,20)','0,0,32)') if False else text
    for name in ['copy','save','dumpbtn']:
        import re
        text,n=re.subn(r'('+name+r'\.Size = UDim2\.new\([^\n]*,0,20\))',lambda m:m[0][:-3]+'32)',text)
        assert n==1,name
        anchor=name+'.BackgroundTransparency = 1'
        text=once(text,anchor,anchor+'\n\t\t'+name+'.TextScaled = false\n\t\t'+name+'.TextSize = 14\n\t\t'+name+'.Font = Enum.Font.GothamMedium\n\t\t'+name+'.AutoButtonColor = false')
    text=once(text,'execute.Position = UDim2.new(0,0,1,-20)','execute.Position = UDim2.new(0,0,1,-52)')
    text=once(text,'execute.Size = UDim2.new(0.5,0,0,20)','execute.Size = UDim2.new(0.5,0,0,30)')
    text=once(text,'clear.Position = UDim2.new(0.5,0,1,-20)','clear.Position = UDim2.new(0.5,0,1,-52)')
    text=once(text,'clear.Size = UDim2.new(0.5,0,0,20)','clear.Size = UDim2.new(0.5,0,0,30)')
    text=once(text,'\t\tclear.MouseButton1Click:Connect(function()', '''		local palette = {
			panel = Color3.fromRGB(20, 27, 39),
			button = Color3.fromRGB(34, 47, 66),
			buttonHover = Color3.fromRGB(46, 64, 88),
			accent = Color3.fromRGB(42, 201, 190),
			text = Color3.fromRGB(232, 241, 250),
			muted = Color3.fromRGB(151, 174, 199),
		}
		window.GuiElems.Content.BackgroundColor3 = palette.panel
		local function styleAction(button, primary)
			button.BackgroundTransparency = 0
			button.BackgroundColor3 = primary and palette.accent or palette.button
			button.BorderSizePixel = 0
			button.TextColor3 = primary and Color3.fromRGB(12, 27, 37) or palette.text
			button.TextSize = 14
			button.Font = Enum.Font.GothamMedium
			button.AutoButtonColor = false
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 7)
			corner.Parent = button
			button.MouseEnter:Connect(function()
				button.BackgroundColor3 = primary and Color3.fromRGB(74, 222, 204) or palette.buttonHover
			end)
			button.MouseLeave:Connect(function()
				button.BackgroundColor3 = primary and palette.accent or palette.button
			end)
		end
		for _, action in ipairs({copy, save, dumpbtn, execute, clear}) do
			styleAction(action, action == execute)
		end
		copy.Position = UDim2.new(0, 8, 0, 6)
		copy.Size = UDim2.new(0.333, -12, 0, 26)
		save.Position = UDim2.new(0.333, 4, 0, 6)
		save.Size = UDim2.new(0.334, -8, 0, 26)
		dumpbtn.Position = UDim2.new(0.667, 4, 0, 6)
		dumpbtn.Size = UDim2.new(0.333, -12, 0, 26)
		execute.Position = UDim2.new(0, 8, 1, -39)
		execute.Size = UDim2.new(0.5, -12, 0, 30)
		clear.Position = UDim2.new(0.5, 4, 1, -39)
		clear.Size = UDim2.new(0.5, -12, 0, 30)
		codeFrame.Frame.Position = UDim2.new(0, 0, 0, 38)
		codeFrame.Frame.Size = UDim2.new(1, 0, 1, -84)

		clear.MouseButton1Click:Connect(function()''')
    text=once(text,'\t\tclear.MouseButton1Click:Connect(function()\n\t\t\tcodeFrame:SetText("")\n\t\tend)', '''		statusLabel = Instance.new("TextLabel", window.GuiElems.Content)
		statusLabel.Name = "SourceStatus"
		statusLabel.Size = UDim2.new(1, -12, 0, 22)
		statusLabel.Position = UDim2.new(0, 6, 1, -22)
		statusLabel.BackgroundTransparency = 1
		statusLabel.TextXAlignment = Enum.TextXAlignment.Left
		statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
		statusLabel.TextSize = 12
		statusLabel.TextColor3 = Color3.fromRGB(153, 184, 213)
		statusLabel.Text = Main.UIText("SIRE ready")
		clear.Activated:Connect(function()
			sourceGeneration += 1
			codeFrame:SetText("")
			statusLabel.Text = Main.UIText("SIRE ready")
		end)
		window.OnDeactivate:Connect(function() sourceGeneration += 1 end)
		if Main.BindUIText then
			Main.BindUIText(copy,"Copy to Clipboard")
			Main.BindUIText(save,"Save to File")
			Main.BindUIText(dumpbtn,"Dump Functions")
			Main.BindUIText(execute,"Execute")
			Main.BindUIText(clear,"Clear")
		end''')
    text=once(text, '\t\tcopy.MouseButton1Click:Connect(function()\n\t\t\tlocal source = codeFrame:GetText()\n\t\t\tenv.setclipboard(source)\n\t\tend)', '\t\tif env.setclipboard then\n\t\t\tcopyTabs = CopyTabs.attach(window.GuiElems.Content,copy,codeFrame,env.setclipboard,Main)\n\t\tend\n\t\tScriptViewer.RefreshLanguage = function() if copyTabs then copyTabs.refreshLanguage() end end')
    text=once(text,'sourceGeneration += 1\n\t\t\tcodeFrame:SetText("")','sourceGeneration += 1\n\t\t\tif copyTabs then copyTabs.reset() end\n\t\t\tcodeFrame:SetText("")')
    # Pure source-string presentation. Existing access/decompiler path is left as-is.
    text=once(text,'\tScriptViewer.ViewScript = function(scr)\n\t\tlocal oldtick = tick()', '''	ScriptViewer.ViewScript = function(scr)
		sourceGeneration += 1
		local generation = sourceGeneration
		local oldtick = tick()''')
    text=once(text,'\t\tif not s or not source then','\t\tif generation ~= sourceGeneration then return end\n\t\tif not s or type(source) ~= "string" then')
    text=once(text,'\t\t\tlocal decompiled = source','''			local decompiled = source
			statusLabel.Text = Main.UIText("SIRE: analyzing source...")
			codeFrame:SetText("-- Analyzing source...")
			window:Show()
			local elapsed = tick() - oldtick
			local ok, renamed, reason, count = pcall(function()
				return analyzeDisplaySource(decompiled, function() task.wait() end, function() return generation == sourceGeneration end)
			end)
			if generation ~= sourceGeneration then return end
			if ok and type(renamed) == "string" then
				decompiled = renamed
				statusLabel.Text = (count or 0) > 0 and ("SIRE: " .. count .. " " .. Main.UIText("verified token edits")) or Main.UIText("SIRE: original preserved")
			else
				statusLabel.Text = Main.UIText("SIRE: original preserved")
			end''')
    text=once(text,'(tick() - oldtick) * 100','elapsed * 100')
    text=once(text,'\t\t\tPreviousScr = nil\n\t\t\tdumpbtn.TextColor3','\t\t\tstatusLabel.Text = Main.UIText("Source unavailable")\n\t\t\tPreviousScr = nil\n\t\t\tdumpbtn.TextColor3')
    text=once(text,'\t\tcodeFrame:SetText(source)\n\t\twindow:Show()\n\tend\n\n\treturn ScriptViewer','\t\tcodeFrame:SetText(source)\n\t\twindow:Show()\n\tend\n\n\treturn ScriptViewer')
    text=once(text,'\t\tlocal generation = sourceGeneration','\t\tif copyTabs then copyTabs.reset() end\n\t\tlocal generation = sourceGeneration')
    text=once(text,'\t\tcodeFrame:SetText(source)\n\t\twindow:Show()\n\tend\n\n\treturn ScriptViewer','\t\tcodeFrame:SetText(source)\n\t\tif copyTabs then copyTabs.prepare() end\n\t\twindow:Show()\n\tend\n\n\treturn ScriptViewer')
    return text
