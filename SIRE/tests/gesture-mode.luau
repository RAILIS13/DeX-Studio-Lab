local Mode=require('../src/Integration/Input/GestureMode')
local count=0
for ms=0,1000 do
    local t=ms/1000
    local mode=Mode.choose(nil,t,true)
    assert(mode==(t>=.45 and 'drag' or 'scroll'))
    assert(Mode.choose(mode,t+10,true)==mode)
    assert(Mode.choose(nil,t,false)=='scroll')
    count+=1
end
print('PASS '..count..' gesture mode timing cases')
