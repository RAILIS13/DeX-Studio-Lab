-- Public, readable properties only. Never uses hidden properties or executor APIs.
local M={}
local groups={
    Instance={'Name','ClassName','Archivable','Parent'},
    BasePart={'Position','Orientation','Size','Color','Material','Transparency','Anchored','CanCollide','CanTouch','CanQuery','Massless','AssemblyLinearVelocity'},
    Model={'PrimaryPart','WorldPivot'},
    GuiObject={'Position','Size','AbsolutePosition','AbsoluteSize','Visible','Active','BackgroundColor3','BackgroundTransparency','ZIndex'},
    TextLabel={'Text','TextSize','TextColor3','TextWrapped','Font'},
    TextButton={'Text','TextSize','TextColor3','TextWrapped','Font','AutoButtonColor'},
    TextBox={'Text','TextSize','TextColor3','MultiLine','TextEditable'},
    ValueBase={'Value'},
    Sound={'SoundId','Volume','Playing','Looped','PlaybackSpeed'},
    Light={'Enabled','Brightness','Color','Shadows'},
    Camera={'CFrame','FieldOfView','CameraType','CameraSubject'},
    Humanoid={'Health','MaxHealth','WalkSpeed','JumpPower','AutoRotate'},
}
function M.read(obj)
    local rows,seen={},{}
    local classes={}; for class in pairs(groups) do classes[#classes+1]=class end; table.sort(classes)
    for _,class in ipairs(classes) do if obj:IsA(class) then
        for _,name in ipairs(groups[class]) do if not seen[name] then
            seen[name]=true; local ok,value=pcall(function() return obj[name] end)
            if ok then rows[#rows+1]={name=name,value=tostring(value)} end
        end end
    end end
    table.sort(rows,function(a,b) return a.name<b.name end)
    return rows
end
return M
