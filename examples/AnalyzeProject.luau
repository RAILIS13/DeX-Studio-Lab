-- Synthetic example: no game API calls or source execution.
local SIRE = require('../dist/SIRE')
local files = {
    {id='Inventory',source=[=[
local Inventory = {}
function Inventory.getHealth(character)
    return character.Health
end
return Inventory
]=]},
    {id='Client',source=[=[
local inventory = require(script.Parent.Inventory)
local v1 = inventory.getHealth(character)
print(v1)
]=],imports={['script.Parent.Inventory']='Inventory'}},
}
for _,file in ipairs(SIRE.analyzeProject(files)) do
    print(file.id, file.analysis.reason)
    for _,item in ipairs(file.analysis.items) do
        print(item.old, item.new, item.reason, item.safe and 'preview' or 'review')
    end
end
local source='local obj={Position=12}; local v1:number=obj.Position; return v1'
local r=SIRE.analyze(source)
print(r.output)
