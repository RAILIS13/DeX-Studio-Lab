-- Install as a LocalScript in your own game's StarterPlayerScripts.
-- For a published test place, explicitly configure DeveloperUserId on this LocalScript.
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local player=Players.LocalPlayer
while not player do
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    player=Players.LocalPlayer
end
if not RunService:IsStudio() and script:GetAttribute('DeveloperUserId')~=player.UserId then return end
local pg=player:WaitForChild('PlayerGui')
local existing=pg:FindFirstChild('DeXStudioLab'); if existing then existing:Destroy() end
local gui=Instance.new('ScreenGui'); gui.Name='DeXStudioLab'; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=pg
local host=Instance.new('Frame'); host.Size=UDim2.new(1,-16,1,-16); host.Position=UDim2.fromOffset(8,8); host.BackgroundTransparency=1; host.Parent=gui
local reopen=Instance.new('TextButton'); reopen.Text='DeX Lab'; reopen.TextSize=15; reopen.Size=UDim2.fromOffset(100,44); reopen.Position=UDim2.fromOffset(10,10); reopen.Visible=false; reopen.Parent=gui
mount(host,Analyzer,{
    close=function() host.Visible=false; reopen.Visible=true end,
    roots=function() local folder=workspace:FindFirstChild('DeXDebug'); return folder and {folder} or {} end,
})
reopen.Activated:Connect(function() host.Visible=true; reopen.Visible=false end)
