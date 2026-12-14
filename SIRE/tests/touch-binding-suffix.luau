end)()
local uis={InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal()}
local gui={InputBegan=signal(),Destroying=signal(),Visible=true,Parent={},AbsolutePosition={X=10,Y=10},AbsoluteSize={X=100,Y=100},visibility=signal()}
function gui:GetPropertyChangedSignal() return self.visibility end
local taps,pans,cancels=0,0,0
local con=Gesture.bind(gui,uis,{tap=function() taps+=1 end,pan=function() pans+=1 end,cancel=function() cancels+=1 end})
local function input(x,y,state,kind) return {Position={X=x,Y=y},UserInputState=state,UserInputType=kind or 'Touch'} end
local function move(i,x,y,state) i.Position={X=x,Y=y}; i.UserInputState=state or 'Change'; uis.InputChanged:Fire(i) end
local function finish(i,x,y,state) i.Position={X=x,Y=y}; i.UserInputState=state or 'End'; uis.InputEnded:Fire(i) end
local function clean() assert(uis.InputChanged:Count()==0 and uis.InputEnded:Count()==0 and uis.WindowFocusReleased:Count()==0) end
local a=input(0,0,'Begin'); gui.InputBegan:Fire(a); move(a,40,40); gui.InputBegan:Fire(a); finish(a,40,40); assert(taps==0); clean()
local b=input(40,40,'Begin'); gui.InputBegan:Fire(b); local c=input(41,41,'Begin'); gui.InputBegan:Fire(c); move(c,90,90); finish(c,41,41); assert(taps==0); finish(b,41,41); assert(taps==1); clean()
local d=input(40,40,'Begin'); gui.InputBegan:Fire(d); move(d,70,70); finish(d,40,40); assert(taps==1 and pans==1); clean()
local e=input(40,40,'Begin'); gui.InputBegan:Fire(e); finish(e,40,40,'Cancel'); assert(taps==1 and cancels==1); clean()
local f=input(40,40,'Begin'); gui.InputBegan:Fire(f); gui.Visible=false; gui.visibility:Fire(); finish(f,40,40); assert(taps==1 and cancels==2); clean(); gui.Visible=true
local g=input(40,40,'Begin'); gui.InputBegan:Fire(g); uis.WindowFocusReleased:Fire(); finish(g,40,40); assert(taps==1 and cancels==3); clean()
local h=input(40,40,'Begin'); gui.InputBegan:Fire(h); gui.Destroying:Fire(); assert(cancels==4); clean(); assert(gui.InputBegan:Count()==0)
print('PASS 7 simulated signal scenarios: external start, two fingers, swipe, cancel, hide, focus, destroy')
