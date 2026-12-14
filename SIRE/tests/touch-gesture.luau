local Gesture=require('../src/Integration/Input/TouchGesture')
local passed=0
local function test(name,fn) fn(); passed+=1; print('PASS '..name) end
local a,b={},{}
test('touch started outside: no capture or tap',function()
    local g=Gesture.new(12)
    assert(not g:move(a,50,50)); assert(not g:finish(a,50,50,true))
end)
test('short tap',function()
    local g=Gesture.new(12); assert(g:begin(a,5,5)); local owned,tap=g:finish(a,6,6,true); assert(owned and tap)
end)
test('swipe returns to original position without selecting',function()
    local g=Gesture.new(12); g:begin(a,0,0); local owned,moved=g:move(a,40,0); assert(owned and moved); local _,tap=g:finish(a,0,0,true); assert(not tap)
end)
test('second finger cannot move or end first',function()
    local g=Gesture.new(); g:begin(a,0,0); assert(not g:begin(b,1,1)); assert(not g:move(b,100,100)); assert(not g:finish(b,0,0,true)); local _,tap=g:finish(a,0,0,true); assert(tap)
end)
test('release outside cancels',function() local g=Gesture.new(); g:begin(a,0,0); local _,tap=g:finish(a,0,0,false); assert(not tap) end)
test('cancel resets ownership',function() local g=Gesture.new(); g:begin(a,0,0); g:cancel(); assert(not g:finish(a,0,0,true)); assert(g:begin(b,0,0)) end)
-- Exhaustive small grid of offsets and independent input identities.
for dx=-16,16 do for dy=-16,16 do
    local g=Gesture.new(12); assert(g:begin(a,10,10)); assert(not g:move(b,999,999)); local owned,tap=g:finish(a,10+dx,10+dy,true); assert(owned and tap==(dx*dx+dy*dy<144)); passed+=1
end end
print('PASS 1089 displacement combinations')
print(passed..' gesture tests passed')
