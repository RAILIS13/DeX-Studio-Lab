from .common import once

def patch(text):
    old="""			cons[1] = item.MouseButton1Down:Connect(function(X, Y) self:Trigger(item, 1, X, Y) end)
			cons[2] = item.MouseButton2Down:Connect(function(X, Y) self:Trigger(item, 2, X, Y) end)"""
    new="""			cons[1] = item.InputBegan:Connect(function(input)
				if input.UserInputState ~= Enum.UserInputState.Begin then return end
				local kind = input.UserInputType
				if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2 then
					if Lib.TouchGesture.inside(item,input.Position) and (not self.TouchAccept or self.TouchAccept(item,input.Position)) then
						self:Trigger(item,kind == Enum.UserInputType.MouseButton1 and 1 or 2,input.Position.X,input.Position.Y)
					end
				end
			end)
			cons[2] = Lib.TouchGesture.bind(item,service.UserInputService,{
				accept=function(pos) return not self.TouchAccept or self.TouchAccept(item,pos) end,
				begin=function() return {identity=self.TouchIdentity and self.TouchIdentity(item),pan=self.TouchPanStart and self.TouchPanStart()} end,
				pan=function(dx,dy,ctx,input,elapsed)
					if not ctx.mode then
						ctx.mode=Lib.GestureMode.choose(ctx.mode,elapsed,self.TouchDragStart~=nil)
						if ctx.mode=="drag" then
							ctx.cancelDrag=self.TouchDragStart(item,input,ctx.identity,dx,dy)
							if not ctx.cancelDrag then ctx.mode="scroll" end
						end
					end
					if ctx.mode=="scroll" and self.TouchPan then self.TouchPan(dx,dy,ctx.pan) end
				end,
				cancel=function(ctx) if ctx and ctx.cancelDrag then ctx.cancelDrag() end end,
				tap=function(input,ctx,duration)
					if self.TouchAccept and not self.TouchAccept(item,input.Position) then return end
					if self.TouchIdentity and self.TouchIdentity(item)~=ctx.identity then return end
					local button=duration>=0.5 and table.find(self.AllowedButtons,2) and 2 or 1
					if not table.find(self.AllowedButtons,button) then return end
					if self.LastButton~=button or self.LastItem~=item or self.LastTouchIdentity~=ctx.identity or self.Combo>=self.MaxCombo or tick()-self.ClickId>self.ComboTime then self.Combo=0 end
					self.LastButton,self.LastItem,self.LastTouchIdentity=button,item,ctx.identity
					self.Combo+=1; self.ClickId=tick()
					self.OnDown:Fire(item,self.Combo,button)
					self.OnRelease:Fire(item,self.Combo,button,Vector2.new(input.Position.X,input.Position.Y))
				end
			})"""
    return once(text,old,new)
