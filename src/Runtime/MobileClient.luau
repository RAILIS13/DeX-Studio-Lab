-- Install as a LocalScript in your own game's StarterPlayerScripts.
-- Published test places require the numeric DeveloperUserId attribute.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local deadline = os.clock() + 15
local player = Players.LocalPlayer
while not player and os.clock() < deadline do
    task.wait(0.1)
    player = Players.LocalPlayer
end
if not player then
    warn('[DeX Studio Lab] LocalPlayer unavailable. Start a client Play test.')
    return
end
if not RunService:IsStudio() and script:GetAttribute('DeveloperUserId') ~= player.UserId then
    warn('[DeX Studio Lab] Mobile panel not enabled for this developer. Configure DeveloperUserId in your own test place.')
    return
end
local pg = player:WaitForChild('PlayerGui', 15)
if not pg then
    warn('[DeX Studio Lab] PlayerGui unavailable.')
    return
end
local existing = pg:FindFirstChild('DeXStudioLab')
if existing then existing:Destroy() end
local gui = Instance.new('ScreenGui')
gui.Name = 'DeXStudioLab'
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = pg
local host = Instance.new('Frame')
host.Size = UDim2.new(1,-16,1,-16)
host.Position = UDim2.fromOffset(8,8)
host.BackgroundTransparency = 1
host.Parent = gui
local reopen = Instance.new('TextButton')
reopen.Text = 'DeX Lab'
reopen.TextSize = 15
reopen.Size = UDim2.fromOffset(100,44)
reopen.Position = UDim2.fromOffset(10,10)
reopen.Visible = false
reopen.Parent = gui
local function close()
    host.Visible = false
    reopen.Visible = true
end
reopen.Activated:Connect(function()
    host.Visible = true
    reopen.Visible = false
end)
local ok, err = pcall(mount, host, Analyzer, {
    close = close,
    roots = function()
        local folder = workspace:FindFirstChild('DeXDebug')
        return folder and {folder} or {}
    end,
})
if not ok then
    host:ClearAllChildren()
    local message = Instance.new('TextLabel')
    message.Size = UDim2.new(1,0,1,-48)
    message.BackgroundColor3 = Color3.fromRGB(26,30,40)
    message.TextColor3 = Color3.fromRGB(255,230,230)
    message.TextWrapped = true
    message.TextSize = 16
    message.Text = 'DeX Studio Lab could not initialize.\nCheck Studio Output for the error.'
    message.Parent = host
    local dismiss = Instance.new('TextButton')
    dismiss.Size = UDim2.new(1,0,0,44)
    dismiss.Position = UDim2.new(0,0,1,-44)
    dismiss.Text = 'Close'
    dismiss.Parent = host
    dismiss.Activated:Connect(close)
    warn('[DeX Studio Lab] Panel initialization failed: '..tostring(err))
else
    print('[DeX Studio Lab] Mobile panel ready.')
end
