local w=mountRenameWindow(Lib,A)
assert(w.Width<=390 and w.Height<=844,'window sizing')
local function search(root,pred)
    for _,c in ipairs(root:GetChildren()) do if pred(c) then return c end; local r=search(c,pred); if r then return r end end
end
local root=w.GuiElems.Content
local function button(name) local b=search(root,function(c) return c.ClassName=='TextButton' and c.Text==name end); assert(b,'missing button '..name); return b end
local function click(name) button(name).Activated:Fire() end
local function field(hint) local b=search(root,function(c) return c.ClassName=='TextBox' and c.PlaceholderText==hint end); assert(b,'missing field '..hint); return b end
local source=field('Paste your own Luau code here')
local output=field('No verified preview yet')
source.Text='local v1 = obj.Position\nprint(v1)'
click('Analyze'); assert(output.Text:find('local position',1,true),'renamed output')
click('Highlight'); assert(#windows==2 and windows[2].Shown,'highlighted preview')
click('Use in Source'); assert(source.Text:find('local position',1,true),'apply local source')
click('Undo'); assert(source.Text:find('local v1',1,true),'undo source')
click('Analyze'); field('Binding ID').Text='1'; field('Preferred identifier').Text='worldPosition'; click('Teach name'); click('Review rename'); assert(output.Text:find('local worldPosition',1,true),'review name')
local chunk=field('Paste exact consecutive chunks'); chunk.Text='local v1 = obj.Pos'; click('Append'); chunk.Text='ition\nreturn v1'; click('Append'); click('Join into Source'); assert(source.Text=='local v1 = obj.Position\nreturn v1','batch merge'); click('Analyze'); assert(output.Text~='','batch preview')
field('JSON array of {id, source, imports} (manual source only)').Text='fixture'; click('Analyze JSON'); assert(source.Text==projectFixture[1].source,'first project file'); click('Next file'); assert(source.Text==projectFixture[2].source,'second project file')
print('PASS mock UI: mount, analyze, preview, original CodeFrame, apply, undo, learning, review, chunks, project')
