-- Clone-free geometric preview: no script copying or hidden mesh extraction.
local M={}
function M.render(viewport,obj)
    viewport:ClearAllChildren()
    local camera=Instance.new('Camera'); camera.Parent=viewport; viewport.CurrentCamera=camera
    local world=Instance.new('WorldModel'); world.Parent=viewport
    if not obj or not (obj:IsA('BasePart') or obj:IsA('Model')) then return false,'Select a BasePart or Model.' end
    local cf,size
    if obj:IsA('Model') then cf,size=obj:GetBoundingBox() else cf,size=obj.CFrame,obj.Size end
    local function box(part)
        local p=Instance.new('Part'); p.Size=part.Size; p.CFrame=cf:ToObjectSpace(part.CFrame); p.Color=part.Color; p.Material=Enum.Material.SmoothPlastic; p.Transparency=math.min(part.Transparency,.85); p.Anchored=true; p.CanCollide=false; p.Parent=world
    end
    local count=0; local truncated=false
    if obj:IsA('BasePart') then box(obj); count=1 else
        local queue={obj}; local head=1
        while head<=#queue and head<=2000 and count<200 do
            local node=queue[head]; head=head+1
            if node:IsA('BasePart') then box(node); count=count+1 end
            for _,child in ipairs(node:GetChildren()) do if #queue>=2000 then truncated=true; break end; queue[#queue+1]=child end
        end
        truncated=truncated or head<=#queue
    end
    local distance=math.max(size.Magnitude,3)*1.15
    camera.CFrame=CFrame.lookAt(Vector3.new(distance*.7,distance*.5,distance),Vector3.zero)
    return true,tostring(count)..' bounding parts'..(truncated and ' (limited)' or '')..' • not mesh geometry'
end
return M
