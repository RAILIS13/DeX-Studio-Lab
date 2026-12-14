-- DeX Studio Lab | Offline development tools
local Tokenizer = (function()
-- Local, conservative identifier suggestions. No execution or networking.
local A = {}
local keywords = {}
for word in ('and break do else elseif end false for function if in local nil not or repeat return then true until while continue type export const'):gmatch('%S+') do keywords[word] = true end
local function longClose(s,i)
    local eq = s:match('^%[(=*)%[',i)
    if eq == nil then return nil end
    local _, finish = s:find(']'..eq..']',i+2+#eq,true)
    if not finish then error('Unterminated long literal or comment',0) end
    return finish
end
function A.lex(s,step,rawLimit)
    local t, i, line = {}, 1, 1
    local function push(kind,j)
        if step then step('Lex',i,#s) end
        local raw=s:sub(i,j)
        if rawLimit and #t>=rawLimit then error('Raw token budget exceeded',0) end
        t[#t+1]={kind=kind,value=raw,first=i,last=j,line=line}
        local _,n=raw:gsub('\n',''); line=line+n; i=j+1
    end
    while i<=#s do
        local c=s:sub(i,i)
        if c:match('%s') then if c=='\n' then line=line+1 end; i=i+1
        elseif s:sub(i,i+1)=='--' then
            local j=longClose(s,i+2) or ((s:find('\n',i+2,true) or (#s+1))-1)
            push('comment',j)
        elseif c=='"' or c=="'" or c=='`' then
            local j=i+1
            while j<=#s do
                local d=s:sub(j,j)
                if d=='\\' then j=j+2 elseif d==c then break else j=j+1 end
            end
            if j>#s then error('Unterminated string',0) end
            push(c=='`' and 'interpolation' or 'string',j)
        elseif c=='[' then local j=longClose(s,i); if j then push('string',j) else push('symbol',i) end
        elseif c:match('[%a_]') then
            local j=i+1; while s:sub(j,j):match('[%w_]') do j=j+1 end
            local v=s:sub(i,j-1); push(keywords[v] and v~='type' and v~='export' and v~='const' and 'keyword' or 'id',j-1)
        elseif c:match('%d') or (c=='.' and s:sub(i+1,i+1):match('%d')) then
            -- Base-specific scan: e/E in a hexadecimal integer is a digit, not an exponent.
            local j=i
            local function digits(pattern)
                local count=0
                while j<=#s do
                    local d=s:sub(j,j)
                    if d:match(pattern) then count=count+1; j=j+1
                    elseif d=='_' then j=j+1 else break end
                end
                return count
            end
            local prefix=s:sub(i,i+1):lower()
            if prefix=='0x' or prefix=='0b' then
                j=i+2
                if digits(prefix=='0x' and '[%da-fA-F]' or '[01]')==0 then error('Invalid base literal',0) end
            else
                local count=digits('%d')
                if s:sub(j,j)=='.' and s:sub(j,j+1)~='..' then j=j+1; count=count+digits('%d') end
                if count==0 then error('Invalid numeric literal',0) end
                if s:sub(j,j):match('[eE]') then
                    j=j+1; if s:sub(j,j):match('[+-]') then j=j+1 end
                    if digits('%d')==0 then error('Invalid decimal exponent',0) end
                end
            end
            if s:sub(j,j):match('[%w_]') then error('Invalid numeric suffix',0) end
            push('number',j-1)
        else push('symbol',i) end
    end
    return t
end

A.keywords=keywords
return A

end)()
local Rules = (function()
local function lowerFirst(s) return s:sub(1,1):lower()..s:sub(2) end
local function clean(s)
    s=s:gsub('[^%w_ ]',' '):gsub('%s+(%w)',function(c) return c:upper() end):gsub('%s','')
    if s=='' or not s:match('^[%a_]') then return nil end
    s=lowerFirst(s); if Tokenizer.keywords[s] then s=s..'Value' end
    return s
end
local function generic(v)
    return v:match('^[vualp]%d+$') or v:match('^var_?%d+$') or v:match('^arg_?%d+$') or v:match('^tmp_?%d+$') or v:match('^local_?%d+$')
end
local function literal(t)
    if t and t.kind=='string' then return t.value:match('^["\']([%w_ ]+)["\']$') end
end

return {clean=clean,generic=generic,literal=literal}

end)()
local Knowledge = (function()
-- Domain evidence, not a trained model. Values are names, not types or probabilities.
return {
    methods={GetTags='tags',GetTagged='taggedInstances',GetTextBoundsAsync='textBounds',GetMass='mass',GetConnectedParts='connectedParts',GetPartsInPart='overlappingParts',GetPartBoundsInBox='overlappingParts',GetPartBoundsInRadius='overlappingParts',GetServerTimeNow='serverTime',GetDebugId='debugId',WorldToViewportPoint='viewportPoint',GetVelocityAtPosition='velocity',GetChildren='children',GetDescendants='descendants',GetPlayers='players',GetAttributes='attributes',GetFullName='fullName',GetPivot='pivot',GetBoundingBox='boundingBox',GetMouse='mouse',GetCharacterAppearanceAsync='appearance',GetPropertyChangedSignal='propertyChangedSignal',GetAttributeChangedSignal='attributeChangedSignal',FindFirstAncestor='ancestor',FindFirstAncestorOfClass='ancestor',IsA='matchesClass',IsDescendantOf='isDescendant',Raycast='raycastResult',Clone='clone',Connect='connection',Wait='eventValue',GetState='state',GetValue='value',GetAttribute='attributeValue',Lerp='interpolatedValue',Dot='dotProduct',Cross='crossProduct'},
    constructors={Vector3='vector',Vector2='vector',CFrame='transform',Color3='color',UDim2='size',UDim='dimension',RaycastParams='raycastParams',OverlapParams='overlapParams',TweenInfo='tweenInfo',NumberSequence='numberSequence',ColorSequence='colorSequence',Random='randomGenerator',DateTime='dateTime'},
    members={UserId='player',Character='player',CharacterAdded='player',Health='humanoid',WalkSpeed='humanoid',JumpPower='humanoid',Position='part',Anchored='part',AssemblyLinearVelocity='part',Magnitude='vector',Unit='vector',MouseButton1Click='button',Activated='button',Text='textObject',TextColor3='textObject',PlaybackSpeed='sound',SoundId='sound',FieldOfView='camera',CameraSubject='camera',WorldPosition='attachment',Hit='mouse',Instance='raycastResult',Normal='raycastResult'},
    calls={tonumber='numberValue',tostring='textValue',typeof='typeName',type='typeName',pcall='success',xpcall='success'},
    libraries={math={sin='sine',cos='cosine',atan2='angle',rad='radians',deg='degrees',round='roundedValue',noise='noiseValue',abs='absoluteValue',floor='roundedDown',ceil='roundedUp',clamp='clampedValue',random='randomValue',sqrt='squareRoot',min='minimum',max='maximum'},string={match='matchedText',gsub='replacedText',find='matchIndex',rep='repeatedText',format='formattedText',lower='lowercaseText',upper='uppercaseText',sub='substring',len='textLength',split='segments'},table={unpack='unpackedValue',freeze='frozenTable',concat='joinedText',clone='copiedTable',create='items',find='index',pack='packedValues'},os={clock='startTime',time='timestamp'},task={spawn='thread',defer='thread',delay='thread'}},
}

end)()
local ScopeParser = (function()
-- Original source-only parser. Unsupported syntax fails closed.
local P={}
local precedence={['or']=1,['and']=2,['<']=3,['>']=3,['<=']=3,['>=']=3,['~=']=3,['==']=3,['..']=4,['+']=5,['-']=5,['*']=6,['/']=6,['//']=6,['%']=6,['^']=8}
local right={['..']=true,['^']=true}
local compound={['+=']=true,['-=']=true,['*=']=true,['/=']=true,['//=']=true,['%=']=true,['^=']=true,['..=']=true}
local stop={['end']=true,['else']=true,['elseif']=true,['until']=true}
function P.parse(source,tokenLimit,step)
    local raw=Tokenizer.lex(source,step,(tokenLimit or 24000)*3)
    local t,occupied={},{}
    local i=1
    while i<=#raw do
        if step then step('Normalize tokens',i,#raw) end
        local x=raw[i]
        if x.kind=='interpolation' then error('Interpolated strings require manual review',0) end
        if x.kind=='id' then occupied[x.value]=true end
        if x.kind~='comment' then
            if x.kind=='symbol' then
                for _,n in ipairs({3,2}) do
                    local y=raw[i+n-1]
                    if y and y.kind=='symbol' and y.last-x.first+1==n then
                        local op=source:sub(x.first,y.last)
                        if precedence[op] or compound[op] or op=='...' or op=='::' or op=='->' then
                            x={kind='symbol',value=op,first=x.first,last=y.last,line=x.line}; i=i+n-1; break
                        end
                    end
                end
            end
            t[#t+1]=x
        end
        i=i+1
    end
    if #t>(tokenLimit or 24000) then error('Token budget exceeded',0) end
    local pos,depth=1,0
    local bindings,refs,scopes,assignments,calls,members,functions,loops,returns={},{},{},{},{},{},{},{},{}
    local scope={names={},parent=nil,fn=0}; scopes[1]=scope
    local function enter(fn) local s={names={},parent=scope,fn=fn or scope.fn}; scopes[#scopes+1]=s; scope=s end
    local function leave() scope=scope.parent end
    local function v(offset) local x=t[pos+(offset or 0)]; return x and x.value or '<eof>' end
    local function fail(msg) error(msg..' near token '..pos..' (line '..(t[pos] and t[pos].line or 0)..')',0) end
    local function take() if step then step('Parse references',pos,#t) end; local x=t[pos]; if not x then fail('Unexpected end') end; pos=pos+1; return x end
    local function accept(s) if v()==s then return take() end end
    local function expect(s) if v()~=s then fail('Expected '..s) end; return take() end
    local function identifier() local x=t[pos]; if not x or (x.kind~='id' and x.value~='type') then fail('Expected identifier') end; return take() end
    local function pushDepth() depth=depth+1; if depth>100 then fail('Nesting budget exceeded') end end
    local function popDepth() depth=depth-1 end
    local function lookup(name) local s=scope; while s do if s.names[name] then return s.names[name] end; s=s.parent end end
    local function bind(tok,role)
        local b={id=#bindings+1,name=tok.value,token=tok,role=role,refs={tok},fn=scope.fn,writes=0,captured=false}; bindings[#bindings+1]=b; scope.names[b.name]=b; refs[tok.first]=b.id; return b
    end
    local function reference(tok)
        local b=lookup(tok.value); if b then b.refs[#b.refs+1]=tok; refs[tok.first]=b.id; if b.fn~=scope.fn then b.captured=true end end
        return {kind='ref',name=tok.value,binding=b,token=tok}
    end
    local expr,block,func,statement
    local typeExpr
    local function typeAtom()
        pushDepth()
        local x=t[pos]
        if v()=='typeof' then fail('typeof type expression requires manual review') end
        local name
        if accept('{') then
            while v()~='}' do
                if accept('[') then typeExpr(); expect(']'); expect(':'); typeExpr()
                elseif t[pos] and (t[pos].kind=='id' or t[pos].kind=='string') and v(1)==':' then take(); take(); typeExpr()
                else typeExpr() end
                if not (accept(',') or accept(';')) then break end
            end
            expect('}')
        elseif accept('(') then
            if v()~=')' then repeat typeExpr() until not accept(',') end
            expect(')'); if accept('->') then typeExpr() end
        elseif x and (x.kind=='id' or x.kind=='string' or v()=='nil' or v()=='true' or v()=='false') then
            local tok=take(); name=tok.value
            if v()=='.' then reference(tok) end
            while accept('.') do identifier(); name=nil end
            if accept('<') then repeat typeExpr() until not accept(','); expect('>'); name=nil end
        else fail('Unsupported type annotation') end
        if accept('?') then name=nil end
        popDepth(); return name
    end
    typeExpr=function()
        local name=typeAtom()
        while v()=='|' or v()=='&' do take(); typeAtom(); name=nil end
        return name
    end
    local function annotatedName()
        local tok=identifier(); local annotation
        if accept(':') then annotation=typeExpr() end
        return {token=tok,annotation=annotation}
    end
    local function list() local out={expr(1)}; while accept(',') do out[#out+1]=expr(1) end; return out end
    local function record(lhs,rhs,decl)
        for j,l in ipairs(lhs) do
            local r=rhs[j]; local tail=rhs[#rhs]; local expands=j>#rhs and tail and tail.kind=='call'; if l.kind=='ref' and l.binding then l.binding.writes=l.binding.writes+1 end
            assignments[#assignments+1]={left=l,right=r,decl=decl,slot=expands and (j-#rhs+1) or 1,pack=not not expands,first=tail,owner=scope.fn}
        end
    end
    local function args()
        if accept('(') then local a={}; if v()~=')' then a=list() end; expect(')'); return a end
        if v()=='{' or (t[pos] and t[pos].kind=='string') then return {expr(9)} end
        fail('Expected call arguments')
    end
    local function postfix(node)
        while true do
            if accept('.') then local name=identifier().value; node={kind='member',base=node,name=name}; members[#members+1]=node
            elseif accept('[') then local key=expr(1); expect(']'); node={kind='index',base=node,key=key}
            elseif accept(':') then local name=identifier().value; node={kind='call',base=node,method=name,args=args()}; calls[#calls+1]=node
            elseif v()=='(' or v()=='{' or (t[pos] and t[pos].kind=='string') then node={kind='call',base=node,args=args()}; calls[#calls+1]=node
            else break end
        end
        return node
    end
    func=function(method)
        pushDepth(); local f={kind='function',params={}}; functions[#functions+1]=f; f.id=#functions; enter(f.id)
        if method then scope.names.self={id=0,name='self',refs={},fn=scope.fn,writes=0} end
        expect('(')
        if v()~=')' then
            repeat if accept('...') then if accept(':') then typeExpr() end; break end; local n=annotatedName(); local b=bind(n.token,'parameter'); b.annotation=n.annotation; f.params[#f.params+1]=b until not accept(',')
        end
        expect(')'); if accept(':') then f.returnAnnotation=typeExpr() end; block(); expect('end'); leave(); popDepth(); return f
    end
    expr=function(min)
        pushDepth(); local node; local x=t[pos]; local s=v()
        if s=='not' or s=='-' or s=='#' then take(); node={kind='unary',op=s,arg=expr(7)}
        elseif s=='function' then take(); node=func(false)
        elseif s=='if' then
            take(); local choices={}; expr(1); expect('then'); choices[#choices+1]=expr(1)
            while accept('elseif') do expr(1); expect('then'); choices[#choices+1]=expr(1) end
            expect('else'); choices[#choices+1]=expr(1); node={kind='choice',choices=choices}
        elseif accept('{') then
            node={kind='table'}
            while v()~='}' do
                if accept('[') then expr(1); expect(']'); expect('='); expr(1)
                elseif t[pos] and t[pos].kind=='id' and v(1)=='=' then take(); take(); expr(1)
                else expr(1) end
                if not (accept(',') or accept(';')) then break end
            end; expect('}')
        elseif accept('(') then node={kind='group',arg=expr(1)}; expect(')'); node=postfix(node)
        elseif x and (x.kind=='number' or x.kind=='string' or s=='nil' or s=='true' or s=='false' or s=='...') then take(); node={kind='literal',token=x}
        elseif x and (x.kind=='id' or s=='type') then node=postfix(reference(identifier()))
        else fail('Unsupported expression') end
        while precedence[v()] and precedence[v()]>=min do local op=take().value; local p=precedence[op]; node={kind='binary',op=op,left=node,right=expr(right[op] and p or p+1)} end
        popDepth(); return node
    end
    statement=function()
        local s=v()
        if accept(';') then return
        elseif accept('local') then
            if accept('function') then local b=bind(identifier(),'function'); local f=func(false); record({{kind='ref',binding=b}},{f},true)
            else
                local names={annotatedName()}; while accept(',') do names[#names+1]=annotatedName() end
                local rhs={}; if accept('=') then rhs=list() end
                local lhs={}; for _,n in ipairs(names) do local b=bind(n.token,'local'); b.annotation=n.annotation; lhs[#lhs+1]={kind='ref',binding=b} end; record(lhs,rhs,true)
            end
        elseif accept('function') then
            local target=reference(identifier()); local method=false
            while accept('.') do target={kind='member',base=target,name=identifier().value} end
            if accept(':') then method=true; target={kind='member',base=target,name=identifier().value} end
            record({target},{func(method)},false)
        elseif accept('if') then
            expr(1); expect('then'); enter(); block(); leave()
            while accept('elseif') do expr(1); expect('then'); enter(); block(); leave() end
            if accept('else') then enter(); block(); leave() end; expect('end')
        elseif accept('while') then expr(1); expect('do'); enter(); block(); leave(); expect('end')
        elseif accept('repeat') then enter(); block(); expect('until'); expr(1); leave()
        elseif accept('do') then enter(); block(); leave(); expect('end')
        elseif accept('for') then
            local names={identifier()}; local mode,values
            if accept('=') then mode='numeric'; values=list(); if #values<2 or #values>3 then fail('Invalid numeric loop') end
            else mode='generic'; while accept(',') do names[#names+1]=identifier() end; expect('in'); values=list() end
            expect('do'); enter(); local bs={}; for _,tok in ipairs(names) do bs[#bs+1]=bind(tok,'loop') end; loops[#loops+1]={mode=mode,values=values,bindings=bs}; block(); leave(); expect('end')
        elseif accept('return') then local values={}; if v()~='<eof>' and not stop[v()] and v()~=';' then values=list() end; returns[#returns+1]={owner=scope.fn,values=values}; accept(';')
        elseif accept('break') or accept('continue') then return
        else
            local first=expr(1); local lhs={first}; while accept(',') do lhs[#lhs+1]=expr(1) end
            if accept('=') then for _,l in ipairs(lhs) do if l.kind~='ref' and l.kind~='member' and l.kind~='index' then fail('Invalid assignment target') end end; record(lhs,list(),false)
            elseif compound[v()] then local op=take().value; if #lhs~=1 or (first.kind~='ref' and first.kind~='member' and first.kind~='index') then fail('Invalid compound assignment') end; record(lhs,{{kind='binary',op=op:sub(1,-2),left=first,right=expr(1)}},false)
            elseif #lhs~=1 or first.kind~='call' then fail('Unsupported statement '..s) end
        end
    end
    block=function() pushDepth(); while v()~='<eof>' and not stop[v()] do statement() end; popDepth() end
    block(); if pos<=#t then fail('Unexpected block terminator') end
    return {tokens=t,bindings=bindings,refs=refs,occupied=occupied,assignments=assignments,calls=calls,members=members,functions=functions,loops=loops,scopes=scopes,returns=returns}
end
return P

end)()
local Roles = (function()
-- Original naming hints. Hints describe syntax, not proven runtime types.
return {
    events={Heartbeat={'deltaTime'},RenderStepped={'deltaTime'},Stepped={'time','deltaTime'},PreSimulation={'deltaTime'},PostSimulation={'deltaTime'},InputBegan={'input','gameProcessed'},InputEnded={'input','gameProcessed'},InputChanged={'input','gameProcessed'},ChildAdded={'child'},ChildRemoved={'child'},DescendantAdded={'descendant'},DescendantRemoving={'descendant'},CharacterAdded={'character'},CharacterRemoving={'character'},PlayerAdded={'player'},PlayerRemoving={'player'},Touched={'otherPart'},TouchEnded={'otherPart'}},
    arguments={
        ['math.clamp']={'value','minimum','maximum'},['math.rad']={'degrees'},['math.deg']={'radians'},['math.floor']={'value'},['math.sqrt']={'value'},['table.insert']={'items','item'},['table.remove']={'items','index'},['table.find']={'items','item'},['string.sub']={'text','startIndex','endIndex'},['string.find']={'text','pattern','startIndex'},['string.gsub']={'text','pattern','replacement'},['string.split']={'text','separator'},['task.wait']={'duration'},['Vector3.new']={'x','y','z'},['Vector2.new']={'x','y'},['Color3.fromRGB']={'red','green','blue'},['buffer.create']={'size'},['buffer.len']={'dataBuffer'},['buffer.readu8']={'dataBuffer','offset'},['buffer.readu16']={'dataBuffer','offset'},['buffer.readu32']={'dataBuffer','offset'},['buffer.writeu8']={'dataBuffer','offset','value'},['buffer.writeu16']={'dataBuffer','offset','value'},['buffer.writeu32']={'dataBuffer','offset','value'},
    },
    methodArguments={WaitForChild={'childName','timeout'},FindFirstChild={'childName','recursive'},SetAttribute={'attributeName','attributeValue'},GetAttribute={'attributeName'},TakeDamage={'damage'},MoveTo={'destination'},PivotTo={'transform'},GetPropertyChangedSignal={'propertyName'},GetAttributeChangedSignal={'attributeName'},Raycast={'origin','direction','raycastParams'},Lerp={'target','alpha'},IsA={'className'}},
    resultPacks={pcall={'success','result'},xpcall={'success','result'},['string.find']={'startIndex','endIndex'},['string.gsub']={'replacedText','replacementCount'},['math.modf']={'integerPart','fractionalPart'},WorldToViewportPoint={'viewportPoint','onScreen'},GetBoundingBox={'boundingTransform','boundingSize'}},
    memberValues={Health='health',MaxHealth='maxHealth',WalkSpeed='walkSpeed',JumpPower='jumpPower',Position='position',Size='size',CFrame='transform',Transparency='transparency',Text='text',Visible='visible',Enabled='enabled',Color='color',Name='name',Parent='parent',Volume='volume',FieldOfView='fieldOfView',AssemblyLinearVelocity='velocity',Magnitude='magnitude',UserId='userId',Value='value'},
    constructors={['Color3.fromRGB']='color',['Color3.fromHSV']='color',['CFrame.Angles']='rotation',['CFrame.lookAt']='transform',['Vector3.zero']='vector',['Vector2.zero']='vector',['UDim2.fromScale']='size',['UDim2.fromOffset']='size',['DateTime.now']='dateTime',['buffer.create']='dataBuffer',['buffer.fromstring']='dataBuffer'},
    typeRoles={}
}

end)()
local ApiCatalog = (function()
-- Generated from public Luau LSP None definitions; names/simple signatures only.
local C={types={},libraries={},globals={},enums={}}
C.types["Accessory"]={parent="Accoutrement",members={["AccessoryType"]="p:EnumAccessoryType"}}
C.types["AccessoryDescription"]={parent="Instance",members={["AccessoryType"]="p:EnumAccessoryType",["AssetId"]="p:number",["GetAppliedInstance"]="m:Instance",["Instance"]="p:Instance",["IsLayered"]="p:boolean",["Order"]="p:number",["Position"]="p:Vector3",["Rotation"]="p:Vector3",["Scale"]="p:Vector3"}}
C.types["AccountService"]={parent="Instance",members={}}
C.types["Accoutrement"]={parent="Instance",members={["AttachmentForward"]="p:Vector3",["AttachmentPoint"]="p:CFrame",["AttachmentPos"]="p:Vector3",["AttachmentRight"]="p:Vector3",["AttachmentUp"]="p:Vector3"}}
C.types["AchievementService"]={parent="Instance",members={}}
C.types["ActivityHistoryEventService"]={parent="Instance",members={}}
C.types["Actor"]={parent="Model",members={["BindToMessage"]="m:RBXScriptConnection",["BindToMessageParallel"]="m:RBXScriptConnection",["SendMessage"]="m:?"}}
C.types["AdGui"]={parent="SurfaceGuiBase",members={["AdShape"]="p:EnumAdShape",["EnableVideoAds"]="p:boolean",["FallbackImage"]="p:ContentId",["FallbackImageContent"]="p:Content",["Status"]="p:EnumAdUnitStatus"}}
C.types["AdPlacement"]={parent="Instance",members={["ActivationInstance"]="p:Instance",["AdFormat"]="p:EnumAdFormat",["PlacementId"]="p:number",["RewardId"]="p:string",["RewardImageContent"]="p:Content",["RewardName"]="p:string",["Visible"]="p:boolean"}}
C.types["AdPortal"]={parent="Instance",members={["Status"]="p:EnumAdUnitStatus"}}
C.types["AdService"]={parent="Instance",members={["CreateAdRewardFromDevProductId"]="m:AdReward",["GetAdAvailabilityNowAsync"]="m:?",["GetCampaignEligibilityAsync"]="m:?",["RegisterAdOpportunityAsync"]="m:nil",["RegisterDisclosureButton"]="m:nil",["RegisterImpressionSource"]="m:nil",["ShowRewardedVideoAdAsync"]="m:EnumShowAdResult",["ShowVideoAd"]="m:nil",["UnregisterAdOpportunity"]="m:nil"}}
C.types["AdvancedDragger"]={parent="Instance",members={}}
C.types["AirController"]={parent="ControllerBase",members={["BalanceMaxTorque"]="p:number",["BalanceSpeed"]="p:number",["LinearImpulse"]="p:Vector3",["MaintainAngularMomentum"]="p:boolean",["MaintainLinearMomentum"]="p:boolean",["MoveMaxForce"]="p:number",["TurnMaxTorque"]="p:number",["TurnSpeedFactor"]="p:number"}}
C.types["AlignOrientation"]={parent="Constraint",members={["AlignType"]="p:EnumAlignType",["CFrame"]="p:CFrame",["LookAtPosition"]="p:Vector3",["MaxAngularVelocity"]="p:number",["MaxTorque"]="p:number",["Mode"]="p:EnumOrientationAlignmentMode",["PrimaryAxis"]="p:Vector3",["PrimaryAxisOnly"]="p:boolean",["ReactionTorqueEnabled"]="p:boolean",["Responsiveness"]="p:number",["RigidityEnabled"]="p:boolean",["SecondaryAxis"]="p:Vector3"}}
C.types["AlignPosition"]={parent="Constraint",members={["ApplyAtCenterOfMass"]="p:boolean",["ForceLimitMode"]="p:EnumForceLimitMode",["ForceRelativeTo"]="p:EnumActuatorRelativeTo",["MaxAxesForce"]="p:Vector3",["MaxForce"]="p:number",["MaxVelocity"]="p:number",["Mode"]="p:EnumPositionAlignmentMode",["Position"]="p:Vector3",["ReactionForceEnabled"]="p:boolean",["Responsiveness"]="p:number",["RigidityEnabled"]="p:boolean"}}
C.types["AnalyticsService"]={parent="Instance",members={["FireCustomEvent"]="m:nil",["FireEvent"]="m:nil",["FireInGameEconomyEvent"]="m:nil",["FireLogEvent"]="m:nil",["FirePlayerProgressionEvent"]="m:nil",["GetDurationLoggerTimestamp"]="m:number",["GetPlayerSegmentsAsync"]="m:?",["LogCustomEvent"]="m:nil",["LogEconomyEvent"]="m:nil",["LogFunnelStepEvent"]="m:nil",["LogJourneyEvent"]="m:nil",["LogOnboardingFunnelStepEvent"]="m:nil",["LogProgressionCompleteEvent"]="m:nil",["LogProgressionEvent"]="m:nil",["LogProgressionFailEvent"]="m:nil",["LogProgressionStartEvent"]="m:nil"}}
C.types["AngularVelocity"]={parent="Constraint",members={["AngularVelocity"]="p:Vector3",["MaxTorque"]="p:number",["ReactionTorqueEnabled"]="p:boolean",["RelativeTo"]="p:EnumActuatorRelativeTo"}}
C.types["AnimatedImageService"]={parent="Instance",members={}}
C.types["Animation"]={parent="Instance",members={["AnimationContent"]="p:Content",["AnimationId"]="p:ContentId"}}
C.types["AnimationClip"]={parent="Instance",members={["Length"]="p:number",["Loop"]="p:boolean",["Priority"]="p:EnumAnimationPriority"}}
C.types["AnimationClipProvider"]={parent="Instance",members={["AddAnimatedImageClipAsync"]="m:nil",["GetAnimatedImageClipFramesAsync"]="m:?",["GetAnimatedImageClipsAsync"]="m:?",["GetAnimatedImageClipsChangedSignal"]="m:RBXScriptSignal",["GetAnimatedImageFrameIndexAtTimeAsync"]="m:number",["GetAnimationClipAsync"]="m:AnimationClip",["GetAnimations"]="m:Instance",["GetAnimationsAsync"]="m:Instance",["GetClipEvaluatorAsync"]="m:ClipEvaluator",["RegisterActiveAnimationClip"]="m:ContentId",["RegisterAnimationClip"]="m:ContentId"}}
C.types["AnimationConstraint"]={parent="Constraint",members={["AngularDamping"]="p:number",["AngularStrength"]="p:number",["IsKinematic"]="p:boolean",["LinearDamping"]="p:number",["LinearStrength"]="p:number",["MaxForce"]="p:number",["MaxTorque"]="p:number",["Transform"]="p:CFrame"}}
C.types["AnimationController"]={parent="Instance",members={["GetPlayingAnimationTracks"]="m:?",["LoadAnimation"]="m:AnimationTrack"}}
C.types["AnimationFromVideoCreatorService"]={parent="Instance",members={}}
C.types["AnimationFromVideoCreatorStudioService"]={parent="Instance",members={}}
C.types["AnimationGraphDefinition"]={parent="AnimationClip",members={}}
C.types["AnimationImportData"]={parent="BaseImportData",members={["ForceNewVersion"]="p:boolean",["VersionedAssetId"]="p:number"}}
C.types["AnimationNode"]={parent="Object",members={}}
C.types["AnimationNodeDefinition"]={parent="Instance",members={["AddInputPin"]="m:nil",["GetOrderedInputPinNames"]="m:?",["InputPinsChanged"]="e:RBXScriptSignal",["NodeId"]="p:string",["NodeType"]="p:EnumAnimationNodeType",["RemoveInputPin"]="m:nil",["SetOrderedInputPinNames"]="m:nil"}}
C.types["AnimationPlayer"]={parent="Instance",members={["AnimationContent"]="p:Content",["AutoPlay"]="p:boolean",["Enabled"]="p:boolean",["Ended"]="e:RBXScriptSignal",["GetParameter"]="m:any",["IsPlaying"]="p:boolean",["Loop"]="p:boolean",["Pause"]="m:nil",["Play"]="m:nil",["SetParameter"]="m:nil",["Speed"]="p:number",["Stop"]="m:nil",["Stopped"]="e:RBXScriptSignal",["TimePosition"]="p:number"}}
C.types["AnimationRigData"]={parent="Instance",members={["Inspect"]="m:?",["LoadFromModel"]="m:boolean"}}
C.types["AnimationStreamTrack"]={parent="Instance",members={["Animation"]="p:TrackerStreamAnimation",["FACSDataLod"]="p:EnumFACSDataLod",["IsPlaying"]="p:boolean",["Priority"]="p:EnumAnimationPriority",["WeightCurrent"]="p:number",["WeightTarget"]="p:number"}}
C.types["AnimationTrack"]={parent="Instance",members={["AdjustSpeed"]="m:nil",["AdjustWeight"]="m:nil",["Animation"]="p:Animation",["DidLoop"]="e:RBXScriptSignal",["Ended"]="e:RBXScriptSignal",["GetInternalDebugData"]="m:?",["GetMarkerReachedSignal"]="m:RBXScriptSignal",["GetParameter"]="m:any",["GetParameterDefaults"]="m:?",["GetTargetInstance"]="m:Instance",["GetTargetNames"]="m:?",["GetTimeOfKeyframe"]="m:number",["IsPlaying"]="p:boolean",["KeyframeReached"]="e:RBXScriptSignal",["Length"]="p:number",["Looped"]="p:boolean",["Play"]="m:nil",["Priority"]="p:EnumAnimationPriority",["SetParameter"]="m:nil",["SetTargetInstance"]="m:nil",["Speed"]="p:number",["Stop"]="m:nil",["Stopped"]="e:RBXScriptSignal",["TimePosition"]="p:number",["WeightCurrent"]="p:number",["WeightTarget"]="p:number"}}
C.types["AnimationValueNodeDefinition"]={parent="Instance",members={["NodeId"]="p:string",["NodeType"]="p:EnumAnimationValueNodeType"}}
C.types["AnimationValueOutputDefinition"]={parent="Instance",members={}}
C.types["Animator"]={parent="Instance",members={["AnimationPlayed"]="e:RBXScriptSignal",["ApplyJointVelocities"]="m:nil",["EvaluationThrottled"]="p:boolean",["GetPlayingAnimationTracks"]="m:?",["GetTrackByAnimationId"]="m:AnimationTrack",["LoadAnimation"]="m:AnimationTrack",["PreferLodEnabled"]="p:boolean",["RegisterEvaluationParallelCallback"]="m:nil",["RootMotion"]="p:CFrame",["RootMotionWeight"]="p:number",["StepAnimations"]="m:nil"}}
C.types["Annotation"]={parent="Instance",members={}}
C.types["AnnotationsService"]={parent="Instance",members={}}
C.types["AppAgeSignalsService"]={parent="Instance",members={}}
C.types["AppHandle"]={parent="Object",members={["Call"]="m:string",["Close"]="m:string",["ExecuteLuau"]="m:string",["RunTest"]="m:string"}}
C.types["AppLifecycleObserverService"]={parent="Instance",members={}}
C.types["AppRatingPromptService"]={parent="Instance",members={}}
C.types["AppStorageService"]={parent="LocalStorageService",members={}}
C.types["AppUpdateService"]={parent="Instance",members={}}
C.types["ArcHandles"]={parent="HandlesBase",members={["Axes"]="p:Axes",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseDrag"]="e:RBXScriptSignal",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal"}}
C.types["AssetCounterService"]={parent="Instance",members={}}
C.types["AssetDeliveryProxy"]={parent="Instance",members={["Interface"]="p:string",["Port"]="p:number",["StartServer"]="p:boolean"}}
C.types["AssetImportService"]={parent="Instance",members={}}
C.types["AssetImportSession"]={parent="ImportSession",members={}}
C.types["AssetManagerService"]={parent="Instance",members={}}
C.types["AssetPatchSettings"]={parent="Instance",members={["ContentId"]="p:string",["OutputPath"]="p:string",["PatchId"]="p:string"}}
C.types["AssetQualityService"]={parent="Instance",members={}}
C.types["AssetService"]={parent="Instance",members={["ComposeDecalAsync"]="m:nil",["CreateAssetAsync"]="m:?",["CreateAssetVersionAsync"]="m:?",["CreateDataModelContentAsync"]="m:?",["CreateDecalAsync"]="m:Decal",["CreateEditableImage"]="m:EditableImage",["CreateEditableImageAsync"]="m:EditableImage",["CreateEditableMesh"]="m:EditableMesh",["CreateEditableMeshAsync"]="m:EditableMesh",["CreateMeshPartAsync"]="m:MeshPart",["CreatePlaceAsync"]="m:number",["CreatePlaceInPlayerInventoryAsync"]="m:number",["CreateSurfaceAppearanceAsync"]="m:SurfaceAppearance",["CreateTextureAsync"]="m:Texture",["GetAssetIdsForPackage"]="m:?",["GetAssetIdsForPackageAsync"]="m:?",["GetAudioMetadataAsync"]="m:?",["GetBundleDetailsAsync"]="m:?",["GetComposedDecalLayers"]="m:?",["GetCreatorAssetID"]="m:number",["GetGamePlacesAsync"]="m:Instance",["GetLatestVersionUriAsync"]="m:Content",["LoadAssetAsync"]="m:Instance",["PromptCreatePlatformContentAsync"]="m:?",["PromptImportAnimationClipFromVideoAsync"]="m:?",["SavePlaceAsync"]="m:nil",["SearchAudio"]="m:AudioPages",["SearchAudioAsync"]="m:AudioPages"}}
C.types["AssetSoundEffect"]={parent="CustomSoundEffect",members={}}
C.types["Atmosphere"]={parent="Instance",members={["Color"]="p:Color3",["Decay"]="p:Color3",["Density"]="p:number",["Glare"]="p:number",["Haze"]="p:number",["Offset"]="p:number",["StartDistance"]="p:number"}}
C.types["AtmosphereSensor"]={parent="SensorBase",members={["AirDensity"]="p:number",["RelativeWindVelocity"]="p:Vector3"}}
C.types["Attachment"]={parent="Instance",members={["Axis"]="p:Vector3",["CFrame"]="p:CFrame",["GetAxis"]="m:Vector3",["GetConstraints"]="m:?",["GetSecondaryAxis"]="m:Vector3",["Orientation"]="p:Vector3",["Position"]="p:Vector3",["SecondaryAxis"]="p:Vector3",["SetAxis"]="m:nil",["SetSecondaryAxis"]="m:nil",["Visible"]="p:boolean",["WorldAxis"]="p:Vector3",["WorldCFrame"]="p:CFrame",["WorldOrientation"]="p:Vector3",["WorldPosition"]="p:Vector3",["WorldSecondaryAxis"]="p:Vector3"}}
C.types["AudioAnalyzer"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetSpectrum"]="m:?",["PeakLevel"]="p:number",["RmsLevel"]="p:number",["SpectrumEnabled"]="p:boolean",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioChannelMixer"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioChannelSplitter"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioChorus"]={parent="Instance",members={["Bypass"]="p:boolean",["Depth"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Mix"]="p:number",["Rate"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioCompressor"]={parent="Instance",members={["Attack"]="p:number",["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["MakeupGain"]="p:number",["Ratio"]="p:number",["Release"]="p:number",["Threshold"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioDeviceInput"]={parent="Instance",members={["AccessType"]="p:EnumAccessModifierType",["Active"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetUserIdAccessList"]="m:?",["Muted"]="p:boolean",["Player"]="p:Player",["SetUserIdAccessList"]="m:nil",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioDeviceOutput"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Player"]="p:Player",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioDistortion"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Level"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioEcho"]={parent="Instance",members={["Bypass"]="p:boolean",["DelayTime"]="p:number",["DryLevel"]="p:number",["Feedback"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["RampTime"]="p:number",["WetLevel"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioEmitter"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AudioInteractionGroup"]="p:string",["DiffractionEnabled"]="p:EnumSimulationMode",["DistanceAttenuationBounds"]="p:NumberRange",["DistanceAttenuationMode"]="p:EnumDistanceAttenuationMode",["GetAngleAttenuation"]="m:?",["GetAudibilityFor"]="m:number",["GetConnectedWires"]="m:?",["GetDistanceAttenuation"]="m:?",["GetInputPins"]="m:?",["GetInteractingListeners"]="m:?",["GetOutputPins"]="m:?",["OcclusionEnabled"]="p:EnumSimulationMode",["PositionInstance"]="p:Instance",["PositionType"]="p:EnumEmitterPositionType",["ReverbEnabled"]="p:EnumSimulationMode",["SetAngleAttenuation"]="m:nil",["SetDistanceAttenuation"]="m:nil",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioEqualizer"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["HighGain"]="p:number",["LowGain"]="p:number",["MidGain"]="p:number",["MidRange"]="p:NumberRange",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFader"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFilter"]={parent="Instance",members={["Bypass"]="p:boolean",["FilterType"]="p:EnumAudioFilterType",["Frequency"]="p:number",["Gain"]="p:number",["GetConnectedWires"]="m:?",["GetGainAt"]="m:number",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Q"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFlanger"]={parent="Instance",members={["Bypass"]="p:boolean",["Depth"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Mix"]="p:number",["Rate"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFocusService"]={parent="Instance",members={}}
C.types["AudioGate"]={parent="Instance",members={["Attack"]="p:number",["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Release"]="p:number",["Threshold"]="p:NumberRange",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioLimiter"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["MaxLevel"]="p:number",["Release"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioListener"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AudioInteractionGroup"]="p:string",["DiffractionEnabled"]="p:EnumSimulationMode",["GetAngleAttenuation"]="m:?",["GetAudibilityFor"]="m:number",["GetConnectedWires"]="m:?",["GetDistanceAttenuation"]="m:?",["GetInputPins"]="m:?",["GetInteractingEmitters"]="m:?",["GetOutputPins"]="m:?",["OcclusionEnabled"]="p:EnumSimulationMode",["PositionInstance"]="p:Instance",["PositionType"]="p:EnumListenerPositionType",["ReverbEnabled"]="p:EnumSimulationMode",["SetAngleAttenuation"]="m:nil",["SetDistanceAttenuation"]="m:nil",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioPages"]={parent="Pages",members={}}
C.types["AudioPitchShifter"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Pitch"]="p:number",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioPlayer"]={parent="Instance",members={["Asset"]="p:ContentId",["AudioContent"]="p:Content",["AutoLoad"]="p:boolean",["AutoPlay"]="p:boolean",["Cancel"]="m:boolean",["Ended"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetWaveformAsync"]="m:?",["IsPlaying"]="p:boolean",["IsReady"]="p:boolean",["LoopRegion"]="p:NumberRange",["Looped"]="e:RBXScriptSignal",["Looping"]="p:boolean",["Play"]="m:number",["PlaybackRegion"]="p:NumberRange",["PlaybackSpeed"]="p:number",["Stop"]="m:number",["TimeLength"]="p:number",["TimePosition"]="p:number",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioRecorder"]={parent="Instance",members={["CanRecordAsync"]="m:boolean",["Clear"]="m:nil",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetTemporaryContent"]="m:Content",["GetUnrecordableInstancesAsync"]="m:?",["IsRecording"]="p:boolean",["Layout"]="p:EnumAudioChannelLayout",["RecordAsync"]="m:nil",["Stop"]="m:nil",["TimeLength"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioReverb"]={parent="Instance",members={["Bypass"]="p:boolean",["DecayRatio"]="p:number",["DecayTime"]="p:number",["Density"]="p:number",["Diffusion"]="p:number",["DryLevel"]="p:number",["EarlyDelayTime"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["HighCutFrequency"]="p:number",["LateDelayTime"]="p:number",["LowShelfFrequency"]="p:number",["LowShelfGain"]="p:number",["ReferenceFrequency"]="p:number",["WetLevel"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioSearchParams"]={parent="Instance",members={["Album"]="p:string",["Artist"]="p:string",["AudioSubType"]="p:EnumAudioSubType",["MaxDuration"]="p:number",["MaxPageSize"]="p:number",["MinDuration"]="p:number",["SearchKeyword"]="p:string",["SortType"]="p:EnumAudioSortType",["Tag"]="p:string",["Title"]="p:string"}}
C.types["AudioSpeechToText"]={parent="Instance",members={["Enabled"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Text"]="p:string",["VoiceDetected"]="p:boolean",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioStreamReader"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["Peek"]="m:number",["Read"]="m:number",["SampleFormat"]="p:EnumAudioSampleFormat",["SampleRate"]="p:number",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioStreamWriter"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["SampleFormat"]="p:EnumAudioSampleFormat",["SampleRate"]="p:number",["Space"]="m:number",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal",["Write"]="m:number"}}
C.types["AudioTextToSpeech"]={parent="Instance",members={["AutoLocalize"]="p:boolean",["Ended"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetWaveformAsync"]="m:?",["IsLoaded"]="p:boolean",["IsPlaying"]="p:boolean",["LoadAsync"]="m:EnumAssetFetchStatus",["Looped"]="e:RBXScriptSignal",["Looping"]="p:boolean",["Pause"]="m:nil",["Pitch"]="p:number",["Play"]="m:nil",["PlaybackSpeed"]="p:number",["Speed"]="p:number",["Text"]="p:string",["TimeLength"]="p:number",["TimePosition"]="p:number",["Unload"]="m:nil",["VoiceId"]="p:string",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioTremolo"]={parent="Instance",members={["Bypass"]="p:boolean",["Depth"]="p:number",["Duty"]="p:number",["Frequency"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Shape"]="p:number",["Skew"]="p:number",["Square"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioWindSynthesizer"]={parent="Instance",members={["Enabled"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["PositionInstance"]="p:Instance",["PositionType"]="p:EnumAudioPositionType",["Profile"]="p:EnumWindSoundProfile",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AuroraScript"]={parent="LuaSourceContainer",members={["AddTo"]="m:nil",["EnableCulling"]="p:boolean",["EnableLOD"]="p:boolean",["IsOnInstance"]="m:boolean",["LODCriticality"]="p:number",["Priority"]="p:number",["RemoveFrom"]="m:nil",["SignalFired"]="m:RBXScriptSignal",["Source"]="p:ProtectedString"}}
C.types["AuroraScriptObject"]={parent="Instance",members={["FrameId"]="p:number",["LODLevel"]="p:number",["PriorFrameInvoked"]="p:number"}}
C.types["AuroraScriptService"]={parent="Instance",members={["FindBinding"]="m:Object",["FindBindings"]="m:?",["GetAllCollections"]="m:?",["GetLocalFrameId"]="m:number",["SendMessage"]="m:nil",["getBehaviors"]="m:?",["getBehaviorsForInstance"]="m:?",["getInstancesForBehavior"]="m:?"}}
C.types["AuroraService"]={parent="Instance",members={["FixedRateTick"]="e:RBXScriptSignal",["GetPredictedInstances"]="m:?",["GetRemoteWorldStepId"]="m:number",["GetServerView"]="m:Instance",["GetWorldStepId"]="m:number",["HashRoundingPoint"]="p:number",["IgnoreRotation"]="p:boolean",["IsInstancePredicted"]="m:boolean",["LockStepIdOffset"]="p:boolean",["PlayInputRecording"]="m:nil",["RollbackOffset"]="p:number",["SetReplicationLag"]="m:nil",["ShowDebugVisualizer"]="m:nil",["StartInputRecording"]="m:nil",["StartPrediction"]="m:nil",["Step"]="e:RBXScriptSignal",["StepPhysics"]="m:nil",["StopInputRecording"]="m:nil",["StopPrediction"]="m:nil",["UpdateProperties"]="m:nil"}}
C.types["AvatarAbilityRules"]={parent="Instance",members={}}
C.types["AvatarAccessoryRules"]={parent="Instance",members={["AccessoryMode"]="p:EnumAvatarSettingsAccessoryMode",["BackAccessoryOverride"]="p:number",["EnableEmissives"]="p:boolean",["EnableSound"]="p:boolean",["EnableSpawnEffects"]="p:boolean",["EnableVFX"]="p:boolean",["FaceAccessoryOverride"]="p:number",["FrontAccessoryOverride"]="p:number",["HairAccessoryOverride"]="p:number",["HeadAccessoryOverride"]="p:number",["LimitBounds"]="p:Vector3",["LimitMethod"]="p:EnumAvatarSettingsAccessoryLimitMethod",["NeckAccessoryOverride"]="p:number",["ShoulderAccessoryOverride"]="p:number",["WaistAccessoryOverride"]="p:number"}}
C.types["AvatarAnimationRules"]={parent="Instance",members={["AnimationPacksMode"]="p:EnumAvatarSettingsAnimationPacksMode",["CheerEmoteOverride"]="p:number",["ClimbAnimationOverride"]="p:number",["Dance2EmoteOverride"]="p:number",["Dance3EmoteOverride"]="p:number",["DanceEmoteOverride"]="p:number",["FallAnimationOverride"]="p:number",["IdleAltAnimationOverride"]="p:number",["IdleAnimationOverride"]="p:number",["JumpAnimationOverride"]="p:number",["LaughEmoteOverride"]="p:number",["MoodAnimationOverride"]="p:number",["PointEmoteOverride"]="p:number",["RunAnimationOverride"]="p:number",["SwimAnimationOverride"]="p:number",["SwimIdleAnimationOverride"]="p:number",["WalkAnimationOverride"]="p:number",["WaveEmoteOverride"]="p:number"}}
C.types["AvatarBodyRules"]={parent="Instance",members={["AvatarType"]="p:EnumGameAvatarType",["BuildMode"]="p:EnumAvatarSettingsBuildMode",["CustomBuildBodyType"]="p:NumberRange",["CustomBuildHead"]="p:NumberRange",["CustomBuildHeight"]="p:NumberRange",["CustomBuildProportions"]="p:NumberRange",["CustomBuildWidth"]="p:NumberRange",["CustomWorldHeight"]="p:NumberRange",["HeadOverride"]="p:number",["LeftArmOverride"]="p:number",["LeftLegOverride"]="p:number",["RightArmOverride"]="p:number",["RightLegOverride"]="p:number",["ScaleMode"]="p:EnumAvatarSettingsScaleMode",["TorsoOverride"]="p:number"}}
C.types["AvatarChatService"]={parent="Instance",members={}}
C.types["AvatarClothingRules"]={parent="Instance",members={["ClassicPantsOverride"]="p:number",["ClassicShirtOverride"]="p:number",["ClassicTShirtOverride"]="p:number",["ClothingMode"]="p:EnumAvatarSettingsClothingMode",["DressSkirtAccessoryOverride"]="p:number",["JacketAccessoryOverride"]="p:number",["LeftShoeAccessoryOverride"]="p:number",["LimitBounds"]="p:Vector3",["PantsAccessoryOverride"]="p:number",["RightShoeAccessoryOverride"]="p:number",["ShirtAccessoryOverride"]="p:number",["ShortsAccessoryOverride"]="p:number",["SweaterAccessoryOverride"]="p:number",["TShirtAccessoryOverride"]="p:number"}}
C.types["AvatarCollisionRules"]={parent="Instance",members={["BodyPartsCollidableOnDeath"]="p:boolean",["CollisionMode"]="p:EnumAvatarSettingsCollisionMode",["HitboxSize"]="p:Vector3",["SingleColliderSize"]="p:Vector3",["TouchAndQueryDetectionMode"]="p:EnumAvatarSettingsTouchAndQueryDetectionMode"}}
C.types["AvatarCreationService"]={parent="Instance",members={["AutoSetupAvatarAsync"]="m:string",["AutoSetupAvatarNewAsync"]="m:string",["AvatarAssetModerationCompleted"]="e:RBXScriptSignal",["AvatarModerationCompleted"]="e:RBXScriptSignal",["AvatarOutfitModerationCompleted"]="e:RBXScriptSignal",["ClearMockSelfieInput"]="m:nil",["GenerateAvatar2DPreviewAsync"]="m:string",["GenerateAvatarAsync"]="m:string",["GetBatchTokenDetailsAsync"]="m:?",["GetValidationRules"]="m:?",["LoadAvatar2DPreviewAsync"]="m:EditableImage",["LoadGeneratedAvatarAsync"]="m:HumanoidDescription",["PrepareAvatarForPreviewAsync"]="m:nil",["PromptCreateAvatarAssetAsync"]="m:?",["PromptCreateAvatarAsync"]="m:?",["PromptCreateMakeupAsync"]="m:?",["PromptSelectAvatarGenerationImageAsync"]="m:string",["RequestAvatarGenerationSessionAsync"]="m:?",["SetMockSelfieInput"]="m:nil",["ValidateUGCAccessoryAsync"]="m:?",["ValidateUGCBodyPartAsync"]="m:?",["ValidateUGCFullBodyAsync"]="m:?"}}
C.types["AvatarEditorService"]={parent="Instance",members={["CheckApplyDefaultClothing"]="m:HumanoidDescription",["CheckApplyDefaultClothingAsync"]="m:HumanoidDescription",["ConformToAvatarRules"]="m:HumanoidDescription",["ConformToAvatarRulesAsync"]="m:HumanoidDescription",["GetAccessoryType"]="m:EnumAccessoryType",["GetAvatarRules"]="m:?",["GetAvatarRulesAsync"]="m:?",["GetBatchItemDetails"]="m:?",["GetBatchItemDetailsAsync"]="m:?",["GetBundlesByAssetIdAsync"]="m:CatalogPages",["GetFavorite"]="m:boolean",["GetFavoriteAsync"]="m:boolean",["GetHeadShapesAsync"]="m:?",["GetInventory"]="m:InventoryPages",["GetInventoryAsync"]="m:InventoryPages",["GetItemDetails"]="m:?",["GetItemDetailsAsync"]="m:?",["GetOutfitDetails"]="m:?",["GetOutfitDetailsAsync"]="m:?",["GetOutfits"]="m:OutfitPages",["GetOutfitsAsync"]="m:OutfitPages",["GetRecommendedAssets"]="m:?",["GetRecommendedAssetsAsync"]="m:?",["GetRecommendedBundles"]="m:?",["GetRecommendedBundlesAsync"]="m:?",["PromptAllowInventoryReadAccess"]="m:nil",["PromptAllowInventoryReadAccessCompleted"]="e:RBXScriptSignal",["PromptCreateOutfit"]="m:nil",["PromptCreateOutfitCompleted"]="e:RBXScriptSignal",["PromptDeleteOutfit"]="m:nil",["PromptDeleteOutfitCompleted"]="e:RBXScriptSignal",["PromptRenameOutfit"]="m:nil",["PromptRenameOutfitCompleted"]="e:RBXScriptSignal",["PromptSaveAvatar"]="m:nil",["PromptSaveAvatarCompleted"]="e:RBXScriptSignal",["PromptSetFavorite"]="m:nil",["PromptSetFavoriteCompleted"]="e:RBXScriptSignal",["PromptUpdateOutfit"]="m:nil",["PromptUpdateOutfitCompleted"]="e:RBXScriptSignal",["SearchCatalog"]="m:CatalogPages",["SearchCatalogAsync"]="m:CatalogPages"}}
C.types["AvatarEffectDescription"]={parent="Instance",members={["AssetId"]="p:number",["EffectType"]="p:EnumAvatarEffectType"}}
C.types["AvatarImportService"]={parent="Instance",members={}}
C.types["AvatarRules"]={parent="Instance",members={}}
C.types["AvatarSettings"]={parent="Instance",members={}}
C.types["Axes"]={parent=nil,members={["Back"]="p:boolean",["Bottom"]="p:boolean",["Front"]="p:boolean",["Left"]="p:boolean",["Right"]="p:boolean",["Top"]="p:boolean",["X"]="p:boolean",["Y"]="p:boolean",["Z"]="p:boolean"}}
C.types["BackendReplicatedStorage"]={parent="Instance",members={}}
C.types["BackendServerScriptService"]={parent="Instance",members={}}
C.types["BackendServerStorage"]={parent="Instance",members={}}
C.types["Backpack"]={parent="Instance",members={}}
C.types["BackpackItem"]={parent="Model",members={["TextureContent"]="p:Content",["TextureId"]="p:ContentId"}}
C.types["BadgeService"]={parent="Instance",members={["AwardBadge"]="m:boolean",["AwardBadgeAsync"]="m:boolean",["CheckUserBadgesAsync"]="m:?",["GetBadgeInfoAsync"]="m:?",["GetUserBadgesAsync"]="m:?",["IsDisabled"]="m:boolean",["IsLegal"]="m:boolean",["UserHasBadge"]="m:boolean",["UserHasBadgeAsync"]="m:boolean"}}
C.types["BallSocketConstraint"]={parent="Constraint",members={["LimitsEnabled"]="p:boolean",["MaxFrictionTorque"]="p:number",["Radius"]="p:number",["Restitution"]="p:number",["TwistLimitsEnabled"]="p:boolean",["TwistLowerAngle"]="p:number",["TwistUpperAngle"]="p:number",["UpperAngle"]="p:number"}}
C.types["BanHistoryPages"]={parent="Pages",members={}}
C.types["BaseCoreGuiConfiguration"]={parent="Instance",members={["Enabled"]="p:boolean"}}
C.types["BaseImportData"]={parent="Instance",members={["Id"]="p:string",["ImportName"]="p:string",["ShouldImport"]="p:boolean",["StatusRemoved"]="e:RBXScriptSignal",["StatusReported"]="e:RBXScriptSignal"}}
C.types["BasePart"]={parent="PVInstance",members={["Anchored"]="p:boolean",["AngularAccelerationToTorque"]="m:Vector3",["ApplyAngularImpulse"]="m:nil",["ApplyImpulse"]="m:nil",["ApplyImpulseAtPosition"]="m:nil",["AssemblyAngularVelocity"]="p:Vector3",["AssemblyCenterOfMass"]="p:Vector3",["AssemblyLinearVelocity"]="p:Vector3",["AssemblyMass"]="p:number",["AssemblyRootPart"]="p:BasePart",["AudioCanCollide"]="p:boolean",["BackSurface"]="p:EnumSurfaceType",["BindToCollisionSummaries"]="m:RBXScriptConnection",["BottomSurface"]="p:EnumSurfaceType",["BreakJoints"]="m:nil",["BrickColor"]="p:BrickColor",["CFrame"]="p:CFrame",["CanCollide"]="p:boolean",["CanCollideWith"]="m:boolean",["CanQuery"]="p:boolean",["CanSetNetworkOwnership"]="m:?",["CanTouch"]="p:boolean",["CastShadow"]="p:boolean",["CenterOfMass"]="p:Vector3",["CollisionGroup"]="p:string",["Color"]="p:Color3",["CurrentPhysicalProperties"]="p:PhysicalProperties",["CustomPhysicalProperties"]="p:PhysicalProperties",["EnableFluidForces"]="p:boolean",["ExtentsCFrame"]="p:CFrame",["ExtentsSize"]="p:Vector3",["FrontSurface"]="p:EnumSurfaceType",["GetClosestPointOnSurface"]="m:Vector3",["GetConnectedParts"]="m:?",["GetJoints"]="m:?",["GetMass"]="m:number",["GetNetworkOwner"]="m:Player",["GetNetworkOwnershipAuto"]="m:boolean",["GetNoCollisionConstraints"]="m:?",["GetRenderCFrame"]="m:CFrame",["GetRootPart"]="m:BasePart",["GetTouchingParts"]="m:?",["GetVelocityAtPosition"]="m:Vector3",["IntersectAsync"]="m:Instance",["IsGrounded"]="m:boolean",["LeftSurface"]="p:EnumSurfaceType",["LocalTransparencyModifier"]="p:number",["Locked"]="p:boolean",["MakeJoints"]="m:nil",["Mass"]="p:number",["Massless"]="p:boolean",["Material"]="p:EnumMaterial",["MaterialVariant"]="p:string",["Orientation"]="p:Vector3",["PivotOffset"]="p:CFrame",["Position"]="p:Vector3",["ReceiveAge"]="p:number",["Reflectance"]="p:number",["Resize"]="m:boolean",["ResizeIncrement"]="p:number",["ResizeableFaces"]="p:Faces",["RightSurface"]="p:EnumSurfaceType",["RootPriority"]="p:number",["Rotation"]="p:Vector3",["SetNetworkOwner"]="m:nil",["SetNetworkOwnershipAuto"]="m:nil",["Size"]="p:Vector3",["SubtractAsync"]="m:UnionOperation",["TopSurface"]="p:EnumSurfaceType",["TorqueToAngularAcceleration"]="m:Vector3",["TouchEnded"]="e:RBXScriptSignal",["Touched"]="e:RBXScriptSignal",["Transparency"]="p:number",["UnionAsync"]="m:UnionOperation",["breakJoints"]="m:nil",["getMass"]="m:number",["makeJoints"]="m:nil",["resize"]="m:boolean"}}
C.types["BasePlayerGui"]={parent="Instance",members={["GetGuiObjectsAtPosition"]="m:?",["GetGuiObjectsInCircle"]="m:?"}}
C.types["BaseRemoteEvent"]={parent="Instance",members={}}
C.types["BaseScript"]={parent="LuaSourceContainer",members={["Disabled"]="p:boolean",["Enabled"]="p:boolean",["RunContext"]="p:EnumRunContext"}}
C.types["BaseWrap"]={parent="Instance",members={["CageMeshContent"]="p:Content",["CageMeshId"]="p:ContentId",["CageOrigin"]="p:CFrame",["CageOriginWorld"]="p:CFrame",["ImportOrigin"]="p:CFrame",["ImportOriginWorld"]="p:CFrame"}}
C.types["Beam"]={parent="Instance",members={["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["Brightness"]="p:number",["Color"]="p:ColorSequence",["CurveSize0"]="p:number",["CurveSize1"]="p:number",["Enabled"]="p:boolean",["FaceCamera"]="p:boolean",["LightEmission"]="p:number",["LightInfluence"]="p:number",["LocalTransparencyModifier"]="p:number",["Segments"]="p:number",["SetTextureOffset"]="m:nil",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["TextureLength"]="p:number",["TextureMode"]="p:EnumTextureMode",["TextureSpeed"]="p:number",["Transparency"]="p:NumberSequence",["Width0"]="p:number",["Width1"]="p:number",["ZOffset"]="p:number"}}
C.types["BevelMesh"]={parent="DataModelMesh",members={}}
C.types["BillboardGui"]={parent="LayerCollector",members={["Active"]="p:boolean",["Adornee"]="p:Instance",["AlwaysOnTop"]="p:boolean",["Brightness"]="p:number",["ClipsDescendants"]="p:boolean",["CurrentDistance"]="p:number",["DistanceStep"]="p:number",["ExtentsOffset"]="p:Vector3",["ExtentsOffsetWorldSpace"]="p:Vector3",["LightInfluence"]="p:number",["MaxDistance"]="p:number",["PlayerToHideFrom"]="p:Instance",["Size"]="p:UDim2",["SizeOffset"]="p:Vector2",["StudsOffset"]="p:Vector3",["StudsOffsetWorldSpace"]="p:Vector3"}}
C.types["BinaryStringValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal"}}
C.types["BindableEvent"]={parent="Instance",members={["Event"]="e:RBXScriptSignal",["Fire"]="m:?"}}
C.types["BindableFunction"]={parent="Instance",members={["Invoke"]="m:?",["OnInvoke"]="p:?"}}
C.types["BlockMesh"]={parent="BevelMesh",members={}}
C.types["BloomEffect"]={parent="PostEffect",members={["Intensity"]="p:number",["Size"]="p:number",["Threshold"]="p:number"}}
C.types["BlurEffect"]={parent="PostEffect",members={["Size"]="p:number"}}
C.types["BodyAngularVelocity"]={parent="BodyMover",members={["AngularVelocity"]="p:Vector3",["MaxTorque"]="p:Vector3",["P"]="p:number"}}
C.types["BodyColors"]={parent="CharacterAppearance",members={["HeadColor"]="p:BrickColor",["HeadColor3"]="p:Color3",["LeftArmColor"]="p:BrickColor",["LeftArmColor3"]="p:Color3",["LeftLegColor"]="p:BrickColor",["LeftLegColor3"]="p:Color3",["RightArmColor"]="p:BrickColor",["RightArmColor3"]="p:Color3",["RightLegColor"]="p:BrickColor",["RightLegColor3"]="p:Color3",["TorsoColor"]="p:BrickColor",["TorsoColor3"]="p:Color3"}}
C.types["BodyForce"]={parent="BodyMover",members={["Force"]="p:Vector3"}}
C.types["BodyGyro"]={parent="BodyMover",members={["CFrame"]="p:CFrame",["D"]="p:number",["MaxTorque"]="p:Vector3",["P"]="p:number"}}
C.types["BodyMover"]={parent="Instance",members={}}
C.types["BodyPartDescription"]={parent="Instance",members={["AssetId"]="p:number",["BodyPart"]="p:EnumBodyPart",["Color"]="p:Color3",["HeadShape"]="p:string",["Instance"]="p:Instance"}}
C.types["BodyPosition"]={parent="BodyMover",members={["D"]="p:number",["GetLastForce"]="m:Vector3",["MaxForce"]="p:Vector3",["P"]="p:number",["Position"]="p:Vector3",["ReachedTarget"]="e:RBXScriptSignal",["lastForce"]="m:Vector3"}}
C.types["BodyThrust"]={parent="BodyMover",members={["Force"]="p:Vector3",["Location"]="p:Vector3"}}
C.types["BodyVelocity"]={parent="BodyMover",members={["GetLastForce"]="m:Vector3",["MaxForce"]="p:Vector3",["P"]="p:number",["Velocity"]="p:Vector3",["lastForce"]="m:Vector3"}}
C.types["Bone"]={parent="Attachment",members={["Transform"]="p:CFrame",["TransformedCFrame"]="p:CFrame",["TransformedWorldCFrame"]="p:CFrame"}}
C.types["BoolValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:boolean"}}
C.types["BoxHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Shading"]="p:EnumAdornShading",["Size"]="p:Vector3"}}
C.types["BranchService"]={parent="Instance",members={}}
C.types["Breakpoint"]={parent="Instance",members={}}
C.types["BrickColor"]={parent=nil,members={["Color"]="p:Color3",["Name"]="p:string",["Number"]="p:number",["b"]="p:number",["g"]="p:number",["r"]="p:number"}}
C.types["BrickColorValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:BrickColor"}}
C.types["BrowserService"]={parent="Instance",members={}}
C.types["BubbleChatConfiguration"]={parent="TextChatConfigurations",members={["AdorneeName"]="p:string",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["BubbleDuration"]="p:number",["BubblesSpacing"]="p:number",["Enabled"]="p:boolean",["Font"]="p:EnumFont",["FontFace"]="p:Font",["LocalPlayerStudsOffset"]="p:Vector3",["MaxBubbles"]="p:number",["MaxDistance"]="p:number",["MinimizeDistance"]="p:number",["TailVisible"]="p:boolean",["TextColor3"]="p:Color3",["TextSize"]="p:number",["VerticalStudsOffset"]="p:number"}}
C.types["BubbleChatMessageProperties"]={parent="TextChatMessageProperties",members={["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["FontFace"]="p:Font",["TailVisible"]="p:boolean",["TextColor3"]="p:Color3",["TextSize"]="p:number"}}
C.types["BugReporterService"]={parent="Instance",members={}}
C.types["BuoyancySensor"]={parent="SensorBase",members={["FullySubmerged"]="p:boolean",["TouchingSurface"]="p:boolean"}}
C.types["CFrame"]={parent=nil,members={["FuzzyEq"]="m:boolean",["GetComponents"]="m:?",["Inverse"]="m:CFrame",["Lerp"]="m:CFrame",["LookVector"]="p:Vector3",["Orthonormalize"]="m:CFrame",["PointToObjectSpace"]="m:?",["PointToWorldSpace"]="m:?",["Position"]="p:Vector3",["RightVector"]="p:Vector3",["Rotation"]="p:CFrame",["ToAxisAngle"]="m:?",["ToEulerAngles"]="m:?",["ToEulerAnglesXYZ"]="m:?",["ToEulerAnglesYXZ"]="m:?",["ToObjectSpace"]="m:?",["ToOrientation"]="m:?",["ToWorldSpace"]="m:?",["UpVector"]="p:Vector3",["VectorToObjectSpace"]="m:?",["VectorToWorldSpace"]="m:?",["X"]="p:number",["XVector"]="p:Vector3",["Y"]="p:number",["YVector"]="p:Vector3",["Z"]="p:number",["ZVector"]="p:Vector3",["components"]="m:?",["inverse"]="m:CFrame",["lerp"]="m:CFrame",["pointToObjectSpace"]="m:Vector3",["pointToWorldSpace"]="m:Vector3",["toAxisAngle"]="m:?",["toEulerAnglesXYZ"]="m:?",["toObjectSpace"]="m:CFrame",["toWorldSpace"]="m:CFrame",["vectorToObjectSpace"]="m:Vector3",["vectorToWorldSpace"]="m:Vector3"}}
C.types["CFrameValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:CFrame"}}
C.types["CSGDictionaryService"]={parent="FlyweightService",members={}}
C.types["CacheableContentProvider"]={parent="Instance",members={}}
C.types["CallingService"]={parent="Instance",members={}}
C.types["CalloutService"]={parent="Instance",members={}}
C.types["Camera"]={parent="PVInstance",members={["CFrame"]="p:CFrame",["CameraSubject"]="p:?",["CameraType"]="p:EnumCameraType",["DiagonalFieldOfView"]="p:number",["FieldOfView"]="p:number",["FieldOfViewMode"]="p:EnumFieldOfViewMode",["Focus"]="p:CFrame",["GetLargestCutoffDistance"]="m:number",["GetPanSpeed"]="m:number",["GetPartsObscuringTarget"]="m:?",["GetRenderCFrame"]="m:CFrame",["GetRoll"]="m:number",["GetTiltSpeed"]="m:number",["HeadLocked"]="p:boolean",["HeadScale"]="p:number",["Interpolate"]="m:nil",["InterpolationFinished"]="e:RBXScriptSignal",["MaxAxisFieldOfView"]="p:number",["NearPlaneZ"]="p:number",["OrthographicMode"]="p:EnumOrthographicMode",["OrthographicSize"]="p:number",["PanUnits"]="m:nil",["ProjectionType"]="p:EnumProjectionType",["ScreenPointToRay"]="m:Ray",["SetCameraPanMode"]="m:nil",["SetRoll"]="m:nil",["TiltUnits"]="m:boolean",["VRTiltAndRollEnabled"]="p:boolean",["ViewStretch"]="p:number",["ViewportPointToRay"]="m:Ray",["ViewportSize"]="p:Vector2",["WorldToScreenPoint"]="m:?",["WorldToViewportPoint"]="m:?",["ZoomToExtents"]="m:nil"}}
C.types["CanvasGroup"]={parent="GuiObject",members={["GroupColor3"]="p:Color3",["GroupTransparency"]="p:number"}}
C.types["Capture"]={parent="Object",members={["CaptureTime"]="p:DateTime",["CaptureType"]="p:EnumCaptureType",["LocalId"]="p:string",["SourcePlaceId"]="p:number",["SourceUniverseId"]="p:number"}}
C.types["CaptureService"]={parent="Instance",members={["CaptureBegan"]="e:RBXScriptSignal",["CaptureEnded"]="e:RBXScriptSignal",["CaptureScreenshot"]="m:nil",["CheckUploadCaptureStatusAsync"]="m:?",["GetDeviceInfo"]="m:?",["InternalCheckPlayabilityAsync"]="m:boolean",["InternalGetStartPlaceIdAsync"]="m:number",["PromptCaptureGalleryPermissionAsync"]="m:boolean",["PromptSaveCapturesToGallery"]="m:nil",["PromptShareCapture"]="m:nil",["ReadCapturesFromGalleryAsync"]="m:?",["StartUploadCaptureAsync"]="m:?",["StartVideoCaptureAsync"]="m:EnumVideoCaptureStartedResult",["StopVideoCapture"]="m:nil",["TakeCapture"]="m:?",["TakeScreenshotCaptureAsync"]="m:nil",["UploadCaptureAsync"]="m:?",["UserCaptureSaved"]="e:RBXScriptSignal"}}
C.types["CapturesPages"]={parent="Pages",members={}}
C.types["CapturesViewConfiguration"]={parent="BaseCoreGuiConfiguration",members={["Open"]="p:boolean"}}
C.types["CatalogPages"]={parent="Pages",members={}}
C.types["CatalogSearchParams"]={parent=nil,members={["AssetTypes"]="p:?",["BundleTypes"]="p:?",["CategoryFilter"]="p:EnumCatalogCategoryFilter",["CreatorId"]="p:number",["CreatorName"]="p:string",["CreatorType"]="p:EnumCreatorTypeFilter",["IncludeOffSale"]="p:boolean",["Limit"]="p:number",["MaxPrice"]="p:number",["MinPrice"]="p:number",["SalesTypeFilter"]="p:EnumSalesTypeFilter",["SearchKeyword"]="p:string",["SortAggregation"]="p:EnumCatalogSortAggregation",["SortType"]="p:EnumCatalogSortType"}}
C.types["ChangeHistoryService"]={parent="Instance",members={}}
C.types["ChangeHistoryStreamingService"]={parent="Instance",members={}}
C.types["ChannelSelectorSoundEffect"]={parent="CustomSoundEffect",members={["Channel"]="p:number"}}
C.types["ChannelTabsConfiguration"]={parent="TextChatConfigurations",members={["AbsolutePosition"]="p:Vector2",["AbsoluteSize"]="p:Vector2",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["Enabled"]="p:boolean",["FontFace"]="p:Font",["HoverBackgroundColor3"]="p:Color3",["SelectedTabTextColor3"]="p:Color3",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number"}}
C.types["CharacterAppearance"]={parent="Instance",members={}}
C.types["CharacterMesh"]={parent="CharacterAppearance",members={["BaseTextureContent"]="p:Content",["BaseTextureId"]="p:number",["BodyPart"]="p:EnumBodyPart",["MeshContent"]="p:Content",["MeshId"]="p:number",["OverlayTextureContent"]="p:Content",["OverlayTextureId"]="p:number"}}
C.types["Chat"]={parent="Instance",members={["BubbleChatEnabled"]="p:boolean",["CanUserChatAsync"]="m:boolean",["CanUsersChatAsync"]="m:boolean",["Chat"]="m:nil",["Chatted"]="e:RBXScriptSignal",["FilterStringAsync"]="m:string",["FilterStringForBroadcast"]="m:string",["FilterStringForPlayerAsync"]="m:string",["InvokeChatCallback"]="m:?",["LoadDefaultChat"]="p:boolean",["RegisterChatCallback"]="m:nil",["SetBubbleChatSettings"]="m:nil"}}
C.types["ChatInputBarConfiguration"]={parent="TextChatConfigurations",members={["AbsolutePosition"]="p:Vector2",["AbsoluteSize"]="p:Vector2",["AutocompleteEnabled"]="p:boolean",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["Enabled"]="p:boolean",["FontFace"]="p:Font",["IsFocused"]="p:boolean",["KeyboardKeyCode"]="p:EnumKeyCode",["PlaceholderColor3"]="p:Color3",["TargetTextChannel"]="p:TextChannel",["TextBox"]="p:TextBox",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number"}}
C.types["ChatWindowConfiguration"]={parent="TextChatConfigurations",members={["AbsolutePosition"]="p:Vector2",["AbsoluteSize"]="p:Vector2",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["DeriveNewMessageProperties"]="m:ChatWindowMessageProperties",["Enabled"]="p:boolean",["FontFace"]="p:Font",["HeightScale"]="p:number",["HorizontalAlignment"]="p:EnumHorizontalAlignment",["TextChannelDisplayMode"]="p:EnumTextChannelDisplayMode",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["VerticalAlignment"]="p:EnumVerticalAlignment",["WidthScale"]="p:number"}}
C.types["ChatWindowMessageProperties"]={parent="TextChatMessageProperties",members={["FontFace"]="p:Font",["PrefixTextProperties"]="p:ChatWindowMessageProperties",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number"}}
C.types["ChorusSoundEffect"]={parent="SoundEffect",members={["Depth"]="p:number",["Mix"]="p:number",["Rate"]="p:number"}}
C.types["ClickDetector"]={parent="Instance",members={["CursorIcon"]="p:ContentId",["CursorIconContent"]="p:Content",["MaxActivationDistance"]="p:number",["MouseClick"]="e:RBXScriptSignal",["MouseHoverEnter"]="e:RBXScriptSignal",["MouseHoverLeave"]="e:RBXScriptSignal",["RightMouseClick"]="e:RBXScriptSignal"}}
C.types["ClientReplicator"]={parent="NetworkReplicator",members={}}
C.types["ClientStorageService"]={parent="Instance",members={}}
C.types["ClimbController"]={parent="ControllerBase",members={["AccelerationTime"]="p:number",["BalanceMaxTorque"]="p:number",["BalanceSpeed"]="p:number",["MoveMaxForce"]="p:number"}}
C.types["Clothing"]={parent="CharacterAppearance",members={["Color3"]="p:Color3"}}
C.types["CloudCRUDService"]={parent="Instance",members={}}
C.types["CloudClientService"]={parent="Instance",members={}}
C.types["CloudExecutionService"]={parent="Instance",members={}}
C.types["CloudLocalizationTable"]={parent="LocalizationTable",members={}}
C.types["Clouds"]={parent="Instance",members={["Color"]="p:Color3",["Cover"]="p:number",["Density"]="p:number",["Enabled"]="p:boolean"}}
C.types["ClusterPacketCache"]={parent="Instance",members={}}
C.types["Collaborator"]={parent="Instance",members={["CFrame"]="p:CFrame",["CollaboratorColor3"]="p:Color3",["CurDocGUID"]="p:string",["CurScriptLineNumber"]="p:number",["IsIdle"]="p:boolean",["Status"]="p:EnumCollaboratorStatus",["UserId"]="p:number",["Username"]="p:string"}}
C.types["CollaboratorsService"]={parent="Instance",members={}}
C.types["CollectionService"]={parent="Instance",members={["AddTag"]="m:nil",["CreateCollection"]="m:CollectionHandle",["GetAllTags"]="m:?",["GetCollection"]="m:?",["GetCollections"]="m:?",["GetInstanceAddedSignal"]="m:?",["GetInstanceRemovedSignal"]="m:?",["GetTagged"]="m:?",["GetTags"]="m:?",["HasTag"]="m:boolean",["RemoveTag"]="m:nil",["TagAdded"]="e:RBXScriptSignal",["TagRemoved"]="e:RBXScriptSignal"}}
C.types["Color3"]={parent=nil,members={["B"]="p:number",["G"]="p:number",["Lerp"]="m:Color3",["R"]="p:number",["ToHSV"]="m:?",["ToHex"]="m:string",["lerp"]="m:Color3"}}
C.types["Color3Value"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Color3"}}
C.types["ColorCorrectionEffect"]={parent="PostEffect",members={["Brightness"]="p:number",["ColorLutContent"]="p:Content",["ColorLutIntensity"]="p:number",["Contrast"]="p:number",["Saturation"]="p:number",["TintColor"]="p:Color3"}}
C.types["ColorGradingEffect"]={parent="PostEffect",members={["TonemapperPreset"]="p:EnumTonemapperPreset"}}
C.types["ColorSequence"]={parent=nil,members={["Keypoints"]="p:?"}}
C.types["ColorSequenceKeypoint"]={parent=nil,members={["Time"]="p:number",["Value"]="p:Color3"}}
C.types["CommerceService"]={parent="Instance",members={["GetCommerceProductInfoAsync"]="m:?",["PromptCommerceProductPurchase"]="m:nil",["PromptCommerceProductPurchaseFinished"]="e:RBXScriptSignal",["PromptRealWorldCommerceBrowser"]="m:nil",["UserEligibleForRealWorldCommerceAsync"]="m:boolean"}}
C.types["CompositeValueCurve"]={parent="Instance",members={["CurveType"]="p:EnumCompositeValueCurveType",["GetComponentCurves"]="m:?",["GetValueAtTime"]="m:any"}}
C.types["CompressorSoundEffect"]={parent="SoundEffect",members={["Attack"]="p:number",["GainMakeup"]="p:number",["Ratio"]="p:number",["Release"]="p:number",["SideChain"]="p:Instance",["Threshold"]="p:number"}}
C.types["ComputeFunctionEditingService"]={parent="Instance",members={}}
C.types["ComputeFunctionService"]={parent="Instance",members={}}
C.types["ConeHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Height"]="p:number",["Hollow"]="p:boolean",["Radius"]="p:number",["Shading"]="p:EnumAdornShading"}}
C.types["ConfigService"]={parent="Instance",members={["ClearTestingValue"]="m:nil",["GetConfigAsync"]="m:ConfigSnapshot",["GetConfigForPlayerAsync"]="m:ConfigSnapshot",["SetTestingValue"]="m:nil"}}
C.types["ConfigSnapshot"]={parent="Object",members={["Error"]="p:EnumConfigSnapshotErrorState",["GetValue"]="m:any",["GetValueChangedSignal"]="m:RBXScriptSignal",["Outdated"]="p:boolean",["Refresh"]="m:nil",["UpdateAvailable"]="e:RBXScriptSignal"}}
C.types["Configuration"]={parent="Instance",members={}}
C.types["ConfigureServerService"]={parent="Instance",members={}}
C.types["ConnectivityService"]={parent="Instance",members={}}
C.types["Constraint"]={parent="Instance",members={["Active"]="p:boolean",["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["Color"]="p:BrickColor",["Enabled"]="p:boolean",["GetDebugAppliedForce"]="m:Vector3",["GetDebugAppliedTorque"]="m:Vector3",["Visible"]="p:boolean"}}
C.types["Content"]={parent=nil,members={["Object"]="p:Object",["SourceType"]="p:EnumContentSourceType",["Uri"]="p:string"}}
C.types["ContentProvider"]={parent="Instance",members={["AssetFetchFailed"]="e:RBXScriptSignal",["BaseUrl"]="p:string",["GetAssetFetchStatus"]="m:EnumAssetFetchStatus",["GetAssetFetchStatusChangedSignal"]="m:RBXScriptSignal",["ListEncryptedAssets"]="m:?",["Preload"]="m:nil",["PreloadAsync"]="m:nil",["RegisterDefaultEncryptionKey"]="m:nil",["RegisterDefaultSessionKey"]="m:nil",["RegisterEncryptedAsset"]="m:nil",["RegisterSessionEncryptedAsset"]="m:nil",["RequestQueueSize"]="p:number",["UnregisterDefaultEncryptionKey"]="m:nil",["UnregisterEncryptedAsset"]="m:nil"}}
C.types["ContextActionService"]={parent="Instance",members={["BindAction"]="m:?",["BindActionAtPriority"]="m:?",["BindActionToInputTypes"]="m:nil",["BindActivate"]="m:nil",["GetAllBoundActionInfo"]="m:?",["GetBoundActionInfo"]="m:?",["GetButton"]="m:ImageButton",["GetCurrentLocalToolIcon"]="m:string",["LocalToolEquipped"]="e:RBXScriptSignal",["LocalToolUnequipped"]="e:RBXScriptSignal",["SetDescription"]="m:nil",["SetImage"]="m:nil",["SetPosition"]="m:nil",["SetTitle"]="m:nil",["UnbindAction"]="m:nil",["UnbindActivate"]="m:nil",["UnbindAllActions"]="m:nil"}}
C.types["ControlState"]={parent="Instance",members={["AddBoolField"]="m:nil",["AddCFrameField"]="m:nil",["AddInstanceField"]="m:nil",["AddIntField"]="m:nil",["AddNumberField"]="m:nil",["AddUnitVector3Field"]="m:nil",["AddVector2Field"]="m:nil",["AddVector3Field"]="m:nil",["GetChangedState"]="m:?",["GetReplicationWeight"]="m:number",["GetState"]="m:?",["HasField"]="m:boolean",["OnStateChanged"]="e:RBXScriptSignal",["Owner"]="p:Player",["SetField"]="m:nil",["UpdateFields"]="m:nil"}}
C.types["Controller"]={parent="Instance",members={["BindButton"]="m:nil",["ButtonChanged"]="e:RBXScriptSignal",["GetButton"]="m:boolean",["UnbindButton"]="m:nil",["bindButton"]="m:nil",["getButton"]="m:boolean"}}
C.types["ControllerBase"]={parent="Instance",members={["Active"]="p:boolean",["BalanceRigidityEnabled"]="p:boolean",["MoveSpeedFactor"]="p:number"}}
C.types["ControllerManager"]={parent="Instance",members={["ActiveController"]="p:ControllerBase",["BaseMoveSpeed"]="p:number",["BaseTurnSpeed"]="p:number",["ClimbSensor"]="p:ControllerSensor",["FacingDirection"]="p:Vector3",["GroundSensor"]="p:ControllerSensor",["MovingDirection"]="p:Vector3",["RootPart"]="p:BasePart",["UpDirection"]="p:Vector3"}}
C.types["ControllerPartSensor"]={parent="ControllerSensor",members={["GetExtents"]="m:?",["HitFrame"]="p:CFrame",["HitNormal"]="p:Vector3",["LadderSearchHeight"]="p:number",["LadderSearchOffset"]="p:number",["SearchDistance"]="p:number",["SensedMaterial"]="p:EnumMaterial",["SensedPart"]="p:BasePart",["SensorMode"]="p:EnumSensorMode"}}
C.types["ControllerSensor"]={parent="SensorBase",members={}}
C.types["ControllerService"]={parent="Instance",members={}}
C.types["CookiesService"]={parent="Instance",members={}}
C.types["CoreGui"]={parent="BasePlayerGui",members={["Version"]="p:number"}}
C.types["CoreGuiConfiguration"]={parent="Instance",members={["CapturesViewConfiguration"]="p:CapturesViewConfiguration",["PlayerListConfiguration"]="p:PlayerListConfiguration",["SelfViewConfiguration"]="p:SelfViewConfiguration"}}
C.types["CorePackages"]={parent="Instance",members={}}
C.types["CoreScript"]={parent="BaseScript",members={}}
C.types["CoreScriptDebuggingManagerHelper"]={parent="Instance",members={}}
C.types["CoreScriptSyncService"]={parent="Instance",members={}}
C.types["CornerWedgePart"]={parent="BasePart",members={}}
C.types["CreationDBService"]={parent="Instance",members={}}
C.types["CreatorStoreService"]={parent="Instance",members={}}
C.types["CrossDMCommandService"]={parent="Instance",members={}}
C.types["CrossDMScriptChangeListener"]={parent="Instance",members={}}
C.types["CurveAnimation"]={parent="AnimationClip",members={}}
C.types["CustomEvent"]={parent="Instance",members={["GetAttachedReceivers"]="m:?",["ReceiverConnected"]="e:RBXScriptSignal",["ReceiverDisconnected"]="e:RBXScriptSignal",["SetValue"]="m:nil"}}
C.types["CustomEventReceiver"]={parent="Instance",members={["EventConnected"]="e:RBXScriptSignal",["EventDisconnected"]="e:RBXScriptSignal",["GetCurrentValue"]="m:number",["Source"]="p:Instance",["SourceValueChanged"]="e:RBXScriptSignal"}}
C.types["CustomFaceControls"]={parent="FaceControls",members={}}
C.types["CustomLog"]={parent="Instance",members={["Close"]="m:nil",["GetLogPath"]="m:string",["Open"]="m:nil",["WriteAppend"]="m:nil"}}
C.types["CustomSoundEffect"]={parent="SoundEffect",members={}}
C.types["CylinderHandleAdornment"]={parent="HandleAdornment",members={["Angle"]="p:number",["DoubleSided"]="p:boolean",["Height"]="p:number",["InnerRadius"]="p:number",["Radius"]="p:number",["Shading"]="p:EnumAdornShading"}}
C.types["CylinderMesh"]={parent="BevelMesh",members={}}
C.types["CylindricalConstraint"]={parent="SlidingBallConstraint",members={["AngularActuatorType"]="p:EnumActuatorType",["AngularLimitsEnabled"]="p:boolean",["AngularResponsiveness"]="p:number",["AngularRestitution"]="p:number",["AngularSpeed"]="p:number",["AngularVelocity"]="p:number",["CurrentAngle"]="p:number",["InclinationAngle"]="p:number",["LowerAngle"]="p:number",["MotorMaxAngularAcceleration"]="p:number",["MotorMaxTorque"]="p:number",["RotationAxisVisible"]="p:boolean",["ServoMaxTorque"]="p:number",["TargetAngle"]="p:number",["UpperAngle"]="p:number",["WorldRotationAxis"]="p:Vector3"}}
C.types["DataModel"]={parent="ServiceProvider",members={["BindToClose"]="m:nil",["ClientMemoryPressureChanged"]="e:RBXScriptSignal",["CreatorId"]="p:number",["CreatorType"]="p:EnumCreatorType",["GameId"]="p:number",["Genre"]="p:EnumGenre",["GetMessage"]="m:string",["GetRemoteBuildMode"]="m:boolean",["GraphicsQualityChangeRequest"]="e:RBXScriptSignal",["IsGearTypeAllowed"]="m:boolean",["IsLoaded"]="m:boolean",["JobId"]="p:string",["Loaded"]="e:RBXScriptSignal",["MatchmakingType"]="p:EnumMatchmakingType",["PlaceId"]="p:number",["PlaceVersion"]="p:number",["PrivateServerId"]="p:string",["PrivateServerOwnerId"]="p:number",["RunService"]="p:RunService",["SavePlace"]="m:boolean",["ServerLifecycleChanged"]="e:RBXScriptSignal",["ServerLowMemoryWarning"]="e:RBXScriptSignal",["ServerRegion"]="p:string",["ServerRestartScheduled"]="e:RBXScriptSignal",["Workspace"]="p:Workspace"}}
C.types["DataModelChangeLogService"]={parent="Instance",members={}}
C.types["DataModelDiff"]={parent="Object",members={["GetAttributeNames"]="m:?",["GetChangeType"]="m:EnumDataModelChangeType",["GetIdentities"]="m:?",["GetPropertyNames"]="m:?"}}
C.types["DataModelMesh"]={parent="Instance",members={["Offset"]="p:Vector3",["Scale"]="p:Vector3",["VertexColor"]="p:Vector3"}}
C.types["DataModelSession"]={parent="Instance",members={}}
C.types["DataStore"]={parent="GlobalDataStore",members={["GetVersionAsync"]="m:?",["GetVersionAtTimeAsync"]="m:?",["ListKeysAsync"]="m:DataStoreKeyPages",["ListVersionsAsync"]="m:DataStoreVersionPages",["RemoveVersionAsync"]="m:nil"}}
C.types["DataStoreGetOptions"]={parent="Instance",members={["UseCache"]="p:boolean"}}
C.types["DataStoreIncrementOptions"]={parent="Instance",members={["GetMetadata"]="m:?",["SetMetadata"]="m:nil"}}
C.types["DataStoreInfo"]={parent="Instance",members={["CreatedTime"]="p:number",["DataStoreName"]="p:string",["UpdatedTime"]="p:number"}}
C.types["DataStoreKey"]={parent="Instance",members={["KeyName"]="p:string"}}
C.types["DataStoreKeyInfo"]={parent="Instance",members={["CreatedTime"]="p:number",["GetMetadata"]="m:?",["GetUserIds"]="m:?",["UpdatedTime"]="p:number",["Version"]="p:string"}}
C.types["DataStoreKeyPages"]={parent="Pages",members={["Cursor"]="p:string"}}
C.types["DataStoreListingPages"]={parent="Pages",members={["Cursor"]="p:string"}}
C.types["DataStoreObjectVersionInfo"]={parent="Instance",members={["CreatedTime"]="p:number",["IsDeleted"]="p:boolean",["Version"]="p:string"}}
C.types["DataStoreOptions"]={parent="Instance",members={["AllScopes"]="p:boolean",["SetExperimentalFeatures"]="m:nil"}}
C.types["DataStorePages"]={parent="Pages",members={}}
C.types["DataStoreService"]={parent="Instance",members={["GetDataStore"]="m:DataStore",["GetGlobalDataStore"]="m:DataStore",["GetOrderedDataStore"]="m:OrderedDataStore",["GetRequestBudgetForRequestType"]="m:number",["ListDataStoresAsync"]="m:DataStoreListingPages",["SetRateLimitForRequestType"]="m:nil"}}
C.types["DataStoreSetOptions"]={parent="Instance",members={["GetMetadata"]="m:?",["SetMetadata"]="m:nil"}}
C.types["DataStoreVersionPages"]={parent="Pages",members={}}
C.types["DateTime"]={parent=nil,members={["FormatLocalTime"]="m:string",["FormatUniversalTime"]="m:string",["ToIsoDate"]="m:string",["ToLocalTime"]="m:?",["ToUniversalTime"]="m:?",["UnixTimestamp"]="p:number",["UnixTimestampMillis"]="p:number"}}
C.types["Debris"]={parent="Instance",members={["AddItem"]="m:nil",["addItem"]="m:nil"}}
C.types["DebugSettings"]={parent="Instance",members={}}
C.types["DebuggablePluginWatcher"]={parent="Instance",members={}}
C.types["DebuggerBreakpoint"]={parent="Instance",members={["Condition"]="p:string",["ContinueExecution"]="p:boolean",["IsEnabled"]="p:boolean",["Line"]="p:number",["LogExpression"]="p:string",["isContextDependentBreakpoint"]="p:boolean"}}
C.types["DebuggerConnection"]={parent="Instance",members={}}
C.types["DebuggerConnectionManager"]={parent="Instance",members={}}
C.types["DebuggerLuaResponse"]={parent="Instance",members={}}
C.types["DebuggerManager"]={parent="Instance",members={["AddDebugger"]="m:Instance",["DebuggerAdded"]="e:RBXScriptSignal",["DebuggerRemoved"]="e:RBXScriptSignal",["DebuggingEnabled"]="p:boolean",["GetDebuggers"]="m:?",["Resume"]="m:nil",["StepIn"]="m:nil",["StepOut"]="m:nil",["StepOver"]="m:nil"}}
C.types["DebuggerUIService"]={parent="Instance",members={}}
C.types["DebuggerVariable"]={parent="Instance",members={}}
C.types["DebuggerWatch"]={parent="Instance",members={["Expression"]="p:string"}}
C.types["Decal"]={parent="FaceInstance",members={["AutoLocalize"]="p:boolean",["Color3"]="p:Color3",["ColorMap"]="p:ContentId",["ColorMapContent"]="p:Content",["EmissiveMaskContent"]="p:Content",["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["LocalTransparencyModifier"]="p:number",["MetalnessMap"]="p:ContentId",["MetalnessMapContent"]="p:Content",["NormalMap"]="p:ContentId",["NormalMapContent"]="p:Content",["ResampleMode"]="p:EnumResamplerMode",["Rotation"]="p:number",["RoughnessMap"]="p:ContentId",["RoughnessMapContent"]="p:Content",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["Transparency"]="p:number",["UVOffset"]="p:Vector2",["UVScale"]="p:Vector2",["ZIndex"]="p:number"}}
C.types["DeferredAssetManagerService"]={parent="Instance",members={}}
C.types["DepthOfFieldEffect"]={parent="PostEffect",members={["FarIntensity"]="p:number",["FocusDistance"]="p:number",["InFocusRadius"]="p:number",["NearIntensity"]="p:number"}}
C.types["DesignFoundationsService"]={parent="Instance",members={}}
C.types["DeviceDisplayService"]={parent="Instance",members={}}
C.types["DeviceIdService"]={parent="Instance",members={}}
C.types["Dialog"]={parent="Instance",members={["BehaviorType"]="p:EnumDialogBehaviorType",["ConversationDistance"]="p:number",["DialogChoiceSelected"]="e:RBXScriptSignal",["GetCurrentPlayers"]="m:?",["GoodbyeChoiceActive"]="p:boolean",["GoodbyeDialog"]="p:string",["InUse"]="p:boolean",["InitialPrompt"]="p:string",["Purpose"]="p:EnumDialogPurpose",["Tone"]="p:EnumDialogTone",["TriggerDistance"]="p:number",["TriggerOffset"]="p:Vector3"}}
C.types["DialogChoice"]={parent="Instance",members={["GoodbyeChoiceActive"]="p:boolean",["GoodbyeDialog"]="p:string",["ResponseDialog"]="p:string",["UserDialog"]="p:string"}}
C.types["DigitsRigDescription"]={parent="Instance",members={["GetFingerControl"]="m:Vector3",["GetFingerTip"]="m:Vector3",["Index1"]="p:Instance",["Index1TposeAdjustment"]="p:CFrame",["Index2"]="p:Instance",["Index2TposeAdjustment"]="p:CFrame",["Index3"]="p:Instance",["Index3TposeAdjustment"]="p:CFrame",["IndexRange"]="p:Vector3",["IndexSize"]="p:number",["Middle1"]="p:Instance",["Middle1TposeAdjustment"]="p:CFrame",["Middle2"]="p:Instance",["Middle2TposeAdjustment"]="p:CFrame",["Middle3"]="p:Instance",["Middle3TposeAdjustment"]="p:CFrame",["MiddleRange"]="p:Vector3",["MiddleSize"]="p:number",["Pinky1"]="p:Instance",["Pinky1TposeAdjustment"]="p:CFrame",["Pinky2"]="p:Instance",["Pinky2TposeAdjustment"]="p:CFrame",["Pinky3"]="p:Instance",["Pinky3TposeAdjustment"]="p:CFrame",["PinkyRange"]="p:Vector3",["PinkySize"]="p:number",["Ring1"]="p:Instance",["Ring1TposeAdjustment"]="p:CFrame",["Ring2"]="p:Instance",["Ring2TposeAdjustment"]="p:CFrame",["Ring3"]="p:Instance",["Ring3TposeAdjustment"]="p:CFrame",["RingRange"]="p:Vector3",["RingSize"]="p:number",["SetFingerControl"]="m:nil",["SetFingerTip"]="m:nil",["SetJoint"]="m:nil",["Side"]="p:EnumDigitsRigDescriptionSide",["Thumb1"]="p:Instance",["Thumb1TposeAdjustment"]="p:CFrame",["Thumb2"]="p:Instance",["Thumb2TposeAdjustment"]="p:CFrame",["Thumb3"]="p:Instance",["Thumb3TposeAdjustment"]="p:CFrame",["ThumbRange"]="p:Vector3",["ThumbSize"]="p:number"}}
C.types["DisplayWakeLock"]={parent="Instance",members={}}
C.types["DistortionSoundEffect"]={parent="SoundEffect",members={["Level"]="p:number"}}
C.types["DockWidgetPluginGui"]={parent="PluginGui",members={["HostWidgetWasRestored"]="p:boolean"}}
C.types["DockWidgetPluginGuiInfo"]={parent=nil,members={["FloatingXSize"]="p:number",["FloatingYSize"]="p:number",["InitialEnabled"]="p:boolean",["InitialEnabledShouldOverrideRestore"]="p:boolean",["MinHeight"]="p:number",["MinWidth"]="p:number"}}
C.types["DoubleConstrainedValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["ConstrainedValue"]="p:number",["MaxValue"]="p:number",["MinValue"]="p:number",["Value"]="p:number"}}
C.types["DraftsService"]={parent="Instance",members={}}
C.types["DragDetector"]={parent="ClickDetector",members={["ActivatedCursorIcon"]="p:ContentId",["ActivatedCursorIconContent"]="p:Content",["AddConstraintFunction"]="m:RBXScriptConnection",["ApplyAtCenterOfMass"]="p:boolean",["Axis"]="p:Vector3",["DragContinue"]="e:RBXScriptSignal",["DragContinueReplicate"]="e:RBXScriptSignal",["DragEnd"]="e:RBXScriptSignal",["DragEndReplicate"]="e:RBXScriptSignal",["DragFrame"]="p:CFrame",["DragStart"]="e:RBXScriptSignal",["DragStartReplicate"]="e:RBXScriptSignal",["DragStyle"]="p:EnumDragDetectorDragStyle",["Enabled"]="p:boolean",["GamepadModeSwitchKeyCode"]="p:EnumKeyCode",["GetReferenceFrame"]="m:CFrame",["KeyboardModeSwitchKeyCode"]="p:EnumKeyCode",["MaxDragAngle"]="p:number",["MaxDragTranslation"]="p:Vector3",["MaxForce"]="p:number",["MaxTorque"]="p:number",["MinDragAngle"]="p:number",["MinDragTranslation"]="p:Vector3",["Orientation"]="p:Vector3",["PermissionPolicy"]="p:EnumDragDetectorPermissionPolicy",["ReferenceInstance"]="p:Instance",["ResponseStyle"]="p:EnumDragDetectorResponseStyle",["Responsiveness"]="p:number",["RestartDrag"]="m:nil",["RestartPhysicalDragReplicate"]="e:RBXScriptSignal",["RunLocally"]="p:boolean",["SecondaryAxis"]="p:Vector3",["SetDragStyleFunction"]="m:nil",["SetPermissionPolicyFunction"]="m:nil",["TrackballRadialPullFactor"]="p:number",["TrackballRollFactor"]="p:number",["VRSwitchKeyCode"]="p:EnumKeyCode",["WorldAxis"]="p:Vector3",["WorldSecondaryAxis"]="p:Vector3"}}
C.types["Dragger"]={parent="Instance",members={["AxisRotate"]="m:nil",["MouseDown"]="m:nil",["MouseMove"]="m:nil",["MouseUp"]="m:nil"}}
C.types["DraggerService"]={parent="Instance",members={["AlignDraggedObjects"]="p:boolean",["AngleSnapEnabled"]="p:boolean",["AngleSnapIncrement"]="p:number",["AnimateHover"]="p:boolean",["CollisionsEnabled"]="p:boolean",["DraggerCoordinateSpace"]="p:EnumDraggerCoordinateSpace",["DraggerMovementMode"]="p:EnumDraggerMovementMode",["GeometrySnapColor"]="p:Color3",["HoverAnimateFrequency"]="p:number",["HoverThickness"]="p:number",["JointsEnabled"]="p:boolean",["LinearSnapEnabled"]="p:boolean",["LinearSnapIncrement"]="p:number",["ShowHover"]="p:boolean",["ShowPivotIndicator"]="p:boolean"}}
C.types["DynamicRotate"]={parent="JointInstance",members={["BaseAngle"]="p:number"}}
C.types["EchoSoundEffect"]={parent="SoundEffect",members={["Delay"]="p:number",["DryLevel"]="p:number",["Feedback"]="p:number",["WetLevel"]="p:number"}}
C.types["EditableImage"]={parent="Object",members={["Destroy"]="m:nil",["DrawCircle"]="m:nil",["DrawImage"]="m:nil",["DrawImageProjected"]="m:nil",["DrawImageTransformed"]="m:nil",["DrawLine"]="m:nil",["DrawRectangle"]="m:nil",["ReadPixelsBuffer"]="m:buffer",["SampleImageProjected"]="m:nil",["Size"]="p:Vector2",["WritePixelsBuffer"]="m:nil"}}
C.types["EditableMesh"]={parent="Object",members={["AddBone"]="m:number",["AddColor"]="m:number",["AddFace"]="m:number",["AddNormal"]="m:number",["AddTriangle"]="m:number",["AddUV"]="m:number",["AddVertex"]="m:number",["BatchAdd"]="m:?",["BatchGetFaceAttributes"]="m:?",["BatchGetValues"]="m:?",["BatchGetVertexAttributes"]="m:?",["BatchGetVertexFaceAttributes"]="m:?",["BatchRemove"]="m:nil",["BatchSetFaceAttributes"]="m:nil",["BatchSetValues"]="m:nil",["BatchSetVertexFaceAttributes"]="m:nil",["Clear"]="m:nil",["Destroy"]="m:nil",["FindClosestPointOnSurface"]="m:?",["FindClosestVertex"]="m:number",["FindVerticesWithinSphere"]="m:?",["FixedSize"]="p:boolean",["GetAdjacentFaces"]="m:?",["GetAdjacentVertices"]="m:?",["GetBoneByName"]="m:number",["GetBoneCFrame"]="m:CFrame",["GetBoneIsVirtual"]="m:boolean",["GetBoneName"]="m:string",["GetBoneParent"]="m:number",["GetBones"]="m:?",["GetCenter"]="m:Vector3",["GetColor"]="m:Color3",["GetColorAlpha"]="m:number",["GetColors"]="m:?",["GetFaceColors"]="m:?",["GetFaceNormals"]="m:?",["GetFaceUVs"]="m:?",["GetFaceVertices"]="m:?",["GetFaces"]="m:?",["GetFacesWithAttribute"]="m:?",["GetFacesWithColor"]="m:?",["GetFacesWithNormal"]="m:?",["GetFacesWithUV"]="m:?",["GetFacsCorrectivePose"]="m:?",["GetFacsCorrectivePoses"]="m:?",["GetFacsPose"]="m:?",["GetFacsPoses"]="m:?",["GetNormal"]="m:Vector3",["GetNormals"]="m:?",["GetPosition"]="m:Vector3",["GetSize"]="m:Vector3",["GetUV"]="m:Vector2",["GetUVs"]="m:?",["GetVertexBoneWeights"]="m:?",["GetVertexBones"]="m:?",["GetVertexColors"]="m:?",["GetVertexFaceColor"]="m:number",["GetVertexFaceNormal"]="m:number",["GetVertexFaceUV"]="m:number",["GetVertexFaces"]="m:?",["GetVertexNormals"]="m:?",["GetVertexUVs"]="m:?",["GetVertices"]="m:?",["GetVerticesWithAttribute"]="m:?",["GetVerticesWithColor"]="m:?",["GetVerticesWithNormal"]="m:?",["GetVerticesWithUV"]="m:?",["IdDebugString"]="m:string",["MergeVertices"]="m:?",["RaycastLocal"]="m:?",["RemoveBone"]="m:nil",["RemoveFace"]="m:nil",["RemoveUnused"]="m:?",["ResetNormal"]="m:nil",["SetBoneCFrame"]="m:nil",["SetBoneIsVirtual"]="m:nil",["SetBoneName"]="m:nil",["SetBoneParent"]="m:nil",["SetColor"]="m:nil",["SetColorAlpha"]="m:nil",["SetFaceColors"]="m:nil",["SetFaceNormals"]="m:nil",["SetFaceUVs"]="m:nil",["SetFaceVertices"]="m:nil",["SetFacsBonePose"]="m:nil",["SetFacsCorrectivePose"]="m:nil",["SetFacsPose"]="m:nil",["SetNormal"]="m:nil",["SetPosition"]="m:nil",["SetUV"]="m:nil",["SetVertexBoneWeights"]="m:nil",["SetVertexBones"]="m:nil",["SetVertexFaceColor"]="m:nil",["SetVertexFaceNormal"]="m:nil",["SetVertexFaceUV"]="m:nil",["Triangulate"]="m:nil"}}
C.types["EditableService"]={parent="Instance",members={}}
C.types["EditorSourceService"]={parent="Instance",members={}}
C.types["EncodingService"]={parent="Instance",members={["Base64Decode"]="m:buffer",["Base64Encode"]="m:buffer",["CompressBuffer"]="m:buffer",["ComputeBufferHash"]="m:buffer",["ComputeStringHash"]="m:string",["DecompressBuffer"]="m:buffer",["GetDecompressedBufferSize"]="m:number"}}
C.types["EqualizerSoundEffect"]={parent="SoundEffect",members={["HighGain"]="p:number",["LowGain"]="p:number",["MidGain"]="p:number"}}
C.types["EulerRotationCurve"]={parent="Instance",members={["GetAnglesAtTime"]="m:?",["GetRotationAtTime"]="m:CFrame",["RotationOrder"]="p:EnumRotationOrder",["X"]="m:FloatCurve",["Y"]="m:FloatCurve",["Z"]="m:FloatCurve"}}
C.types["EventIngestService"]={parent="Instance",members={}}
C.types["ExampleV2Service"]={parent="Instance",members={}}
C.types["ExecutedRemoteCommand"]={parent="Object",members={["ReceivedUpdate"]="e:RBXScriptSignal",["RunMoreCode"]="m:nil",["SendUpdate"]="m:nil",["Stop"]="m:nil"}}
C.types["ExperienceAuthService"]={parent="Instance",members={}}
C.types["ExperienceInviteOptions"]={parent="Instance",members={["InviteMessageId"]="p:string",["InviteUser"]="p:number",["LaunchData"]="p:string",["PromptMessage"]="p:string"}}
C.types["ExperienceNotificationService"]={parent="Instance",members={["CanPromptOptInAsync"]="m:boolean",["OptInPromptClosed"]="e:RBXScriptSignal",["PromptOptIn"]="m:nil"}}
C.types["ExperienceService"]={parent="Instance",members={}}
C.types["ExperienceStateCaptureService"]={parent="Instance",members={}}
C.types["ExperienceStateRecordingService"]={parent="Instance",members={}}
C.types["ExplorerFilter"]={parent="Instance",members={}}
C.types["ExplorerFilterAutocompleter"]={parent="Instance",members={}}
C.types["ExplorerServiceVisibilityService"]={parent="Instance",members={["GetServiceVisibility"]="m:boolean"}}
C.types["Explosion"]={parent="Instance",members={["BlastPressure"]="p:number",["BlastRadius"]="p:number",["DestroyJointRadiusPercent"]="p:number",["ExplosionType"]="p:EnumExplosionType",["Hit"]="e:RBXScriptSignal",["LocalTransparencyModifier"]="p:number",["Position"]="p:Vector3",["TimeScale"]="p:number",["Visible"]="p:boolean"}}
C.types["ExternalIdentityService"]={parent="Instance",members={}}
C.types["FaceAnimatorService"]={parent="Instance",members={}}
C.types["FaceControls"]={parent="Instance",members={["ChinRaiser"]="p:number",["ChinRaiserUpperLip"]="p:number",["Corrugator"]="p:number",["EyesLookDown"]="p:number",["EyesLookLeft"]="p:number",["EyesLookRight"]="p:number",["EyesLookUp"]="p:number",["FlatPucker"]="p:number",["Funneler"]="p:number",["JawDrop"]="p:number",["JawLeft"]="p:number",["JawRight"]="p:number",["LeftBrowLowerer"]="p:number",["LeftCheekPuff"]="p:number",["LeftCheekRaiser"]="p:number",["LeftDimpler"]="p:number",["LeftEyeClosed"]="p:number",["LeftEyeUpperLidRaiser"]="p:number",["LeftInnerBrowRaiser"]="p:number",["LeftLipCornerDown"]="p:number",["LeftLipCornerPuller"]="p:number",["LeftLipStretcher"]="p:number",["LeftLowerLipDepressor"]="p:number",["LeftNoseWrinkler"]="p:number",["LeftOuterBrowRaiser"]="p:number",["LeftUpperLipRaiser"]="p:number",["LipPresser"]="p:number",["LipsTogether"]="p:number",["LowerLipSuck"]="p:number",["MouthLeft"]="p:number",["MouthRight"]="p:number",["Pucker"]="p:number",["RightBrowLowerer"]="p:number",["RightCheekPuff"]="p:number",["RightCheekRaiser"]="p:number",["RightDimpler"]="p:number",["RightEyeClosed"]="p:number",["RightEyeUpperLidRaiser"]="p:number",["RightInnerBrowRaiser"]="p:number",["RightLipCornerDown"]="p:number",["RightLipCornerPuller"]="p:number",["RightLipStretcher"]="p:number",["RightLowerLipDepressor"]="p:number",["RightNoseWrinkler"]="p:number",["RightOuterBrowRaiser"]="p:number",["RightUpperLipRaiser"]="p:number",["TongueDown"]="p:number",["TongueOut"]="p:number",["TongueUp"]="p:number",["UpperLipSuck"]="p:number"}}
C.types["FaceInstance"]={parent="Instance",members={["Face"]="p:EnumNormalId"}}
C.types["Faces"]={parent=nil,members={["Back"]="p:boolean",["Bottom"]="p:boolean",["Front"]="p:boolean",["Left"]="p:boolean",["Right"]="p:boolean",["Top"]="p:boolean"}}
C.types["FacialAgeEstimationService"]={parent="Instance",members={}}
C.types["FacialAnimationRecordingService"]={parent="Instance",members={}}
C.types["FacialAnimationStreamingServiceStats"]={parent="Instance",members={}}
C.types["FacialAnimationStreamingServiceV2"]={parent="Instance",members={}}
C.types["FacialAnimationStreamingSubsessionStats"]={parent="Instance",members={}}
C.types["FacsImportData"]={parent="BaseImportData",members={}}
C.types["Feature"]={parent="Instance",members={["FaceId"]="p:EnumNormalId",["InOut"]="p:EnumInOut",["LeftRight"]="p:EnumLeftRight",["TopBottom"]="p:EnumTopBottom"}}
C.types["FeatureMatchingService"]={parent="Instance",members={["CreateSearchParams"]="m:FeatureSearchParams",["CreateTable"]="m:FeatureMatchingTable",["Load"]="m:FeatureMatchingSession",["LoadAsync"]="m:FeatureMatchingSession"}}
C.types["FeatureMatchingSession"]={parent="Object",members={["GetChannels"]="m:?",["GetDimensionCount"]="m:number",["GetFeatureRow"]="m:buffer",["GetFeatureRows"]="m:?",["GetMetadataRow"]="m:?",["GetRowCount"]="m:number",["GetSchemaName"]="m:string",["GetTagColumns"]="m:?",["Search"]="m:?",["SearchBatch"]="m:?",["StandardizeQuery"]="m:buffer"}}
C.types["FeatureMatchingTable"]={parent="Instance",members={["GetSchema"]="m:?",["SchemaName"]="p:string"}}
C.types["FeatureRestrictionManager"]={parent="Instance",members={}}
C.types["FeatureSearchParams"]={parent="Object",members={["AnchorCostScale"]="p:number",["AnchorIgnoresTagFilters"]="p:boolean",["AnchorRow"]="p:number",["GetChannelWeights"]="m:?",["GetCostBiases"]="m:?",["GetFilters"]="m:?",["GetReturnedFields"]="m:?",["MaxDistance"]="p:number",["MaxResults"]="p:number",["NormalizationKey"]="p:number",["ReturnChannelCosts"]="p:boolean",["SelectionMode"]="p:EnumFeatureSelectionMode",["SelectionSeed"]="p:number",["SelectionTemperature"]="p:number",["SetChannelWeights"]="m:nil",["SetCostBiases"]="m:nil",["SetFilters"]="m:nil",["SetReturnedFields"]="m:nil"}}
C.types["File"]={parent="Instance",members={}}
C.types["FileManagerService"]={parent="Instance",members={}}
C.types["FileMesh"]={parent="DataModelMesh",members={["MeshContent"]="p:Content",["MeshId"]="p:ContentId",["TextureContent"]="p:Content",["TextureId"]="p:ContentId"}}
C.types["FilePickerService"]={parent="Instance",members={}}
C.types["FileSyncReplicationService"]={parent="Instance",members={}}
C.types["Fire"]={parent="Instance",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["Heat"]="p:number",["LocalTransparencyModifier"]="p:number",["SecondaryColor"]="p:Color3",["Size"]="p:number",["TimeScale"]="p:number"}}
C.types["Flag"]={parent="Tool",members={["TeamColor"]="p:BrickColor"}}
C.types["FlagStand"]={parent="Part",members={["FlagCaptured"]="e:RBXScriptSignal",["TeamColor"]="p:BrickColor"}}
C.types["FlagStandService"]={parent="Instance",members={}}
C.types["FlangeSoundEffect"]={parent="SoundEffect",members={["Depth"]="p:number",["Mix"]="p:number",["Rate"]="p:number"}}
C.types["FloatCurve"]={parent="Instance",members={["GetKeyAtIndex"]="m:FloatCurveKey",["GetKeyIndicesAtTime"]="m:?",["GetKeys"]="m:?",["GetValueAtTime"]="m:number",["InsertKey"]="m:?",["Length"]="p:number",["RemoveKeyAtIndex"]="m:number",["SetKeys"]="m:number"}}
C.types["FloatCurveKey"]={parent=nil,members={["Interpolation"]="p:EnumKeyInterpolationMode",["LeftTangent"]="p:number",["RightTangent"]="p:number",["Time"]="p:number",["Value"]="p:number"}}
C.types["FloorWire"]={parent="GuiBase3d",members={["CycleOffset"]="p:number",["From"]="p:BasePart",["StudsBetweenTextures"]="p:number",["Texture"]="p:ContentId",["TextureSize"]="p:Vector2",["To"]="p:BasePart",["Velocity"]="p:number",["WireRadius"]="p:number"}}
C.types["FluidForceSensor"]={parent="SensorBase",members={["BuoyancyForce"]="p:Vector3",["BuoyancyTorque"]="p:Vector3",["CenterOfPressure"]="p:Vector3",["EvaluateAsync"]="m:?",["Force"]="p:Vector3",["Torque"]="p:Vector3"}}
C.types["FlyweightService"]={parent="Instance",members={}}
C.types["Folder"]={parent="Instance",members={["ExplorerIconContent"]="p:Content",["IconTint"]="p:Color3"}}
C.types["FollowRotationBoneBehavior"]={parent="Instance",members={["CounterRotate"]="p:boolean",["Driver"]="p:Instance",["Weight"]="p:number"}}
C.types["FollowTwistBoneBehavior"]={parent="Instance",members={["Axis"]="p:EnumAxis",["AxisMode"]="p:EnumFollowTwistBoneAxisMode",["CounterRotate"]="p:boolean",["Driver"]="p:Instance",["EndBone"]="p:Instance",["StartBone"]="p:Instance",["Weight"]="p:number"}}
C.types["Font"]={parent=nil,members={["Bold"]="p:boolean",["Family"]="p:string",["Style"]="p:EnumFontStyle",["Weight"]="p:EnumFontWeight"}}
C.types["ForceField"]={parent="Instance",members={["Visible"]="p:boolean"}}
C.types["FormFactorPart"]={parent="BasePart",members={}}
C.types["Frame"]={parent="GuiObject",members={["Style"]="p:EnumFrameStyle"}}
C.types["FriendPages"]={parent="Pages",members={}}
C.types["FriendService"]={parent="Instance",members={}}
C.types["FriendsCallingInstance"]={parent="Instance",members={}}
C.types["FriendsCallingParticipant"]={parent="Instance",members={}}
C.types["FriendsCallingService"]={parent="Instance",members={}}
C.types["FunctionalTest"]={parent="Instance",members={["Description"]="p:string",["Error"]="m:nil",["Failed"]="m:nil",["Pass"]="m:nil",["Passed"]="m:nil",["Warn"]="m:nil"}}
C.types["GameDownloaderService"]={parent="Instance",members={}}
C.types["GamePassService"]={parent="Instance",members={["PlayerHasPass"]="m:boolean"}}
C.types["GameSettings"]={parent="Instance",members={}}
C.types["GamepadService"]={parent="Instance",members={["DisableGamepadCursor"]="m:nil",["EnableGamepadCursor"]="m:nil",["GamepadCursorEnabled"]="p:boolean"}}
C.types["GeneratedFolder"]={parent="Folder",members={["SetPrimaryPart"]="m:nil"}}
C.types["GenerationService"]={parent="Instance",members={["ConnectAsync"]="m:?",["DisconnectAsync"]="m:boolean",["GenerateMeshAsync"]="m:?",["GenerateModelAsync"]="m:?",["GetGenerationBalanceAsync"]="m:string",["GetGenerationDetailsAsync"]="m:string",["GetGenerationModelSchemaAsync"]="m:string",["GetModelGenerationStatus"]="m:?",["GetVideoGenSessionAsync"]="m:?",["GetVideoGenTriggersAsync"]="m:?",["ListGenerationModelsAsync"]="m:string",["LoadGeneratedMeshAsync"]="m:MeshPart",["LoadModelGenerationResultAsync"]="m:Instance",["SegmentMeshAsync"]="m:?",["StartModelGenerationAsync"]="m:string",["StartVideoGenSessionAsync"]="m:boolean",["UpdateVideoGenSessionPromptAsync"]="m:boolean",["UpdateVideoGenSessionTriggersAsync"]="m:boolean"}}
C.types["GenericChallengeService"]={parent="Instance",members={}}
C.types["GenericSettings"]={parent="ServiceProvider",members={}}
C.types["Geometry"]={parent="Instance",members={}}
C.types["GeometryService"]={parent="Instance",members={["BakeToMeshAsync"]="m:MeshPart",["CalculateConstraintsToPreserve"]="m:?",["CreateBasicMeshPart"]="m:MeshPart",["FragmentAsync"]="m:?",["GenerateFragmentSites"]="m:?",["IntersectAsync"]="m:?",["NegateAsync"]="m:?",["SeparateAsync"]="m:?",["SplitApartAsync"]="m:?",["SubtractAsync"]="m:?",["SweepPartAsync"]="m:MeshPart",["UnionAsync"]="m:?"}}
C.types["GetTextBoundsParams"]={parent="Instance",members={["Font"]="p:Font",["RichText"]="p:boolean",["Size"]="p:number",["Text"]="p:string",["Width"]="p:number"}}
C.types["GlobalDataStore"]={parent="Instance",members={["BatchGetAsync"]="m:?",["GetAsync"]="m:?",["IncrementAsync"]="m:?",["OnUpdate"]="m:RBXScriptConnection",["RemoveAsync"]="m:?",["SetAsync"]="m:string",["UpdateAsync"]="m:?"}}
C.types["GlobalSettings"]={parent="GenericSettings",members={["Diagnostics"]="p:DebugSettings",["Game"]="p:GameSettings",["GetFFlag"]="m:boolean",["GetFVariable"]="m:string",["Lua"]="p:LuaSettings",["Network"]="p:NetworkSettings",["Physics"]="p:PhysicsSettings",["Rendering"]="p:RenderSettings",["Studio"]="p:Studio"}}
C.types["Glue"]={parent="JointInstance",members={["F0"]="p:Vector3",["F1"]="p:Vector3",["F2"]="p:Vector3",["F3"]="p:Vector3"}}
C.types["GongService"]={parent="Instance",members={}}
C.types["GroundController"]={parent="ControllerBase",members={["AccelerationLean"]="p:number",["AccelerationTime"]="p:number",["BalanceMaxTorque"]="p:number",["BalanceSpeed"]="p:number",["DecelerationTime"]="p:number",["Friction"]="p:number",["FrictionWeight"]="p:number",["GroundOffset"]="p:number",["StandForce"]="p:number",["StandSpeed"]="p:number",["TurnSpeedFactor"]="p:number"}}
C.types["GroupImportData"]={parent="BaseImportData",members={["Anchored"]="p:boolean",["ImportAsModelAsset"]="p:boolean",["InsertInWorkspace"]="p:boolean"}}
C.types["GroupService"]={parent="Instance",members={["GetAlliesAsync"]="m:StandardPages",["GetEnemiesAsync"]="m:StandardPages",["GetGroupInfoAsync"]="m:any",["GetGroupsAsync"]="m:?",["GetRolesInGroupAsync"]="m:any",["PromptJoinAsync"]="m:EnumGroupMembershipStatus"}}
C.types["GuiBase"]={parent="Instance",members={}}
C.types["GuiBase2d"]={parent="GuiBase",members={["AbsolutePosition"]="p:Vector2",["AbsoluteRotation"]="p:number",["AbsoluteSize"]="p:Vector2",["AutoLocalize"]="p:boolean",["RootLocalizationTable"]="p:LocalizationTable",["SelectionBehaviorDown"]="p:EnumSelectionBehavior",["SelectionBehaviorLeft"]="p:EnumSelectionBehavior",["SelectionBehaviorRight"]="p:EnumSelectionBehavior",["SelectionBehaviorUp"]="p:EnumSelectionBehavior",["SelectionChanged"]="e:RBXScriptSignal",["SelectionGroup"]="p:boolean"}}
C.types["GuiBase3d"]={parent="GuiBase",members={["Color3"]="p:Color3",["Transparency"]="p:number",["Visible"]="p:boolean"}}
C.types["GuiButton"]={parent="GuiObject",members={["Activated"]="e:RBXScriptSignal",["AutoButtonColor"]="p:boolean",["HoverHapticEffect"]="p:HapticEffect",["Modal"]="p:boolean",["MouseButton1Click"]="e:RBXScriptSignal",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseButton2Click"]="e:RBXScriptSignal",["MouseButton2Down"]="e:RBXScriptSignal",["MouseButton2Up"]="e:RBXScriptSignal",["PressHapticEffect"]="p:HapticEffect",["SecondaryActivated"]="e:RBXScriptSignal",["Selected"]="p:boolean",["Style"]="p:EnumButtonStyle"}}
C.types["GuiLabel"]={parent="GuiObject",members={}}
C.types["GuiMain"]={parent="ScreenGui",members={}}
C.types["GuiObject"]={parent="GuiBase2d",members={["Active"]="p:boolean",["AnchorPoint"]="p:Vector2",["AutomaticSize"]="p:EnumAutomaticSize",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["BorderColor3"]="p:Color3",["BorderMode"]="p:EnumBorderMode",["BorderSizePixel"]="p:number",["ClipsDescendants"]="p:boolean",["GuiState"]="p:EnumGuiState",["InputBegan"]="e:RBXScriptSignal",["InputChanged"]="e:RBXScriptSignal",["InputEnded"]="e:RBXScriptSignal",["InputSink"]="p:EnumInputSink",["Interactable"]="p:boolean",["LayoutOrder"]="p:number",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal",["MouseMoved"]="e:RBXScriptSignal",["MouseWheelBackward"]="e:RBXScriptSignal",["MouseWheelForward"]="e:RBXScriptSignal",["NextSelectionDown"]="p:GuiObject",["NextSelectionLeft"]="p:GuiObject",["NextSelectionRight"]="p:GuiObject",["NextSelectionUp"]="p:GuiObject",["Position"]="p:UDim2",["Rotation"]="p:number",["Selectable"]="p:boolean",["SelectionGained"]="e:RBXScriptSignal",["SelectionImageObject"]="p:GuiObject",["SelectionLost"]="e:RBXScriptSignal",["SelectionOrder"]="p:number",["Size"]="p:UDim2",["SizeConstraint"]="p:EnumSizeConstraint",["TouchLongPress"]="e:RBXScriptSignal",["TouchPan"]="e:RBXScriptSignal",["TouchPinch"]="e:RBXScriptSignal",["TouchRotate"]="e:RBXScriptSignal",["TouchSwipe"]="e:RBXScriptSignal",["TouchTap"]="e:RBXScriptSignal",["TweenPosition"]="m:boolean",["TweenSize"]="m:boolean",["TweenSizeAndPosition"]="m:boolean",["Visible"]="p:boolean",["ZIndex"]="p:number"}}
C.types["GuiService"]={parent="Instance",members={["AddSelectionParent"]="m:nil",["AddSelectionTuple"]="m:nil",["AutoSelectGuiEnabled"]="p:boolean",["CloseInspectMenu"]="m:nil",["CoreGuiNavigationEnabled"]="p:boolean",["DismissNotification"]="m:boolean",["GetEmotesMenuOpen"]="m:boolean",["GetGameplayPausedNotificationEnabled"]="m:boolean",["GetGuiInset"]="m:?",["GetInsetArea"]="m:Rect",["GetInspectMenuEnabled"]="m:boolean",["GuiNavigationEnabled"]="p:boolean",["InspectPlayerFromHumanoidDescription"]="m:nil",["InspectPlayerFromUserId"]="m:nil",["IsTenFootInterface"]="m:boolean",["MenuClosed"]="e:RBXScriptSignal",["MenuIsOpen"]="p:boolean",["MenuOpened"]="e:RBXScriptSignal",["PreferredTextSize"]="p:EnumPreferredTextSize",["PreferredTransparency"]="p:number",["ReducedMotionEnabled"]="p:boolean",["RemoveSelectionGroup"]="m:nil",["Select"]="m:nil",["SelectedObject"]="p:GuiObject",["SendNotification"]="m:string",["SetEmotesMenuOpen"]="m:nil",["SetGameplayPausedNotificationEnabled"]="m:nil",["SetInspectMenuEnabled"]="m:nil",["TopbarInset"]="p:Rect",["TouchControlsEnabled"]="p:boolean",["ViewportDisplaySize"]="p:EnumDisplaySize"}}
C.types["GuidRegistryService"]={parent="Instance",members={}}
C.types["HSRDataContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["HandleAdornment"]={parent="PVAdornment",members={["AdornCullingMode"]="p:EnumAdornCullingMode",["AlwaysOnTop"]="p:boolean",["CFrame"]="p:CFrame",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal",["SizeRelativeOffset"]="p:Vector3",["ZIndex"]="p:number"}}
C.types["Handles"]={parent="HandlesBase",members={["Faces"]="p:Faces",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseDrag"]="e:RBXScriptSignal",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal",["Style"]="p:EnumHandlesStyle"}}
C.types["HandlesBase"]={parent="PartAdornment",members={}}
C.types["HapticEffect"]={parent="Instance",members={["Ended"]="e:RBXScriptSignal",["GetWaveformKeys"]="m:?",["Looped"]="p:boolean",["Play"]="m:nil",["Position"]="p:Vector3",["Radius"]="p:number",["SetWaveformKeys"]="m:nil",["Stop"]="m:nil",["Type"]="p:EnumHapticEffectType"}}
C.types["HapticService"]={parent="Instance",members={["GetMotor"]="m:?",["IsMotorSupported"]="m:boolean",["IsVibrationSupported"]="m:boolean",["SetMotor"]="m:nil"}}
C.types["HarmonyService"]={parent="Instance",members={}}
C.types["Hat"]={parent="Accoutrement",members={}}
C.types["HeapProfilerService"]={parent="Instance",members={}}
C.types["HeatmapQueryService"]={parent="Instance",members={}}
C.types["HeatmapService"]={parent="Instance",members={}}
C.types["HeightmapImporterService"]={parent="Instance",members={}}
C.types["HiddenPlayerService"]={parent="Instance",members={}}
C.types["HiddenSurfaceRemovalAsset"]={parent="Instance",members={}}
C.types["Highlight"]={parent="Instance",members={["Adornee"]="p:Instance",["DepthMode"]="p:EnumHighlightDepthMode",["Enabled"]="p:boolean",["FillColor"]="p:Color3",["FillTransparency"]="p:number",["OutlineColor"]="p:Color3",["OutlineTransparency"]="p:number"}}
C.types["HingeConstraint"]={parent="Constraint",members={["ActuatorType"]="p:EnumActuatorType",["AngularResponsiveness"]="p:number",["AngularSpeed"]="p:number",["AngularVelocity"]="p:number",["CurrentAngle"]="p:number",["LimitsEnabled"]="p:boolean",["LowerAngle"]="p:number",["MotorMaxAcceleration"]="p:number",["MotorMaxTorque"]="p:number",["Radius"]="p:number",["Restitution"]="p:number",["ServoMaxTorque"]="p:number",["TargetAngle"]="p:number",["UpperAngle"]="p:number"}}
C.types["Hint"]={parent="Message",members={}}
C.types["Hole"]={parent="Feature",members={}}
C.types["Hopper"]={parent="Instance",members={}}
C.types["HopperBin"]={parent="BackpackItem",members={["Active"]="p:boolean",["BinType"]="p:EnumBinType",["Deselected"]="e:RBXScriptSignal",["ReplicatedSelected"]="e:RBXScriptSignal",["Selected"]="e:RBXScriptSignal"}}
C.types["HttpRbxApiService"]={parent="Instance",members={["RequestLimitedAsync"]="m:string"}}
C.types["HttpRequest"]={parent="Instance",members={}}
C.types["HttpService"]={parent="Instance",members={["CreateWebStreamClient"]="m:WebStreamClient",["GenerateGUID"]="m:string",["GetAsync"]="m:string",["GetSecret"]="m:Secret",["HttpEnabled"]="p:boolean",["JSONDecode"]="m:any",["JSONEncode"]="m:string",["PostAsync"]="m:string",["RequestAccessTokenScopesAsync"]="m:Secret",["RequestAsync"]="m:HttpResponseData",["UrlEncode"]="m:string"}}
C.types["Humanoid"]={parent="Instance",members={["AddAccessory"]="m:nil",["AddCustomStatus"]="m:boolean",["AddStatus"]="m:boolean",["ApplyAvatarRulesAsync"]="m:nil",["ApplyDescription"]="m:nil",["ApplyDescriptionAsync"]="m:nil",["ApplyDescriptionFinished"]="e:RBXScriptSignal",["ApplyDescriptionReset"]="m:nil",["ApplyDescriptionResetAsync"]="m:nil",["AutoJumpEnabled"]="p:boolean",["AutoRotate"]="p:boolean",["AutomaticScalingEnabled"]="p:boolean",["BreakJointsOnDeath"]="p:boolean",["BuildRigFromAttachments"]="m:nil",["CameraOffset"]="p:Vector3",["ChangeState"]="m:nil",["Climbing"]="e:RBXScriptSignal",["Died"]="e:RBXScriptSignal",["DisplayDistanceType"]="p:EnumHumanoidDisplayDistanceType",["DisplayName"]="p:string",["EquipTool"]="m:nil",["EvaluateStateMachine"]="p:boolean",["FallingDown"]="e:RBXScriptSignal",["FloorMaterial"]="p:EnumMaterial",["FreeFalling"]="e:RBXScriptSignal",["GetAccessories"]="m:?",["GetAppliedDescription"]="m:HumanoidDescription",["GetBodyPartR15"]="m:EnumBodyPartR15",["GetCanCollideOnDeath"]="m:boolean",["GetLimb"]="m:EnumLimb",["GetMoveVelocity"]="m:Vector3",["GetPlayingAnimationTracks"]="m:?",["GetRelativeVelocityAtFloor"]="m:Vector3",["GetState"]="m:EnumHumanoidStateType",["GetStateEnabled"]="m:boolean",["GetStatuses"]="m:?",["GettingUp"]="e:RBXScriptSignal",["HasCustomStatus"]="m:boolean",["HasStatus"]="m:boolean",["Health"]="p:number",["HealthChanged"]="e:RBXScriptSignal",["HealthDisplayDistance"]="p:number",["HealthDisplayType"]="p:EnumHumanoidHealthDisplayType",["HipHeight"]="p:number",["Jump"]="p:boolean",["JumpHeight"]="p:number",["JumpPower"]="p:number",["Jumping"]="e:RBXScriptSignal",["LoadAnimation"]="m:AnimationTrack",["MaxHealth"]="p:number",["MaxSlopeAngle"]="p:number",["Move"]="m:nil",["MoveDirection"]="p:Vector3",["MoveTo"]="m:nil",["MoveToFinished"]="e:RBXScriptSignal",["NameDisplayDistance"]="p:number",["NameOcclusion"]="p:EnumNameOcclusion",["PlatformStand"]="p:boolean",["PlatformStanding"]="e:RBXScriptSignal",["PlayEmote"]="m:boolean",["PlayEmoteAsync"]="m:boolean",["Ragdoll"]="e:RBXScriptSignal",["RemoveAccessories"]="m:nil",["RemoveCustomStatus"]="m:boolean",["RemoveStatus"]="m:boolean",["ReplaceBodyPartR15"]="m:boolean",["RequiresNeck"]="p:boolean",["RigType"]="p:EnumHumanoidRigType",["RootPart"]="p:BasePart",["Running"]="e:RBXScriptSignal",["SeatPart"]="p:?",["Seated"]="e:RBXScriptSignal",["SetStateEnabled"]="m:nil",["Sit"]="p:boolean",["StateChanged"]="e:RBXScriptSignal",["StateEnabledChanged"]="e:RBXScriptSignal",["Strafing"]="e:RBXScriptSignal",["Swimming"]="e:RBXScriptSignal",["TakeDamage"]="m:nil",["TargetPoint"]="p:Vector3",["Touched"]="e:RBXScriptSignal",["UnequipTools"]="m:nil",["UseJumpPower"]="p:boolean",["UsesAvatarCollider"]="p:boolean",["WalkSpeed"]="p:number",["WalkToPart"]="p:BasePart",["WalkToPoint"]="p:Vector3",["loadAnimation"]="m:AnimationTrack",["takeDamage"]="m:nil"}}
C.types["HumanoidController"]={parent="Controller",members={}}
C.types["HumanoidDescription"]={parent="Instance",members={["AddEmote"]="m:nil",["BackAccessory"]="p:string",["BodyTypeScale"]="p:number",["ClimbAnimation"]="p:number",["DepthScale"]="p:number",["EmotesChanged"]="e:RBXScriptSignal",["EquippedEmotesChanged"]="e:RBXScriptSignal",["Face"]="p:number",["FaceAccessory"]="p:string",["FallAnimation"]="p:number",["FrontAccessory"]="p:string",["GetAccessories"]="m:?",["GetEmotes"]="m:?",["GetEquippedEmotes"]="m:?",["GraphicTShirt"]="p:number",["HairAccessory"]="p:string",["HatAccessory"]="p:string",["Head"]="p:number",["HeadColor"]="p:Color3",["HeadScale"]="p:number",["HeightScale"]="p:number",["IdleAnimation"]="p:number",["JumpAnimation"]="p:number",["LeftArm"]="p:number",["LeftArmColor"]="p:Color3",["LeftLeg"]="p:number",["LeftLegColor"]="p:Color3",["MoodAnimation"]="p:number",["NeckAccessory"]="p:string",["Pants"]="p:number",["ProportionScale"]="p:number",["RemoveEmote"]="m:nil",["RightArm"]="p:number",["RightArmColor"]="p:Color3",["RightLeg"]="p:number",["RightLegColor"]="p:Color3",["RunAnimation"]="p:number",["SetAccessories"]="m:?",["SetEmotes"]="m:?",["SetEquippedEmotes"]="m:?",["Shirt"]="p:number",["ShouldersAccessory"]="p:string",["StaticFacialAnimation"]="p:boolean",["SwimAnimation"]="p:number",["Torso"]="p:number",["TorsoColor"]="p:Color3",["UseAvatarSettings"]="p:boolean",["WaistAccessory"]="p:string",["WalkAnimation"]="p:number",["WidthScale"]="p:number"}}
C.types["HumanoidRigDescription"]={parent="Instance",members={["Chest"]="p:Instance",["ChestRangeMax"]="p:Vector3",["ChestRangeMin"]="p:Vector3",["ChestSize"]="p:number",["ChestTposeAdjustment"]="p:CFrame",["GetJoint"]="m:Instance",["GetJointFromName"]="m:Instance",["GetJointNames"]="m:?",["GetR15JointLabels"]="m:?",["GetR15JointNames"]="m:?",["GetR6JointNames"]="m:?",["HeadBase"]="p:Instance",["HeadBaseRangeMax"]="p:Vector3",["HeadBaseRangeMin"]="p:Vector3",["HeadBaseSize"]="p:number",["HeadBaseTposeAdjustment"]="p:CFrame",["LeftAnkle"]="p:Instance",["LeftAnkleRangeMax"]="p:Vector3",["LeftAnkleRangeMin"]="p:Vector3",["LeftAnkleSize"]="p:number",["LeftAnkleTposeAdjustment"]="p:CFrame",["LeftClavicle"]="p:Instance",["LeftClavicleRangeMax"]="p:Vector3",["LeftClavicleRangeMin"]="p:Vector3",["LeftClavicleSize"]="p:number",["LeftClavicleTposeAdjustment"]="p:CFrame",["LeftElbow"]="p:Instance",["LeftElbowRangeMax"]="p:Vector3",["LeftElbowRangeMin"]="p:Vector3",["LeftElbowSize"]="p:number",["LeftElbowTposeAdjustment"]="p:CFrame",["LeftHip"]="p:Instance",["LeftHipRangeMax"]="p:Vector3",["LeftHipRangeMin"]="p:Vector3",["LeftHipSize"]="p:number",["LeftHipTposeAdjustment"]="p:CFrame",["LeftKnee"]="p:Instance",["LeftKneeRangeMax"]="p:Vector3",["LeftKneeRangeMin"]="p:Vector3",["LeftKneeSize"]="p:number",["LeftKneeTposeAdjustment"]="p:CFrame",["LeftShoulder"]="p:Instance",["LeftShoulderRangeMax"]="p:Vector3",["LeftShoulderRangeMin"]="p:Vector3",["LeftShoulderSize"]="p:number",["LeftShoulderTposeAdjustment"]="p:CFrame",["LeftToeBase"]="p:Instance",["LeftToeBaseRangeMax"]="p:Vector3",["LeftToeBaseRangeMin"]="p:Vector3",["LeftToeBaseSize"]="p:number",["LeftToeBaseTposeAdjustment"]="p:CFrame",["LeftWrist"]="p:Instance",["LeftWristRangeMax"]="p:Vector3",["LeftWristRangeMin"]="p:Vector3",["LeftWristSize"]="p:number",["LeftWristTposeAdjustment"]="p:CFrame",["Neck"]="p:Instance",["NeckRangeMax"]="p:Vector3",["NeckRangeMin"]="p:Vector3",["NeckSize"]="p:number",["NeckTposeAdjustment"]="p:CFrame",["OriginOffset"]="p:CFrame",["RightAnkle"]="p:Instance",["RightAnkleRangeMax"]="p:Vector3",["RightAnkleRangeMin"]="p:Vector3",["RightAnkleSize"]="p:number",["RightAnkleTposeAdjustment"]="p:CFrame",["RightClavicle"]="p:Instance",["RightClavicleRangeMax"]="p:Vector3",["RightClavicleRangeMin"]="p:Vector3",["RightClavicleSize"]="p:number",["RightClavicleTposeAdjustment"]="p:CFrame",["RightElbow"]="p:Instance",["RightElbowRangeMax"]="p:Vector3",["RightElbowRangeMin"]="p:Vector3",["RightElbowSize"]="p:number",["RightElbowTposeAdjustment"]="p:CFrame",["RightHip"]="p:Instance",["RightHipRangeMax"]="p:Vector3",["RightHipRangeMin"]="p:Vector3",["RightHipSize"]="p:number",["RightHipTposeAdjustment"]="p:CFrame",["RightKnee"]="p:Instance",["RightKneeRangeMax"]="p:Vector3",["RightKneeRangeMin"]="p:Vector3",["RightKneeSize"]="p:number",["RightKneeTposeAdjustment"]="p:CFrame",["RightShoulder"]="p:Instance",["RightShoulderRangeMax"]="p:Vector3",["RightShoulderRangeMin"]="p:Vector3",["RightShoulderSize"]="p:number",["RightShoulderTposeAdjustment"]="p:CFrame",["RightToeBase"]="p:Instance",["RightToeBaseRangeMax"]="p:Vector3",["RightToeBaseRangeMin"]="p:Vector3",["RightToeBaseSize"]="p:number",["RightToeBaseTposeAdjustment"]="p:CFrame",["RightWrist"]="p:Instance",["RightWristRangeMax"]="p:Vector3",["RightWristRangeMin"]="p:Vector3",["RightWristSize"]="p:number",["RightWristTposeAdjustment"]="p:CFrame",["Root"]="p:Instance",["RootRangeMax"]="p:Vector3",["RootRangeMin"]="p:Vector3",["RootSize"]="p:number",["RootTposeAdjustment"]="p:CFrame",["SetJoint"]="m:nil",["SetTposeAdjustment"]="m:nil",["Spine"]="p:Instance",["SpineRangeMax"]="p:Vector3",["SpineRangeMin"]="p:Vector3",["SpineSize"]="p:number",["SpineTposeAdjustment"]="p:CFrame",["Waist"]="p:Instance",["WaistRangeMax"]="p:Vector3",["WaistRangeMin"]="p:Vector3",["WaistSize"]="p:number",["WaistTposeAdjustment"]="p:CFrame"}}
C.types["IKControl"]={parent="Instance",members={["ChainRoot"]="p:Instance",["Enabled"]="p:boolean",["EndEffector"]="p:Instance",["EndEffectorOffset"]="p:CFrame",["GetChainCount"]="m:number",["GetChainLength"]="m:number",["GetNodeLocalCFrame"]="m:CFrame",["GetNodeWorldCFrame"]="m:CFrame",["GetRawFinalTarget"]="m:CFrame",["GetSmoothedFinalTarget"]="m:CFrame",["Offset"]="p:CFrame",["Pole"]="p:Instance",["Priority"]="p:number",["SmoothTime"]="p:number",["Target"]="p:Instance",["Type"]="p:EnumIKControlType",["Weight"]="p:number"}}
C.types["ILegacyStudioBridge"]={parent="Instance",members={}}
C.types["IXPService"]={parent="Instance",members={}}
C.types["ImageButton"]={parent="GuiButton",members={["HoverImage"]="p:ContentId",["HoverImageContent"]="p:Content",["Image"]="p:ContentId",["ImageColor3"]="p:Color3",["ImageContent"]="p:Content",["ImageRectOffset"]="p:Vector2",["ImageRectSize"]="p:Vector2",["ImageTransparency"]="p:number",["IsLoaded"]="p:boolean",["PressedImage"]="p:ContentId",["PressedImageContent"]="p:Content",["ResampleMode"]="p:EnumResamplerMode",["ScaleType"]="p:EnumScaleType",["SliceCenter"]="p:Rect",["SliceScale"]="p:number",["TileSize"]="p:UDim2"}}
C.types["ImageHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Image"]="p:ContentId",["ImageContent"]="p:Content",["Size"]="p:Vector2"}}
C.types["ImageLabel"]={parent="GuiLabel",members={["Image"]="p:ContentId",["ImageColor3"]="p:Color3",["ImageContent"]="p:Content",["ImageRectOffset"]="p:Vector2",["ImageRectSize"]="p:Vector2",["ImageTransparency"]="p:number",["IsLoaded"]="p:boolean",["ResampleMode"]="p:EnumResamplerMode",["ScaleType"]="p:EnumScaleType",["SliceCenter"]="p:Rect",["SliceScale"]="p:number",["TileSize"]="p:UDim2"}}
C.types["ImageScreenCaptureService"]={parent="Instance",members={}}
C.types["ImportSession"]={parent="Instance",members={["UploadComplete"]="e:RBXScriptSignal",["UploadProgress"]="e:RBXScriptSignal"}}
C.types["IncrementalPatchBuilder"]={parent="Instance",members={["AddPathsToBundle"]="p:boolean",["BuildDebouncePeriod"]="p:number",["HighCompression"]="p:boolean",["SerializePatch"]="p:boolean",["UseFileLevelCompressionInsteadOfChunk"]="p:boolean",["ZstdCompression"]="p:boolean"}}
C.types["InputAction"]={parent="Instance",members={["DisplayName"]="p:string",["Enabled"]="p:boolean",["Fire"]="m:nil",["GetState"]="m:any",["PreferredBinding"]="p:InputBinding",["Pressed"]="e:RBXScriptSignal",["Released"]="e:RBXScriptSignal",["StateChanged"]="e:RBXScriptSignal",["Type"]="p:EnumInputActionType"}}
C.types["InputActionLabel"]={parent="GuiObject",members={["FontFace"]="p:Font",["ImageColor3"]="p:Color3",["ImageTransparency"]="p:number",["InputAction"]="p:InputAction",["ResolvedImageContent"]="p:Content",["ResolvedText"]="p:string",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextTransparency"]="p:number",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["InputBinding"]={parent="Instance",members={["Backward"]="p:EnumKeyCode",["ClampMagnitudeToOne"]="p:boolean",["Deadzone"]="p:NumberRange",["DisplayImage"]="p:Content",["DisplayName"]="p:string",["Down"]="p:EnumKeyCode",["Fire"]="m:nil",["Forward"]="p:EnumKeyCode",["KeyCode"]="p:EnumKeyCode",["Left"]="p:EnumKeyCode",["PointerIndex"]="p:number",["PressedThreshold"]="p:number",["PrimaryModifier"]="p:EnumKeyCode",["Recalibrate"]="m:nil",["ReleasedThreshold"]="p:number",["ResponseCurve"]="p:number",["Right"]="p:EnumKeyCode",["Scale"]="p:number",["SecondaryModifier"]="p:EnumKeyCode",["Type"]="p:EnumInputBindingType",["UIButton"]="p:GuiButton",["UIModifier"]="p:GuiButton",["Up"]="p:EnumKeyCode",["Vector2Scale"]="p:Vector2",["Vector3Scale"]="p:Vector3"}}
C.types["InputContext"]={parent="Instance",members={["Enabled"]="p:boolean",["Priority"]="p:number",["Sink"]="p:boolean"}}
C.types["InputDebugService"]={parent="Instance",members={}}
C.types["InputObject"]={parent="Instance",members={["Delta"]="p:Vector3",["IsModifierKeyDown"]="m:boolean",["KeyCode"]="p:EnumKeyCode",["Position"]="p:Vector3",["UserInputState"]="p:EnumUserInputState",["UserInputType"]="p:EnumUserInputType"}}
C.types["InputReplayService"]={parent="Instance",members={}}
C.types["InsertService"]={parent="Instance",members={["ApproveAssetId"]="m:nil",["ApproveAssetVersionId"]="m:nil",["CreateMeshPartAsync"]="m:MeshPart",["GetBaseCategories"]="m:?",["GetBaseSets"]="m:?",["GetCollection"]="m:?",["GetFreeDecals"]="m:?",["GetFreeDecalsAsync"]="m:?",["GetFreeModels"]="m:?",["GetFreeModelsAsync"]="m:?",["GetLatestAssetVersionAsync"]="m:number",["GetUserCategories"]="m:?",["GetUserSets"]="m:?",["Insert"]="m:nil",["InternalDelete"]="e:RBXScriptSignal",["LoadAsset"]="m:Instance",["LoadAssetVersion"]="m:Instance",["loadAsset"]="m:Instance"}}
C.types["Instance"]={parent="Object",members={["AddTag"]="m:nil",["AncestryChanged"]="e:RBXScriptSignal",["Archivable"]="p:boolean",["AttributeChanged"]="e:RBXScriptSignal",["Capabilities"]="p:SecurityCapabilities",["ChildAdded"]="e:RBXScriptSignal",["ChildRemoved"]="e:RBXScriptSignal",["ClearAllChildren"]="m:nil",["Clone"]="m:Instance",["DescendantAdded"]="e:RBXScriptSignal",["DescendantRemoving"]="e:RBXScriptSignal",["Destroy"]="m:nil",["Destroying"]="e:RBXScriptSignal",["FindFirstAncestor"]="m:Instance",["FindFirstAncestorOfClass"]="m:Instance",["FindFirstAncestorWhichIsA"]="m:Instance",["FindFirstChild"]="m:Instance",["FindFirstChildOfClass"]="m:Instance",["FindFirstChildWhichIsA"]="m:Instance",["FindFirstDescendant"]="m:Instance",["GetActor"]="m:Actor",["GetAttribute"]="m:unknown",["GetAttributeChangedSignal"]="m:?",["GetAttributes"]="m:?",["GetChildren"]="m:?",["GetDescendants"]="m:?",["GetFullName"]="m:string",["GetStyled"]="m:any",["GetStyledPropertyChangedSignal"]="m:RBXScriptSignal",["GetTags"]="m:?",["HasTag"]="m:boolean",["IsAncestorOf"]="m:boolean",["IsDescendantOf"]="m:boolean",["IsPropertyModified"]="m:boolean",["Name"]="p:string",["Parent"]="p:Instance",["QueryDescendants"]="m:?",["Remove"]="m:nil",["RemoveTag"]="m:nil",["ResetPropertyToDefault"]="m:nil",["Sandboxed"]="p:boolean",["SetAttribute"]="m:nil",["StyledPropertiesChanged"]="e:RBXScriptSignal",["WaitForChild"]="m:Instance",["children"]="m:?",["clone"]="m:Instance",["destroy"]="m:nil",["findFirstChild"]="m:Instance",["getChildren"]="m:?",["isDescendantOf"]="m:boolean",["remove"]="m:nil"}}
C.types["InstanceAdornment"]={parent="GuiBase3d",members={["Adornee"]="p:Instance"}}
C.types["InstanceExtensionsService"]={parent="Instance",members={}}
C.types["InstanceFileSyncService"]={parent="Instance",members={}}
C.types["InstanceHandle"]={parent=nil,members={["Get"]="m:Instance",["Wait"]="m:Instance"}}
C.types["InstanceRegistryService"]={parent="Instance",members={["GetIdentity"]="m:ScopedInstanceIdentity"}}
C.types["IntConstrainedValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["ConstrainedValue"]="p:number",["MaxValue"]="p:number",["MinValue"]="p:number",["Value"]="p:number"}}
C.types["IntValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:number"}}
C.types["IntegrityService"]={parent="Instance",members={["EvaluatePlayerDeviceTrust"]="p:?"}}
C.types["IntentService"]={parent="Instance",members={}}
C.types["InternalMessagingService"]={parent="Instance",members={}}
C.types["InternalMessagingServiceVerifier"]={parent="Instance",members={}}
C.types["InternalSyncItem"]={parent="Instance",members={}}
C.types["InternalSyncService"]={parent="Instance",members={}}
C.types["IntersectOperation"]={parent="PartOperation",members={}}
C.types["InventoryPages"]={parent="Pages",members={}}
C.types["JointImportData"]={parent="BaseImportData",members={}}
C.types["JointInstance"]={parent="Instance",members={["Active"]="p:boolean",["C0"]="p:CFrame",["C1"]="p:CFrame",["Enabled"]="p:boolean",["Part0"]="p:BasePart",["Part1"]="p:BasePart"}}
C.types["JointsService"]={parent="Instance",members={["ClearJoinAfterMoveJoints"]="m:nil",["CreateJoinAfterMoveJoints"]="m:nil",["SetJoinAfterMoveInstance"]="m:nil",["SetJoinAfterMoveTarget"]="m:nil",["ShowPermissibleJoints"]="m:nil"}}
C.types["KeyboardService"]={parent="Instance",members={}}
C.types["Keyframe"]={parent="Instance",members={["AddMarker"]="m:nil",["AddPose"]="m:nil",["GetMarkers"]="m:?",["GetPoses"]="m:?",["RemoveMarker"]="m:nil",["RemovePose"]="m:nil",["Time"]="p:number"}}
C.types["KeyframeMarker"]={parent="Instance",members={["Value"]="p:string"}}
C.types["KeyframeSequence"]={parent="AnimationClip",members={["AddKeyframe"]="m:nil",["GetKeyframes"]="m:?",["RemoveKeyframe"]="m:nil"}}
C.types["KeyframeSequenceProvider"]={parent="Instance",members={["GetAnimations"]="m:Instance",["GetAnimationsAsync"]="m:Instance",["GetKeyframeSequenceAsync"]="m:Instance",["RegisterActiveKeyframeSequence"]="m:ContentId",["RegisterKeyframeSequence"]="m:ContentId"}}
C.types["LanguageService"]={parent="Instance",members={["GetCapabilitiesUsedInPackageAsync"]="m:?"}}
C.types["LayerCollector"]={parent="GuiBase2d",members={["Enabled"]="p:boolean",["GetGuiObjectsAtPosition"]="m:?",["GetLayoutNodeTree"]="m:?",["InputSinkEnabled"]="p:EnumRolloutState",["ResetOnSpawn"]="p:boolean",["ZIndexBehavior"]="p:EnumZIndexBehavior"}}
C.types["LegacyStudioBridge"]={parent="ILegacyStudioBridge",members={}}
C.types["Light"]={parent="Instance",members={["Brightness"]="p:number",["Color"]="p:Color3",["Enabled"]="p:boolean",["Shadows"]="p:boolean"}}
C.types["Lighting"]={parent="Instance",members={["Ambient"]="p:Color3",["AmbientOcclusionIntensity"]="p:number",["Brightness"]="p:number",["ClockTime"]="p:number",["ColorShift_Bottom"]="p:Color3",["ColorShift_Top"]="p:Color3",["EnvironmentDiffuseScale"]="p:number",["EnvironmentSpecularScale"]="p:number",["ExposureCompensation"]="p:number",["FogColor"]="p:Color3",["FogEnd"]="p:number",["FogStart"]="p:number",["GeographicLatitude"]="p:number",["GetMinutesAfterMidnight"]="m:number",["GetMoonDirection"]="m:Vector3",["GetMoonPhase"]="m:number",["GetSunDirection"]="m:Vector3",["GlobalShadows"]="p:boolean",["LightAttenuationMode"]="p:EnumLightAttenuationMode",["LightingChanged"]="e:RBXScriptSignal",["LightingStyle"]="p:EnumLightingStyle",["OutdoorAmbient"]="p:Color3",["PrioritizeLightingQuality"]="p:boolean",["SetMinutesAfterMidnight"]="m:nil",["ShadowSoftness"]="p:number",["TimeOfDay"]="p:string",["getMinutesAfterMidnight"]="m:number",["setMinutesAfterMidnight"]="m:nil"}}
C.types["LineForce"]={parent="Constraint",members={["ApplyAtCenterOfMass"]="p:boolean",["InverseSquareLaw"]="p:boolean",["Magnitude"]="p:number",["MaxForce"]="p:number",["ReactionForceEnabled"]="p:boolean"}}
C.types["LineHandleAdornment"]={parent="HandleAdornment",members={["Length"]="p:number",["Thickness"]="p:number"}}
C.types["LinearVelocity"]={parent="Constraint",members={["ForceLimitMode"]="p:EnumForceLimitMode",["ForceLimitsEnabled"]="p:boolean",["LineDirection"]="p:Vector3",["LineVelocity"]="p:number",["MaxAxesForce"]="p:Vector3",["MaxForce"]="p:number",["MaxPlanarAxesForce"]="p:Vector2",["PlaneVelocity"]="p:Vector2",["PrimaryTangentAxis"]="p:Vector3",["ReactionForceEnabled"]="p:boolean",["RelativeTo"]="p:EnumActuatorRelativeTo",["SecondaryTangentAxis"]="p:Vector3",["VectorVelocity"]="p:Vector3",["VelocityConstraintMode"]="p:EnumVelocityConstraintMode"}}
C.types["LinkedInstanceService"]={parent="Instance",members={["GetLinkedInstances"]="m:?",["GetOverrides"]="m:DataModelDiff",["IsLinked"]="m:boolean",["OverrideStateChanged"]="e:RBXScriptSignal",["OverridesCleared"]="e:RBXScriptSignal",["RevertAttributeOverridesAsync"]="m:nil",["RevertInstanceOverridesAsync"]="m:nil",["RevertPackageOverridesAsync"]="m:nil",["RevertPropertyOverridesAsync"]="m:nil",["Unlink"]="m:nil"}}
C.types["LinkingService"]={parent="Instance",members={}}
C.types["LiveScriptingService"]={parent="Instance",members={}}
C.types["LiveSyncService"]={parent="Instance",members={["GetSyncState"]="m:?",["HasSyncedInstances"]="p:boolean",["SyncStatusChanged"]="e:RBXScriptSignal"}}
C.types["LoadedFile"]={parent="Object",members={}}
C.types["LoadedFileService"]={parent="Instance",members={}}
C.types["LocalDebuggerConnection"]={parent="DebuggerConnection",members={}}
C.types["LocalScript"]={parent="Script",members={}}
C.types["LocalStorageService"]={parent="Instance",members={}}
C.types["LocalizationService"]={parent="Instance",members={["GetCorescriptLocalizations"]="m:?",["GetCountryRegionForPlayerAsync"]="m:string",["GetTableEntries"]="m:?",["GetTranslatorForLocaleAsync"]="m:Translator",["GetTranslatorForPlayer"]="m:Translator",["GetTranslatorForPlayerAsync"]="m:Translator",["RobloxLocaleId"]="p:string",["SystemLocaleId"]="p:string"}}
C.types["LocalizationTable"]={parent="Instance",members={["GetContents"]="m:string",["GetEntries"]="m:?",["GetString"]="m:string",["GetTranslator"]="m:Translator",["RemoveEntry"]="m:nil",["RemoveEntryValue"]="m:nil",["RemoveKey"]="m:nil",["RemoveTargetLocale"]="m:nil",["SetContents"]="m:nil",["SetEntries"]="m:nil",["SetEntry"]="m:nil",["SetEntryContext"]="m:nil",["SetEntryExample"]="m:nil",["SetEntryKey"]="m:nil",["SetEntrySource"]="m:nil",["SetEntryValue"]="m:nil",["SourceLocaleId"]="p:string"}}
C.types["LodDataEntity"]={parent="Instance",members={["EntityLodEnabled"]="p:boolean"}}
C.types["LodDataService"]={parent="Instance",members={}}
C.types["LogReporterService"]={parent="Instance",members={}}
C.types["LogService"]={parent="Instance",members={["ClearOutput"]="m:nil",["Error"]="m:nil",["GetLogHistory"]="m:?",["GetLogHistoryAsync"]="m:?",["GetLogger"]="m:Logger",["Info"]="m:nil",["Log"]="m:nil",["MessageOut"]="e:RBXScriptSignal",["Output"]="m:nil",["Warn"]="m:nil"}}
C.types["Logger"]={parent="Object",members={["Error"]="m:nil",["FullPath"]="p:string",["GetLogger"]="m:Logger",["Info"]="m:nil",["Log"]="m:nil",["MessageOut"]="e:RBXScriptSignal",["Name"]="p:string",["Output"]="m:nil",["Warn"]="m:nil"}}
C.types["LoginService"]={parent="Instance",members={}}
C.types["LuaSettings"]={parent="Instance",members={}}
C.types["LuaSourceContainer"]={parent="Instance",members={}}
C.types["LuaWebService"]={parent="Instance",members={}}
C.types["LuauExpression"]={parent="Object",members={}}
C.types["LuauExpressionService"]={parent="Instance",members={}}
C.types["LuauScriptAnalyzerService"]={parent="Instance",members={}}
C.types["MLModelDeliveryService"]={parent="Instance",members={}}
C.types["MLService"]={parent="Instance",members={["CreateSessionAsync"]="m:MLSession",["IsPostProcessReady"]="m:boolean",["LoadPostProcessModelAsync"]="m:nil",["SetPostProcessEnabled"]="m:nil"}}
C.types["MLSession"]={parent="Object",members={["ForwardAsync"]="m:?"}}
C.types["MakeupDescription"]={parent="Instance",members={["AssetId"]="p:number",["GetAppliedInstance"]="m:Instance",["Instance"]="p:Instance",["MakeupType"]="p:EnumMakeupType",["Order"]="p:number"}}
C.types["ManualGlue"]={parent="ManualSurfaceJointInstance",members={}}
C.types["ManualSurfaceJointInstance"]={parent="JointInstance",members={}}
C.types["ManualWeld"]={parent="ManualSurfaceJointInstance",members={}}
C.types["MarkerCurve"]={parent="Instance",members={["GetMarkerAtIndex"]="m:?",["GetMarkers"]="m:?",["InsertMarkerAtTime"]="m:?",["Length"]="p:number",["RemoveMarkerAtIndex"]="m:number"}}
C.types["MarketplaceService"]={parent="Instance",members={["BindReceiptHandler"]="m:RBXScriptConnection",["CanUsersTransferRobuxAsync"]="m:EnumRobuxTransferEligibility",["GetDeveloperProductsAsync"]="m:Pages",["GetPassOwnershipAsync"]="m:?",["GetProductInfo"]="m:?",["GetProductInfoAsync"]="m:?",["GetRobloxSubscriptionDetailsAsync"]="m:?",["GetSubscriptionProductInfoAsync"]="m:?",["GetUserSubscriptionDetailsAsync"]="m:?",["GetUserSubscriptionPaymentHistoryAsync"]="m:?",["GetUserSubscriptionStatusAsync"]="m:?",["GetUsersPriceLevelsAsync"]="m:?",["OpenShop"]="m:nil",["PlayerOwnsAsset"]="m:boolean",["PlayerOwnsAssetAsync"]="m:boolean",["PlayerOwnsBundle"]="m:boolean",["PlayerOwnsBundleAsync"]="m:boolean",["ProcessReceipt"]="p:?",["PromptBulkPurchase"]="m:nil",["PromptBulkPurchaseFinished"]="e:RBXScriptSignal",["PromptBundlePurchase"]="m:nil",["PromptBundlePurchaseFinished"]="e:RBXScriptSignal",["PromptCancelSubscription"]="m:nil",["PromptGamePassPurchase"]="m:nil",["PromptGamePassPurchaseFinished"]="e:RBXScriptSignal",["PromptPremiumPurchase"]="m:nil",["PromptPremiumPurchaseFinished"]="e:RBXScriptSignal",["PromptProductPurchase"]="m:nil",["PromptProductPurchaseFinished"]="e:RBXScriptSignal",["PromptPurchase"]="m:nil",["PromptPurchaseFinished"]="e:RBXScriptSignal",["PromptRobloxSubscriptionPurchase"]="m:nil",["PromptRobloxSubscriptionPurchaseFinished"]="e:RBXScriptSignal",["PromptRobuxTransferAsync"]="m:string",["PromptSubscriptionPurchase"]="m:nil",["PromptSubscriptionPurchaseFinished"]="e:RBXScriptSignal",["PromptVIPServerPurchase"]="m:nil",["RankProductsAsync"]="m:RankedItemArray",["RecommendTopProductsAsync"]="m:RankedItemArray",["UserOwnsGamePassAsync"]="m:boolean"}}
C.types["MatchmakingService"]={parent="Instance",members={["GetServerAttribute"]="m:?",["InitializeServerAttributesForStudio"]="m:?",["SetServerAttribute"]="m:?"}}
C.types["MaterialGenerationService"]={parent="Instance",members={}}
C.types["MaterialImportData"]={parent="BaseImportData",members={["DiffuseFilePath"]="p:string",["DiffuseVersionedAssetId"]="p:number",["EmissiveFilePath"]="p:string",["EmissiveVersionedAssetId"]="p:number",["IsPbr"]="p:boolean",["MetalnessFilePath"]="p:string",["MetalnessVersionedAssetId"]="p:number",["NormalFilePath"]="p:string",["NormalVersionedAssetId"]="p:number",["RoughnessFilePath"]="p:string",["RoughnessVersionedAssetId"]="p:number"}}
C.types["MaterialService"]={parent="Instance",members={["GetBaseMaterialOverride"]="m:string",["GetMaterialVariant"]="m:MaterialVariant",["SetBaseMaterialOverride"]="m:nil"}}
C.types["MaterialVariant"]={parent="Instance",members={["AlphaMode"]="p:EnumAlphaMode",["BaseMaterial"]="p:EnumMaterial",["CustomPhysicalProperties"]="p:PhysicalProperties",["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["MaterialPattern"]="p:EnumMaterialPattern",["StudsPerTile"]="p:number"}}
C.types["MemStorageConnection"]={parent="Instance",members={}}
C.types["MemStorageService"]={parent="Instance",members={}}
C.types["MemoryStoreDistributedCounter"]={parent="Instance",members={["GetAsync"]="m:number",["IncrementAsync"]="m:number"}}
C.types["MemoryStoreHashMap"]={parent="Instance",members={["GetAsync"]="m:any",["ListItemsAsync"]="m:MemoryStoreHashMapPages",["RemoveAsync"]="m:nil",["SetAsync"]="m:boolean",["UpdateAsync"]="m:any"}}
C.types["MemoryStoreHashMapPages"]={parent="Pages",members={}}
C.types["MemoryStoreQueue"]={parent="Instance",members={["AddAsync"]="m:nil",["GetSizeAsync"]="m:number",["ReadAsync"]="m:?",["RemoveAsync"]="m:nil"}}
C.types["MemoryStoreService"]={parent="Instance",members={["GetDistributedCounter"]="m:MemoryStoreDistributedCounter",["GetHashMap"]="m:MemoryStoreHashMap",["GetQueue"]="m:MemoryStoreQueue",["GetSortedMap"]="m:MemoryStoreSortedMap"}}
C.types["MemoryStoreSortedMap"]={parent="Instance",members={["GetAsync"]="m:?",["GetRangeAsync"]="m:?",["GetSizeAsync"]="m:number",["RemoveAsync"]="m:nil",["SetAsync"]="m:boolean",["UpdateAsync"]="m:?"}}
C.types["MeshContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["MeshImportData"]={parent="BaseImportData",members={["Anchored"]="p:boolean",["CageManifold"]="p:boolean",["CageMeshIntersectedPreview"]="p:boolean",["CageMeshNotIntersected"]="p:boolean",["CageNoOverlappingVertices"]="p:boolean",["CageNonManifoldPreview"]="p:boolean",["CageOverlappingVerticesPreview"]="p:boolean",["CageUVMatched"]="p:boolean",["CageUVMisMatchedPreview"]="p:boolean",["Dimensions"]="p:Vector3",["DoubleSided"]="p:boolean",["IgnoreVertexColors"]="p:boolean",["IrrelevantCageModifiedPreview"]="p:boolean",["MeshHoleDetectedPreview"]="p:boolean",["MeshNoHoleDetected"]="p:boolean",["NoIrrelevantCageModified"]="p:boolean",["NoOuterCageFarExtendedFromMesh"]="p:boolean",["OuterCageFarExtendedFromMeshPreview"]="p:boolean",["PolygonCount"]="p:number",["UseImportedPivot"]="p:boolean",["VersionedAssetId"]="p:number"}}
C.types["MeshPart"]={parent="TriangleMeshPart",members={["ApplyMesh"]="m:nil",["DoubleSided"]="p:boolean",["GetSurfaceSlotsAsync"]="m:?",["HasSkinnedMesh"]="p:boolean",["MeshContent"]="p:Content",["MeshId"]="p:ContentId",["RenderFidelity"]="p:EnumRenderFidelity",["TextureContent"]="p:Content",["TextureID"]="p:ContentId"}}
C.types["Message"]={parent="Instance",members={["Text"]="p:string"}}
C.types["MessageBusConnection"]={parent="Instance",members={}}
C.types["MessageBusService"]={parent="Instance",members={}}
C.types["MessagingService"]={parent="Instance",members={["PublishAsync"]="m:nil",["SubscribeAsync"]="m:RBXScriptConnection"}}
C.types["MetaBreakpoint"]={parent="Instance",members={}}
C.types["MetaBreakpointContext"]={parent="Instance",members={}}
C.types["MetaBreakpointManager"]={parent="Instance",members={}}
C.types["MicroProfilerService"]={parent="Instance",members={["DataChanged"]="e:RBXScriptSignal",["GetDataInRange"]="m:number",["GetDataSize"]="m:number",["ProcessCommand"]="m:number"}}
C.types["Model"]={parent="PVInstance",members={["AddPersistentPlayer"]="m:nil",["BreakJoints"]="m:nil",["ExplorerIconContent"]="p:Content",["GetBoundingBox"]="m:?",["GetExtentsSize"]="m:Vector3",["GetModelCFrame"]="m:CFrame",["GetModelSize"]="m:Vector3",["GetPersistentPlayers"]="m:?",["GetPrimaryPartCFrame"]="m:CFrame",["GetScale"]="m:number",["LevelOfDetail"]="p:EnumModelLevelOfDetail",["MakeJoints"]="m:nil",["ModelStreamingMode"]="p:EnumModelStreamingMode",["MoveTo"]="m:nil",["PrimaryPart"]="p:BasePart",["RemovePersistentPlayer"]="m:nil",["ResetOrientationToIdentity"]="m:nil",["ScaleTo"]="m:nil",["SetIdentityOrientation"]="m:nil",["SetPrimaryPartCFrame"]="m:nil",["TranslateBy"]="m:nil",["WorldPivot"]="p:CFrame",["breakJoints"]="m:nil",["makeJoints"]="m:nil",["move"]="m:nil",["moveTo"]="m:nil"}}
C.types["ModelInfoService"]={parent="Instance",members={}}
C.types["ModerationService"]={parent="Instance",members={["BindReviewableContentEventProcessor"]="m:RBXScriptConnection",["BindViolationProcessor"]="m:RBXScriptConnection",["CreateReviewableContentAsync"]="m:string",["CreateReviewableContentKey"]="m:string",["InternalRequestReviewableContentReviewAsync"]="m:nil",["MockViolationCallbackAsync"]="m:nil"}}
C.types["ModuleScript"]={parent="LuaSourceContainer",members={["Source"]="p:ProtectedString"}}
C.types["MomentsService"]={parent="Instance",members={}}
C.types["Motor"]={parent="JointInstance",members={["CurrentAngle"]="p:number",["DesiredAngle"]="p:number",["MaxVelocity"]="p:number",["SetDesiredAngle"]="m:nil"}}
C.types["Motor6D"]={parent="Motor",members={["Transform"]="p:CFrame"}}
C.types["MotorFeature"]={parent="Feature",members={}}
C.types["Mouse"]={parent="Instance",members={["Button1Down"]="e:RBXScriptSignal",["Button1Up"]="e:RBXScriptSignal",["Button2Down"]="e:RBXScriptSignal",["Button2Up"]="e:RBXScriptSignal",["Hit"]="p:CFrame",["Icon"]="p:ContentId",["IconContent"]="p:Content",["Idle"]="e:RBXScriptSignal",["Move"]="e:RBXScriptSignal",["Origin"]="p:CFrame",["Target"]="p:BasePart",["TargetFilter"]="p:Instance",["TargetSurface"]="p:EnumNormalId",["UnitRay"]="p:Ray",["ViewSizeX"]="p:number",["ViewSizeY"]="p:number",["WheelBackward"]="e:RBXScriptSignal",["WheelForward"]="e:RBXScriptSignal",["X"]="p:number",["Y"]="p:number"}}
C.types["MouseService"]={parent="Instance",members={}}
C.types["MultipleDocumentInterfaceInstance"]={parent="Instance",members={}}
C.types["NavigationGenerator"]={parent="Instance",members={}}
C.types["NavigationLink"]={parent="Instance",members={}}
C.types["NavigationModifier"]={parent="Instance",members={}}
C.types["NavigationService"]={parent="Instance",members={}}
C.types["NegateOperation"]={parent="PartOperation",members={}}
C.types["NetworkClient"]={parent="NetworkPeer",members={["ConnectionAccepted"]="e:RBXScriptSignal",["ConnectionFailed"]="e:RBXScriptSignal"}}
C.types["NetworkMarker"]={parent="Instance",members={["Received"]="e:RBXScriptSignal"}}
C.types["NetworkPeer"]={parent="Instance",members={}}
C.types["NetworkReplicator"]={parent="Instance",members={["GetPlayer"]="m:Instance"}}
C.types["NetworkServer"]={parent="NetworkPeer",members={["EncryptStringForPlayerId"]="m:string"}}
C.types["NetworkSettings"]={parent="Instance",members={["HttpProxyEnabled"]="p:boolean",["HttpProxyURL"]="p:string",["IncomingReplicationLag"]="p:number",["PrintJoinSizeBreakdown"]="p:boolean",["PrintPhysicsErrors"]="p:boolean",["PrintStreamInstanceQuota"]="p:boolean",["RandomizeJoinInstanceOrder"]="p:boolean",["RenderStreamedRegions"]="p:boolean",["ShowActiveAnimationAsset"]="p:boolean"}}
C.types["NoCollisionConstraint"]={parent="Instance",members={["Enabled"]="p:boolean",["Part0"]="p:BasePart",["Part1"]="p:BasePart"}}
C.types["Noise"]={parent="Instance",members={}}
C.types["NonReplicatedCSGDictionaryService"]={parent="FlyweightService",members={}}
C.types["NotificationService"]={parent="Instance",members={["Roblox17sConnectionChanged"]="e:RBXScriptSignal",["Roblox17sEventReceived"]="e:RBXScriptSignal"}}
C.types["NumberPose"]={parent="PoseBase",members={["Value"]="p:number"}}
C.types["NumberRange"]={parent=nil,members={["Max"]="p:number",["Min"]="p:number"}}
C.types["NumberSequence"]={parent=nil,members={["Keypoints"]="p:?"}}
C.types["NumberSequenceKeypoint"]={parent=nil,members={["Envelope"]="p:number",["Time"]="p:number",["Value"]="p:number"}}
C.types["NumberValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:number"}}
C.types["Object"]={parent=nil,members={["Changed"]="e:RBXScriptSignal",["ClassName"]="p:string",["GetPropertyChangedSignal"]="m:?",["IsA"]="m:boolean",["isA"]="m:boolean"}}
C.types["ObjectValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Instance"}}
C.types["OmniRecommendationsService"]={parent="Instance",members={}}
C.types["OpenCloudApiV1"]={parent="Instance",members={["CreateModel"]="m:OpenCloudModel",["CreateUserNotificationAsync"]="m:OpenCloudModel"}}
C.types["OpenCloudService"]={parent="Instance",members={["GetApiV1"]="m:OpenCloudApiV1",["InvokeAsync"]="m:?"}}
C.types["OperationGraph"]={parent="Instance",members={}}
C.types["OrderedDataStore"]={parent="GlobalDataStore",members={["GetAsync"]="m:?",["GetSortedAsync"]="m:DataStorePages",["RemoveAsync"]="m:?",["SetAsync"]="m:string",["UpdateAsync"]="m:?"}}
C.types["OutfitPages"]={parent="Pages",members={}}
C.types["OutputLink"]={parent="Object",members={}}
C.types["OverlapParams"]={parent=nil,members={["AddToFilter"]="m:nil",["BruteForceAllSlow"]="p:boolean",["CollisionGroup"]="p:string",["ExcludeInstances"]="p:?",["FilterDescendantsInstances"]="p:?",["FilterType"]="p:EnumRaycastFilterType",["IncludeInstances"]="p:?",["MaxParts"]="p:number",["RespectCanCollide"]="p:boolean",["Tolerance"]="p:number"}}
C.types["PVAdornment"]={parent="GuiBase3d",members={["Adornee"]="p:PVInstance"}}
C.types["PVInstance"]={parent="Instance",members={["GetPivot"]="m:CFrame",["PivotTo"]="m:nil"}}
C.types["PackageLink"]={parent="Instance",members={["DefaultName"]="p:string",["PackageContent"]="p:Content",["PackageId"]="p:ContentId",["SerializedDefaultAttributes"]="p:BinaryString",["VersionNumber"]="p:number"}}
C.types["PackageService"]={parent="Instance",members={}}
C.types["PackageUIService"]={parent="Instance",members={}}
C.types["Packages"]={parent="Instance",members={}}
C.types["Pages"]={parent="Instance",members={["AdvanceToNextPageAsync"]="m:nil",["GetCurrentPage"]="m:?",["IsFinished"]="p:boolean"}}
C.types["Pants"]={parent="Clothing",members={["PantsTemplate"]="p:ContentId",["PantsTemplateContent"]="p:Content"}}
C.types["ParabolaAdornment"]={parent="PVAdornment",members={}}
C.types["Part"]={parent="FormFactorPart",members={["Shape"]="p:EnumPartType"}}
C.types["PartAdornment"]={parent="GuiBase3d",members={["Adornee"]="p:BasePart"}}
C.types["PartOperation"]={parent="TriangleMeshPart",members={["RenderFidelity"]="p:EnumRenderFidelity",["SmoothingAngle"]="p:number",["SubstituteGeometry"]="m:nil",["TriangleCount"]="p:number",["UsePartColor"]="p:boolean"}}
C.types["PartOperationAsset"]={parent="Instance",members={}}
C.types["ParticipantHandle"]={parent="Object",members={["Click"]="m:string",["InputText"]="m:string",["InvokePluginCommand"]="m:string",["Launch"]="m:string",["Screenshot"]="m:string",["Scroll"]="m:string",["Shutdown"]="m:string"}}
C.types["ParticleEmitter"]={parent="Instance",members={["Acceleration"]="p:Vector3",["AlphaErosion"]="p:NumberSequence",["BaseWarpStrength"]="p:NumberSequence",["Brightness"]="p:number",["Clear"]="m:nil",["Color"]="p:ColorSequence",["DetailContent"]="p:Content",["DetailEnabled"]="p:boolean",["DetailRotSpeed"]="p:NumberRange",["DetailRotation"]="p:NumberRange",["DetailScrollSpeedX"]="p:NumberSequence",["DetailScrollSpeedY"]="p:NumberSequence",["DetailSize"]="p:NumberSequence",["DetailSquash"]="p:NumberSequence",["DetailWarpStrength"]="p:NumberSequence",["Drag"]="p:number",["EmissionDirection"]="p:EnumNormalId",["Emit"]="m:nil",["Enabled"]="p:boolean",["FlipbookBlendFrames"]="p:boolean",["FlipbookFramerate"]="p:NumberRange",["FlipbookIncompatible"]="p:string",["FlipbookLayout"]="p:EnumParticleFlipbookLayout",["FlipbookMode"]="p:EnumParticleFlipbookMode",["FlipbookSizeX"]="p:number",["FlipbookSizeY"]="p:number",["FlipbookStartRandom"]="p:boolean",["Lifetime"]="p:NumberRange",["LightEmission"]="p:number",["LightInfluence"]="p:number",["LocalTransparencyModifier"]="p:number",["LockedToPart"]="p:boolean",["OnClearRequested"]="e:RBXScriptSignal",["OnEmitRequested"]="e:RBXScriptSignal",["Orientation"]="p:EnumParticleOrientation",["Rate"]="p:number",["RotSpeed"]="p:NumberRange",["Rotation"]="p:NumberRange",["Shape"]="p:EnumParticleEmitterShape",["ShapeInOut"]="p:EnumParticleEmitterShapeInOut",["ShapePartial"]="p:number",["ShapeStyle"]="p:EnumParticleEmitterShapeStyle",["Size"]="p:NumberSequence",["Speed"]="p:NumberRange",["SpreadAngle"]="p:Vector2",["Squash"]="p:NumberSequence",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["TimeScale"]="p:number",["Transparency"]="p:NumberSequence",["VelocityInheritance"]="p:number",["WarpContent"]="p:Content",["WarpEnabled"]="p:boolean",["WarpRotSpeed"]="p:NumberRange",["WarpRotation"]="p:NumberRange",["WarpScrollSpeedX"]="p:NumberSequence",["WarpScrollSpeedY"]="p:NumberSequence",["WarpSize"]="p:NumberSequence",["WarpSquash"]="p:NumberSequence",["WindAffectsDrag"]="p:boolean",["ZOffset"]="p:number"}}
C.types["ParticleEmitter2D"]={parent="Instance",members={["Acceleration"]="p:Vector2",["AlphaErosion"]="p:NumberSequence",["BaseWarpStrength"]="p:NumberSequence",["Blend"]="p:number",["Brightness"]="p:number",["Clear"]="m:nil",["Color"]="p:ColorSequence",["DetailContent"]="p:Content",["DetailEnabled"]="p:boolean",["DetailRotSpeed"]="p:NumberRange",["DetailRotation"]="p:NumberRange",["DetailScrollSpeedX"]="p:NumberSequence",["DetailScrollSpeedY"]="p:NumberSequence",["DetailSize"]="p:NumberSequence",["DetailSquash"]="p:NumberSequence",["DetailWarpStrength"]="p:NumberSequence",["Drag"]="p:number",["EmissionAngle"]="p:number",["EmissionMode"]="p:EnumParticleEmitter2DEmissionMode",["EmissionOffset"]="p:Vector2",["EmissionSpread"]="p:Vector2",["Emit"]="m:nil",["Enabled"]="p:boolean",["FlipbookBlendFrames"]="p:boolean",["FlipbookFramerate"]="p:NumberRange",["FlipbookLayout"]="p:EnumParticleFlipbookLayout",["FlipbookMode"]="p:EnumParticleFlipbookMode",["FlipbookSizeX"]="p:number",["FlipbookSizeY"]="p:number",["FlipbookStartRandom"]="p:boolean",["Lifetime"]="p:NumberRange",["LightInfluence"]="p:number",["LockedToParent"]="p:boolean",["Rate"]="p:number",["RotSpeed"]="p:NumberRange",["Rotation"]="p:NumberRange",["Size"]="p:NumberSequence",["Speed"]="p:NumberRange",["SpreadAngle"]="p:number",["Squash"]="p:NumberSequence",["TextureContent"]="p:Content",["TimeScale"]="p:number",["Transparency"]="p:NumberSequence",["WarpContent"]="p:Content",["WarpEnabled"]="p:boolean",["WarpRotSpeed"]="p:NumberRange",["WarpRotation"]="p:NumberRange",["WarpScrollSpeedX"]="p:NumberSequence",["WarpScrollSpeedY"]="p:NumberSequence",["WarpSize"]="p:NumberSequence",["WarpSquash"]="p:NumberSequence",["ZIndex"]="p:number"}}
C.types["PartyEmulatorService"]={parent="Instance",members={}}
C.types["PatchBundlerFileWatch"]={parent="Instance",members={}}
C.types["PatchMapping"]={parent="Instance",members={["FlattenTree"]="p:boolean",["PatchId"]="p:string",["TargetPath"]="p:string"}}
C.types["Path"]={parent="Instance",members={["Blocked"]="e:RBXScriptSignal",["CheckOcclusionAsync"]="m:number",["ComputeAsync"]="m:nil",["GetPointCoordinates"]="m:?",["GetWaypoints"]="m:?",["Status"]="p:EnumPathStatus",["Unblocked"]="e:RBXScriptSignal"}}
C.types["Path2D"]={parent="GuiBase",members={["Closed"]="p:boolean",["Color3"]="p:Color3",["ControlPointChanged"]="e:RBXScriptSignal",["GetBoundingRect"]="m:Rect",["GetControlPoint"]="m:Path2DControlPoint",["GetControlPoints"]="m:?",["GetLength"]="m:number",["GetMaxControlPoints"]="m:number",["GetPositionOnCurve"]="m:UDim2",["GetPositionOnCurveArcLength"]="m:UDim2",["GetTangentOnCurve"]="m:Vector2",["GetTangentOnCurveArcLength"]="m:Vector2",["InsertControlPoint"]="m:nil",["RemoveControlPoint"]="m:nil",["SetControlPoints"]="m:nil",["Thickness"]="p:number",["UpdateControlPoint"]="m:nil",["Visible"]="p:boolean",["ZIndex"]="p:number"}}
C.types["Path2DControlPoint"]={parent=nil,members={["LeftTangent"]="p:UDim2",["Position"]="p:UDim2",["RightTangent"]="p:UDim2"}}
C.types["Path3D"]={parent="Instance",members={}}
C.types["PathWaypoint"]={parent=nil,members={["Action"]="p:EnumPathWaypointAction",["Label"]="p:string",["Position"]="p:Vector3"}}
C.types["PathfindingLink"]={parent="Instance",members={["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["IsBidirectional"]="p:boolean",["Label"]="p:string"}}
C.types["PathfindingModifier"]={parent="Instance",members={["Label"]="p:string",["PassThrough"]="p:boolean"}}
C.types["PathfindingService"]={parent="Instance",members={["ComputeRawPathAsync"]="m:Path",["ComputeSmoothPathAsync"]="m:Path",["CreatePath"]="m:Path",["FindPathAsync"]="m:Path"}}
C.types["PausedState"]={parent="Instance",members={}}
C.types["PausedStateBreakpoint"]={parent="PausedState",members={}}
C.types["PausedStateException"]={parent="PausedState",members={}}
C.types["PerformanceControlService"]={parent="Instance",members={}}
C.types["PermissionsService"]={parent="Instance",members={}}
C.types["PhysicalProperties"]={parent=nil,members={["AcousticAbsorption"]="p:number",["Density"]="p:number",["Elasticity"]="p:number",["ElasticityWeight"]="p:number",["Friction"]="p:number",["FrictionWeight"]="p:number"}}
C.types["PhysicsActivitySensor"]={parent="SensorBase",members={["Active"]="p:boolean",["Position"]="p:Vector3",["Size"]="p:Vector3"}}
C.types["PhysicsService"]={parent="Instance",members={["CollisionGroupContainsPart"]="m:boolean",["CollisionGroupSetCollidable"]="m:nil",["CollisionGroupsAreCollidable"]="m:boolean",["CreateCollisionGroup"]="m:number",["GetCollisionGroupId"]="m:number",["GetCollisionGroupName"]="m:string",["GetCollisionGroups"]="m:?",["GetMaxCollisionGroups"]="m:number",["GetRegisteredCollisionGroups"]="m:?",["IsCollisionGroupRegistered"]="m:boolean",["RegisterCollisionGroup"]="m:nil",["RemoveCollisionGroup"]="m:nil",["RenameCollisionGroup"]="m:nil",["SetPartCollisionGroup"]="m:nil",["UnregisterCollisionGroup"]="m:nil"}}
C.types["PhysicsSettings"]={parent="Instance",members={}}
C.types["PickedFile"]={parent="Object",members={}}
C.types["PinShortcutService"]={parent="Instance",members={}}
C.types["PitchShiftSoundEffect"]={parent="SoundEffect",members={["Octave"]="p:number"}}
C.types["PlaceAssetIdsService"]={parent="Instance",members={}}
C.types["PlaceSettings"]={parent="Instance",members={["GetActiveRollouts"]="m:?",["GetAnimationClipsMode"]="m:EnumAvatarSettingsAnimationClipsMode",["GetAppearanceMode"]="m:EnumAvatarSettingsAppearanceMode",["GetAvatarType"]="m:EnumGameAvatarType",["GetCustomAccessoryMode"]="m:EnumAvatarSettingsCustomAccessoryMode",["GetCustomBackAccessoryEnabled"]="m:boolean",["GetCustomBackAccessoryId"]="m:number",["GetCustomBodyTypeScale"]="m:NumberRange",["GetCustomClassicPantsAccessoryEnabled"]="m:boolean",["GetCustomClassicPantsAccessoryId"]="m:number",["GetCustomClassicShirtsAccessoryEnabled"]="m:boolean",["GetCustomClassicShirtsAccessoryId"]="m:number",["GetCustomClassicTShirtsAccessoryEnabled"]="m:boolean",["GetCustomClassicTShirtsAccessoryId"]="m:number",["GetCustomClimbAnimationEnabled"]="m:boolean",["GetCustomClimbAnimationId"]="m:number",["GetCustomClothingMode"]="m:EnumAvatarSettingsCustomClothingMode",["GetCustomDressSkirtAccessoryEnabled"]="m:boolean",["GetCustomDressSkirtAccessoryId"]="m:number",["GetCustomEyebrowEnabled"]="m:boolean",["GetCustomEyebrowId"]="m:number",["GetCustomEyelashEnabled"]="m:boolean",["GetCustomEyelashId"]="m:number",["GetCustomFaceAccessoryEnabled"]="m:boolean",["GetCustomFaceAccessoryId"]="m:number",["GetCustomFaceEnabled"]="m:boolean",["GetCustomFaceId"]="m:number",["GetCustomFallAnimationEnabled"]="m:boolean",["GetCustomFallAnimationId"]="m:number",["GetCustomFrontAccessoryEnabled"]="m:boolean",["GetCustomFrontAccessoryId"]="m:number",["GetCustomHairAccessoryEnabled"]="m:boolean",["GetCustomHairAccessoryId"]="m:number",["GetCustomHeadAccessoryEnabled"]="m:boolean",["GetCustomHeadAccessoryId"]="m:number",["GetCustomHeadEnabled"]="m:boolean",["GetCustomHeadId"]="m:number",["GetCustomHeadScale"]="m:NumberRange",["GetCustomHeight"]="m:NumberRange",["GetCustomHeightScale"]="m:NumberRange",["GetCustomIdleAlt1AnimationEnabled"]="m:boolean",["GetCustomIdleAlt1AnimationId"]="m:number",["GetCustomIdleAnimationEnabled"]="m:boolean",["GetCustomIdleAnimationId"]="m:number",["GetCustomJacketAccessoryEnabled"]="m:boolean",["GetCustomJacketAccessoryId"]="m:number",["GetCustomJumpAnimationEnabled"]="m:boolean",["GetCustomJumpAnimationId"]="m:number",["GetCustomLeftArmEnabled"]="m:boolean",["GetCustomLeftArmId"]="m:number",["GetCustomLeftLegEnabled"]="m:boolean",["GetCustomLeftLegId"]="m:number",["GetCustomLeftShoesAccessoryEnabled"]="m:boolean",["GetCustomLeftShoesAccessoryId"]="m:number",["GetCustomMoodEnabled"]="m:boolean",["GetCustomMoodId"]="m:number",["GetCustomNeckAccessoryEnabled"]="m:boolean",["GetCustomNeckAccessoryId"]="m:number",["GetCustomPantsAccessoryEnabled"]="m:boolean",["GetCustomPantsAccessoryId"]="m:number",["GetCustomProportionsScale"]="m:NumberRange",["GetCustomRightArmEnabled"]="m:boolean",["GetCustomRightArmId"]="m:number",["GetCustomRightLegEnabled"]="m:boolean",["GetCustomRightLegId"]="m:number",["GetCustomRightShoesAccessoryEnabled"]="m:boolean",["GetCustomRightShoesAccessoryId"]="m:number",["GetCustomRunAnimationEnabled"]="m:boolean",["GetCustomRunAnimationId"]="m:number",["GetCustomShirtAccessoryEnabled"]="m:boolean",["GetCustomShirtAccessoryId"]="m:number",["GetCustomShortsAccessoryEnabled"]="m:boolean",["GetCustomShortsAccessoryId"]="m:number",["GetCustomShoulderAccessoryEnabled"]="m:boolean",["GetCustomShoulderAccessoryId"]="m:number",["GetCustomSweaterAccessoryEnabled"]="m:boolean",["GetCustomSweaterAccessoryId"]="m:number",["GetCustomSwimAnimationEnabled"]="m:boolean",["GetCustomSwimAnimationId"]="m:number",["GetCustomSwimIdleAnimationEnabled"]="m:boolean",["GetCustomSwimIdleAnimationId"]="m:number",["GetCustomTShirtAccessoryEnabled"]="m:boolean",["GetCustomTShirtAccessoryId"]="m:number",["GetCustomTorsoEnabled"]="m:boolean",["GetCustomTorsoId"]="m:number",["GetCustomWaistAccessoryEnabled"]="m:boolean",["GetCustomWaistAccessoryId"]="m:number",["GetCustomWalkAnimationEnabled"]="m:boolean",["GetCustomWalkAnimationId"]="m:number",["GetCustomWidthScale"]="m:NumberRange",["GetHitAndTouchDetectionMode"]="m:EnumAvatarSettingsHitAndTouchDetectionMode",["GetRolloutState"]="m:any",["PublishToExperience"]="m:nil",["SetAnimationClipsMode"]="m:nil",["SetAppearanceMode"]="m:nil",["SetAvatarType"]="m:nil",["SetCustomAccessoryMode"]="m:nil",["SetCustomBackAccessoryEnabled"]="m:nil",["SetCustomBackAccessoryId"]="m:nil",["SetCustomBodyTypeScale"]="m:nil",["SetCustomClassicPantsAccessoryEnabled"]="m:nil",["SetCustomClassicPantsAccessoryId"]="m:nil",["SetCustomClassicShirtsAccessoryEnabled"]="m:nil",["SetCustomClassicShirtsAccessoryId"]="m:nil",["SetCustomClassicTShirtsAccessoryEnabled"]="m:nil",["SetCustomClassicTShirtsAccessoryId"]="m:nil",["SetCustomClimbAnimationEnabled"]="m:nil",["SetCustomClimbAnimationId"]="m:nil",["SetCustomClothingMode"]="m:nil",["SetCustomDressSkirtAccessoryEnabled"]="m:nil",["SetCustomDressSkirtAccessoryId"]="m:nil",["SetCustomEyebrowEnabled"]="m:nil",["SetCustomEyebrowId"]="m:nil",["SetCustomEyelashEnabled"]="m:nil",["SetCustomEyelashId"]="m:nil",["SetCustomFaceAccessoryEnabled"]="m:nil",["SetCustomFaceAccessoryId"]="m:nil",["SetCustomFaceEnabled"]="m:nil",["SetCustomFaceId"]="m:nil",["SetCustomFallAnimationEnabled"]="m:nil",["SetCustomFallAnimationId"]="m:nil",["SetCustomFrontAccessoryEnabled"]="m:nil",["SetCustomFrontAccessoryId"]="m:nil",["SetCustomHairAccessoryEnabled"]="m:nil",["SetCustomHairAccessoryId"]="m:nil",["SetCustomHeadAccessoryEnabled"]="m:nil",["SetCustomHeadAccessoryId"]="m:nil",["SetCustomHeadEnabled"]="m:nil",["SetCustomHeadId"]="m:nil",["SetCustomHeadScale"]="m:nil",["SetCustomHeight"]="m:nil",["SetCustomHeightScale"]="m:nil",["SetCustomIdleAlt1AnimationEnabled"]="m:nil",["SetCustomIdleAlt1AnimationId"]="m:nil",["SetCustomIdleAnimationEnabled"]="m:nil",["SetCustomIdleAnimationId"]="m:nil",["SetCustomJacketAccessoryEnabled"]="m:nil",["SetCustomJacketAccessoryId"]="m:nil",["SetCustomJumpAnimationEnabled"]="m:nil",["SetCustomJumpAnimationId"]="m:nil",["SetCustomLeftArmEnabled"]="m:nil",["SetCustomLeftArmId"]="m:nil",["SetCustomLeftLegEnabled"]="m:nil",["SetCustomLeftLegId"]="m:nil",["SetCustomLeftShoesAccessoryEnabled"]="m:nil",["SetCustomLeftShoesAccessoryId"]="m:nil",["SetCustomMoodEnabled"]="m:nil",["SetCustomMoodId"]="m:nil",["SetCustomNeckAccessoryEnabled"]="m:nil",["SetCustomNeckAccessoryId"]="m:nil",["SetCustomPantsAccessoryEnabled"]="m:nil",["SetCustomPantsAccessoryId"]="m:nil",["SetCustomProportionsScale"]="m:nil",["SetCustomRightArmEnabled"]="m:nil",["SetCustomRightArmId"]="m:nil",["SetCustomRightLegEnabled"]="m:nil",["SetCustomRightLegId"]="m:nil",["SetCustomRightShoesAccessoryEnabled"]="m:nil",["SetCustomRightShoesAccessoryId"]="m:nil",["SetCustomRunAnimationEnabled"]="m:nil",["SetCustomRunAnimationId"]="m:nil",["SetCustomShirtAccessoryEnabled"]="m:nil",["SetCustomShirtAccessoryId"]="m:nil",["SetCustomShortsAccessoryEnabled"]="m:nil",["SetCustomShortsAccessoryId"]="m:nil",["SetCustomShoulderAccessoryEnabled"]="m:nil",["SetCustomShoulderAccessoryId"]="m:nil",["SetCustomSweaterAccessoryEnabled"]="m:nil",["SetCustomSweaterAccessoryId"]="m:nil",["SetCustomSwimAnimationEnabled"]="m:nil",["SetCustomSwimAnimationId"]="m:nil",["SetCustomSwimIdleAnimationEnabled"]="m:nil",["SetCustomSwimIdleAnimationId"]="m:nil",["SetCustomTShirtAccessoryEnabled"]="m:nil",["SetCustomTShirtAccessoryId"]="m:nil",["SetCustomTorsoEnabled"]="m:nil",["SetCustomTorsoId"]="m:nil",["SetCustomWaistAccessoryEnabled"]="m:nil",["SetCustomWaistAccessoryId"]="m:nil",["SetCustomWalkAnimationEnabled"]="m:nil",["SetCustomWalkAnimationId"]="m:nil",["SetCustomWidthScale"]="m:nil",["SetHitAndTouchDetectionMode"]="m:nil",["SetRolloutState"]="m:nil"}}
C.types["PlaceStatsService"]={parent="Instance",members={}}
C.types["PlacesService"]={parent="Instance",members={}}
C.types["Plane"]={parent="PlaneConstraint",members={}}
C.types["PlaneConstraint"]={parent="Constraint",members={}}
C.types["Platform"]={parent="Part",members={["RemoteCreateMotor6D"]="e:RBXScriptSignal",["RemoteDestroyMotor6D"]="e:RBXScriptSignal"}}
C.types["PlatformCloudStorageService"]={parent="Instance",members={}}
C.types["PlatformFriendsService"]={parent="Instance",members={}}
C.types["PlatformLibraries"]={parent="Instance",members={}}
C.types["Player"]={parent="Instance",members={["AccountAge"]="p:number",["AddReplicationFocus"]="m:nil",["AgeChecked"]="p:EnumAgeCheckStatus",["AutoJumpEnabled"]="p:boolean",["CameraMaxZoomDistance"]="p:number",["CameraMinZoomDistance"]="p:number",["CameraMode"]="p:EnumCameraMode",["CanLoadCharacterAppearance"]="p:boolean",["Character"]="p:Model",["CharacterAdded"]="e:RBXScriptSignal",["CharacterAppearanceId"]="p:number",["CharacterAppearanceLoaded"]="e:RBXScriptSignal",["CharacterRemoving"]="e:RBXScriptSignal",["Chatted"]="e:RBXScriptSignal",["ClearCachedAvatarAppearance"]="m:nil",["ClearCharacterAppearance"]="m:nil",["DevCameraOcclusionMode"]="p:EnumDevCameraOcclusionMode",["DevComputerCameraMode"]="p:EnumDevComputerCameraMovementMode",["DevComputerMovementMode"]="p:EnumDevComputerMovementMode",["DevEnableMouseLock"]="p:boolean",["DevTouchCameraMode"]="p:EnumDevTouchCameraMovementMode",["DevTouchMovementMode"]="p:EnumDevTouchMovementMode",["DeviceTrustLevel"]="p:EnumPlayerDeviceTrustLevel",["DisplayName"]="p:string",["DistanceFromCharacter"]="m:number",["EmotesLoaded"]="e:RBXScriptSignal",["FollowUserId"]="p:number",["FrustumStreaming"]="p:EnumFrustumStreamingMode",["GameplayPaused"]="p:boolean",["GetCameraState"]="m:?",["GetFriendsInServerAsync"]="m:?",["GetFriendsInUniverseAsync"]="m:?",["GetFriendsOnline"]="m:?",["GetFriendsOnlineAsync"]="m:?",["GetFriendsWhoPlayedAsync"]="m:?",["GetJoinData"]="m:?",["GetMouse"]="m:Mouse",["GetNetworkPing"]="m:number",["GetRankInGroup"]="m:number",["GetRankInGroupAsync"]="m:number",["GetRoleInGroup"]="m:string",["GetRoleInGroupAsync"]="m:string",["HasAppearanceLoaded"]="m:boolean",["HasRobloxSubscription"]="p:boolean",["HasVerifiedBadge"]="p:boolean",["HealthDisplayDistance"]="p:number",["Idled"]="e:RBXScriptSignal",["IsBestFriendsWith"]="m:boolean",["IsFriendsWith"]="m:boolean",["IsFriendsWithAsync"]="m:boolean",["IsInGroup"]="m:boolean",["IsInGroupAsync"]="m:boolean",["IsVerified"]="m:boolean",["Kick"]="m:nil",["LoadBoolean"]="m:boolean",["LoadCharacter"]="m:nil",["LoadCharacterAppearance"]="m:nil",["LoadCharacterAsync"]="m:nil",["LoadCharacterWithAvatarRulesAsync"]="m:nil",["LoadCharacterWithHumanoidDescription"]="m:nil",["LoadCharacterWithHumanoidDescriptionAsync"]="m:nil",["LoadInstance"]="m:Instance",["LoadNumber"]="m:number",["LoadString"]="m:string",["LocaleId"]="p:string",["MembershipType"]="p:EnumMembershipType",["Move"]="m:nil",["NameDisplayDistance"]="p:number",["Neutral"]="p:boolean",["OnTeleport"]="e:RBXScriptSignal",["PartyId"]="p:string",["Presence"]="p:EnumPlayerPresence",["PromptAgeCheck"]="m:nil",["RemoveReplicationFocus"]="m:nil",["ReplicationFocus"]="p:Instance",["RequestStreamAroundAsync"]="m:nil",["RespawnLocation"]="p:SpawnLocation",["SaveBoolean"]="m:nil",["SaveInstance"]="m:nil",["SaveNumber"]="m:nil",["SaveString"]="m:nil",["Team"]="p:Team",["TeamColor"]="p:BrickColor",["User"]="p:User",["UserId"]="p:number",["WaitForDataReady"]="m:boolean",["isFriendsWith"]="m:boolean",["loadBoolean"]="m:boolean",["loadInstance"]="m:Instance",["loadNumber"]="m:number",["loadString"]="m:string",["saveBoolean"]="m:nil",["saveInstance"]="m:nil",["saveNumber"]="m:nil",["saveString"]="m:nil",["waitForDataReady"]="m:boolean"}}
C.types["PlayerData"]={parent="Instance",members={}}
C.types["PlayerDataService"]={parent="Instance",members={}}
C.types["PlayerEmulatorService"]={parent="Instance",members={}}
C.types["PlayerGui"]={parent="BasePlayerGui",members={["CurrentScreenOrientation"]="p:EnumScreenOrientation",["GetTopbarTransparency"]="m:number",["ScreenOrientation"]="p:EnumScreenOrientation",["SelectionImageObject"]="p:GuiObject",["SetTopbarTransparency"]="m:nil"}}
C.types["PlayerHydrationService"]={parent="Instance",members={}}
C.types["PlayerListConfiguration"]={parent="BaseCoreGuiConfiguration",members={["Open"]="p:boolean"}}
C.types["PlayerMouse"]={parent="Mouse",members={}}
C.types["PlayerScripts"]={parent="Instance",members={["ClearComputerCameraMovementModes"]="m:nil",["ClearComputerMovementModes"]="m:nil",["ClearTouchCameraMovementModes"]="m:nil",["ClearTouchMovementModes"]="m:nil",["RegisterComputerCameraMovementMode"]="m:nil",["RegisterComputerMovementMode"]="m:nil",["RegisterTouchCameraMovementMode"]="m:nil",["RegisterTouchMovementMode"]="m:nil"}}
C.types["PlayerViewService"]={parent="Instance",members={["GetDeviceCameraCFrame"]="m:CFrame"}}
C.types["Players"]={parent="Instance",members={["BanAsync"]="m:nil",["BanningEnabled"]="p:boolean",["BubbleChat"]="p:boolean",["CharacterAutoLoads"]="p:boolean",["ClassicChat"]="p:boolean",["CreateHumanoidModelFromDescription"]="m:Model",["CreateHumanoidModelFromDescriptionAsync"]="m:Model",["CreateHumanoidModelFromUserId"]="m:Model",["CreateHumanoidModelFromUserIdAsync"]="m:Model",["GetBanHistoryAsync"]="m:BanHistoryPages",["GetCharacterAppearanceAsync"]="m:Model",["GetCharacterAppearanceInfoAsync"]="m:?",["GetFriendsAsync"]="m:FriendPages",["GetHumanoidDescriptionFromOutfitId"]="m:HumanoidDescription",["GetHumanoidDescriptionFromOutfitIdAsync"]="m:HumanoidDescription",["GetHumanoidDescriptionFromUserId"]="m:HumanoidDescription",["GetHumanoidDescriptionFromUserIdAsync"]="m:HumanoidDescription",["GetNameFromUserIdAsync"]="m:string",["GetPlayerByUserId"]="m:Player",["GetPlayerFromCharacter"]="m:Player",["GetPlayers"]="m:?",["GetProfileConfigurationFromUserIdAsync"]="m:?",["GetUserIdFromNameAsync"]="m:number",["GetUserThumbnailAsync"]="m:?",["LocalPlayer"]="p:Player",["MaxPlayers"]="p:number",["PlayerAdded"]="e:RBXScriptSignal",["PlayerChatted"]="e:RBXScriptSignal",["PlayerMembershipChanged"]="e:RBXScriptSignal",["PlayerRemoving"]="e:RBXScriptSignal",["PreferredPlayers"]="p:number",["RespawnTime"]="p:number",["UnbanAsync"]="m:nil",["UseStrafingAnimations"]="p:boolean",["UserSubscriptionStatusChanged"]="e:RBXScriptSignal",["getPlayers"]="m:?",["playerFromCharacter"]="m:Player",["players"]="m:?"}}
C.types["Plugin"]={parent="Instance",members={["CollisionEnabled"]="p:boolean",["GridSize"]="p:number",["OpenScript"]="m:nil"}}
C.types["PluginAction"]={parent="Instance",members={["ActionId"]="p:string",["AllowBinding"]="p:boolean",["StatusTip"]="p:string",["Text"]="p:string"}}
C.types["PluginCapabilities"]={parent="Instance",members={}}
C.types["PluginConnection"]={parent="Object",members={}}
C.types["PluginConnectionService"]={parent="Instance",members={}}
C.types["PluginDebugService"]={parent="Instance",members={}}
C.types["PluginDragEvent"]={parent="Instance",members={["Data"]="p:string",["MimeType"]="p:string",["Position"]="p:Vector2",["Sender"]="p:string"}}
C.types["PluginGui"]={parent="LayerCollector",members={["BindToClose"]="m:nil",["Title"]="p:string"}}
C.types["PluginGuiService"]={parent="Instance",members={}}
C.types["PluginManagementService"]={parent="Instance",members={}}
C.types["PluginManager"]={parent="Instance",members={}}
C.types["PluginManagerInterface"]={parent="Instance",members={}}
C.types["PluginMenu"]={parent="Instance",members={["Icon"]="p:string",["Title"]="p:string"}}
C.types["PluginMouse"]={parent="Mouse",members={}}
C.types["PluginPolicyService"]={parent="Instance",members={}}
C.types["PluginToolbar"]={parent="Instance",members={["CreateButton"]="m:PluginToolbarButton"}}
C.types["PluginToolbarButton"]={parent="Instance",members={["ClickableWhenViewportHidden"]="p:boolean",["Enabled"]="p:boolean",["Icon"]="p:ContentId"}}
C.types["PointLight"]={parent="Light",members={["Range"]="p:number"}}
C.types["PointsService"]={parent="Instance",members={["AwardPoints"]="m:?",["GetAwardablePoints"]="m:number",["GetGamePointBalance"]="m:number",["GetPointBalance"]="m:number",["PointsAwarded"]="e:RBXScriptSignal"}}
C.types["PolicyService"]={parent="Instance",members={["CanViewBrandProjectAsync"]="m:boolean",["GetPolicyInfoForPlayerAsync"]="m:?"}}
C.types["PopLatencyService"]={parent="Instance",members={}}
C.types["Pose"]={parent="PoseBase",members={["AddSubPose"]="m:nil",["CFrame"]="p:CFrame",["GetSubPoses"]="m:?",["RemoveSubPose"]="m:nil"}}
C.types["PoseBase"]={parent="Instance",members={["EasingDirection"]="p:EnumPoseEasingDirection",["EasingStyle"]="p:EnumPoseEasingStyle",["Weight"]="p:number"}}
C.types["PostEffect"]={parent="Instance",members={["Enabled"]="p:boolean"}}
C.types["Preloaded"]={parent="Instance",members={}}
C.types["PrismaticConstraint"]={parent="SlidingBallConstraint",members={}}
C.types["ProceduralBehaviorSchedulerService"]={parent="Instance",members={}}
C.types["ProceduralModel"]={parent="Model",members={["ForceGeneration"]="m:boolean",["GenerationError"]="p:string",["Generator"]="p:ModuleScript",["Size"]="p:Vector3",["WaitForGenerationAsync"]="m:boolean"}}
C.types["ProcessInstancePhysicsService"]={parent="Instance",members={}}
C.types["ProjectService"]={parent="Instance",members={}}
C.types["ProximityPrompt"]={parent="Instance",members={["ActionText"]="p:string",["AutoLocalize"]="p:boolean",["ClickablePrompt"]="p:boolean",["CollisionGroup"]="p:string",["Enabled"]="p:boolean",["Exclusivity"]="p:EnumProximityPromptExclusivity",["GamepadKeyCode"]="p:EnumKeyCode",["HoldDuration"]="p:number",["IndicatorHidden"]="e:RBXScriptSignal",["IndicatorShown"]="e:RBXScriptSignal",["InputHoldBegin"]="m:nil",["InputHoldEnd"]="m:nil",["KeyboardKeyCode"]="p:EnumKeyCode",["MaxActivationDistance"]="p:number",["MaxIndicatorDistance"]="p:number",["ObjectText"]="p:string",["PromptButtonHoldBegan"]="e:RBXScriptSignal",["PromptButtonHoldEnded"]="e:RBXScriptSignal",["PromptHidden"]="e:RBXScriptSignal",["PromptShown"]="e:RBXScriptSignal",["RequiresLineOfSight"]="p:boolean",["RootLocalizationTable"]="p:LocalizationTable",["Style"]="p:EnumProximityPromptStyle",["TriggerEnded"]="e:RBXScriptSignal",["Triggered"]="e:RBXScriptSignal",["UIOffset"]="p:Vector2"}}
C.types["ProximityPromptService"]={parent="Instance",members={["Enabled"]="p:boolean",["IndicatorHidden"]="e:RBXScriptSignal",["IndicatorShown"]="e:RBXScriptSignal",["MaxIndicatorsVisible"]="p:number",["MaxPromptsVisible"]="p:number",["PromptButtonHoldBegan"]="e:RBXScriptSignal",["PromptButtonHoldEnded"]="e:RBXScriptSignal",["PromptHidden"]="e:RBXScriptSignal",["PromptShown"]="e:RBXScriptSignal",["PromptTriggerEnded"]="e:RBXScriptSignal",["PromptTriggered"]="e:RBXScriptSignal"}}
C.types["PublishService"]={parent="Instance",members={}}
C.types["PyramidHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Height"]="p:number",["Shading"]="p:EnumAdornShading",["Sides"]="p:number",["Size"]="p:number"}}
C.types["QWidgetPluginGui"]={parent="PluginGui",members={}}
C.types["QueueMessage"]={parent="Instance",members={["GetValue"]="m:any",["Id"]="p:string",["Key"]="p:string",["PublishedAt"]="p:number"}}
C.types["QueueService"]={parent="Instance",members={["GetStandardQueue"]="m:StandardQueue"}}
C.types["RBXScriptConnection"]={parent=nil,members={["Connected"]="p:boolean",["Disconnect"]="m:nil",["disconnect"]="m:nil"}}
C.types["RTAnimationTracker"]={parent="Instance",members={["Active"]="p:boolean",["EnableFallbackAudioInput"]="p:boolean",["SessionName"]="p:string",["TrackerError"]="e:RBXScriptSignal",["TrackerMode"]="p:EnumTrackerMode",["TrackerPrompt"]="e:RBXScriptSignal",["TrackerType"]="p:EnumTrackerType"}}
C.types["Random"]={parent=nil,members={["Clone"]="m:Random",["NextInteger"]="m:number",["NextNumber"]="m:number",["NextUnitVector"]="m:Vector3",["Shuffle"]="m:?"}}
C.types["Ray"]={parent=nil,members={["ClosestPoint"]="m:Vector3",["Direction"]="p:Vector3",["Distance"]="m:number",["Origin"]="p:Vector3",["Unit"]="p:Ray"}}
C.types["RayValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Ray"}}
C.types["RaycastParams"]={parent=nil,members={["AddToFilter"]="m:nil",["BruteForceAllSlow"]="p:boolean",["CollisionGroup"]="p:string",["ExcludeInstances"]="p:?",["FilterDescendantsInstances"]="p:?",["FilterType"]="p:EnumRaycastFilterType",["IgnoreWater"]="p:boolean",["IncludeInstances"]="p:?",["RespectCanCollide"]="p:boolean"}}
C.types["RbxAnalyticsService"]={parent="Instance",members={}}
C.types["RealtimeMedia"]={parent="Instance",members={["AudioInputActive"]="p:boolean",["AudioInputRequested"]="e:RBXScriptSignal",["ConnectAsync"]="m:boolean",["Disconnect"]="m:nil",["Disconnected"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["IsConnected"]="p:boolean",["IsConnectionWeak"]="p:boolean",["OnMessage"]="e:RBXScriptSignal",["SendMessage"]="m:boolean",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["RecommendationPages"]={parent="Pages",members={}}
C.types["RecommendationService"]={parent="Instance",members={["GenerateItemListAsync"]="m:RecommendationPages",["GetRecommendationItemAsync"]="m:RecommendationItem",["LogActionEvent"]="m:nil",["LogImpressionEvent"]="m:nil",["LogPreferenceEvent"]="m:nil",["RegisterItemAsync"]="m:RegisterRecommendationItemResponse",["RemoveItemAsync"]="m:nil",["UpdateItemAsync"]="m:nil"}}
C.types["Rect"]={parent=nil,members={["Height"]="p:number",["Max"]="p:Vector2",["Min"]="p:Vector2",["Width"]="p:number"}}
C.types["ReflectionMetadata"]={parent="Instance",members={}}
C.types["ReflectionMetadataCallbacks"]={parent="Instance",members={}}
C.types["ReflectionMetadataClass"]={parent="ReflectionMetadataItem",members={["ExplorerImageIndex"]="p:number",["ExplorerOrder"]="p:number",["Insertable"]="p:boolean",["PreferredParent"]="p:string"}}
C.types["ReflectionMetadataClasses"]={parent="Instance",members={}}
C.types["ReflectionMetadataEnum"]={parent="ReflectionMetadataItem",members={}}
C.types["ReflectionMetadataEnumItem"]={parent="ReflectionMetadataItem",members={}}
C.types["ReflectionMetadataEnums"]={parent="Instance",members={}}
C.types["ReflectionMetadataEvents"]={parent="Instance",members={}}
C.types["ReflectionMetadataFunctions"]={parent="Instance",members={}}
C.types["ReflectionMetadataItem"]={parent="Instance",members={["Browsable"]="p:boolean",["ClassCategory"]="p:string",["ClientOnly"]="p:boolean",["Constraint"]="p:string",["Deprecated"]="p:boolean",["EditingDisabled"]="p:boolean",["EditorType"]="p:string",["FFlag"]="p:string",["IsBackend"]="p:boolean",["PropertyOrder"]="p:number",["ScriptContext"]="p:string",["ServerOnly"]="p:boolean",["SliderScaling"]="p:string",["UIMaximum"]="p:number",["UIMinimum"]="p:number",["UINumTicks"]="p:number"}}
C.types["ReflectionMetadataMember"]={parent="ReflectionMetadataItem",members={}}
C.types["ReflectionMetadataProperties"]={parent="Instance",members={}}
C.types["ReflectionMetadataYieldFunctions"]={parent="Instance",members={}}
C.types["ReflectionService"]={parent="Instance",members={["GetClass"]="m:ReflectedClassOrNil",["GetClasses"]="m:ReflectedClasses",["GetEventsOfClass"]="m:?",["GetMethodsOfClass"]="m:?",["GetPropertiesOfClass"]="m:ReflectedProperties"}}
C.types["Region3"]={parent=nil,members={["CFrame"]="p:CFrame",["ExpandToGrid"]="m:Region3",["Size"]="p:Vector3"}}
C.types["Region3int16"]={parent=nil,members={["Max"]="p:Vector3int16",["Min"]="p:Vector3int16"}}
C.types["RelativeGui"]={parent="GuiObject",members={}}
C.types["RemoteCommandService"]={parent="Instance",members={["GetExecutingPlayer"]="m:Player",["GetReceivedUpdateSignal"]="m:RBXScriptSignal",["GetStoppingSignal"]="m:RBXScriptSignal",["SendUpdate"]="m:nil"}}
C.types["RemoteCursorService"]={parent="Instance",members={}}
C.types["RemoteDebuggerServer"]={parent="Instance",members={}}
C.types["RemoteEvent"]={parent="BaseRemoteEvent",members={["FireAllClients"]="m:?",["FireClient"]="m:?",["FireServer"]="m:?",["OnClientEvent"]="e:RBXScriptSignal",["OnServerEvent"]="e:RBXScriptSignal"}}
C.types["RemoteFunction"]={parent="Instance",members={["InvokeClient"]="m:?",["InvokeServer"]="m:?",["OnClientInvoke"]="p:?",["OnServerInvoke"]="p:?",["RemoteOnInvokeClient"]="e:RBXScriptSignal",["RemoteOnInvokeError"]="e:RBXScriptSignal",["RemoteOnInvokeServer"]="e:RBXScriptSignal",["RemoteOnInvokeSuccess"]="e:RBXScriptSignal"}}
C.types["RenderSettings"]={parent="Instance",members={}}
C.types["RenderingTest"]={parent="Instance",members={["CFrame"]="p:CFrame",["ComparisonDiffThreshold"]="p:number",["ComparisonMethod"]="p:EnumRenderingTestComparisonMethod",["ComparisonPsnrThreshold"]="p:number",["Description"]="p:string",["FieldOfView"]="p:number",["Orientation"]="p:Vector3",["PerfTest"]="p:boolean",["Position"]="p:Vector3",["QualityAuto"]="p:boolean",["QualityLevel"]="p:number",["RenderdocTriggerCapture"]="m:nil",["RenderingTestFrameCount"]="p:number",["ShouldSkip"]="p:boolean",["TestFramesCountdownAboutToStart"]="e:RBXScriptSignal",["Ticket"]="p:string",["Timeout"]="p:number"}}
C.types["ReplicatedFirst"]={parent="Instance",members={["RemoveDefaultLoadingScreen"]="m:nil"}}
C.types["ReplicatedStorage"]={parent="Instance",members={}}
C.types["RequestOrchestratorService"]={parent="Instance",members={}}
C.types["ReverbSoundEffect"]={parent="SoundEffect",members={["DecayTime"]="p:number",["Density"]="p:number",["Diffusion"]="p:number",["DryLevel"]="p:number",["WetLevel"]="p:number"}}
C.types["RibbonNotificationService"]={parent="Instance",members={}}
C.types["RigidConstraint"]={parent="Constraint",members={}}
C.types["RobloxPluginGuiService"]={parent="Instance",members={}}
C.types["RobloxReplicatedStorage"]={parent="Instance",members={}}
C.types["RobloxSerializableInstance"]={parent="Instance",members={}}
C.types["RobloxServerStorage"]={parent="Instance",members={}}
C.types["RocketPropulsion"]={parent="BodyMover",members={["Abort"]="m:nil",["CartoonFactor"]="p:number",["Fire"]="m:nil",["MaxSpeed"]="p:number",["MaxThrust"]="p:number",["MaxTorque"]="p:Vector3",["ReachedTarget"]="e:RBXScriptSignal",["Target"]="p:BasePart",["TargetOffset"]="p:Vector3",["TargetRadius"]="p:number",["ThrustD"]="p:number",["ThrustP"]="p:number",["TurnD"]="p:number",["TurnP"]="p:number",["fire"]="m:nil"}}
C.types["RodConstraint"]={parent="Constraint",members={["CurrentDistance"]="p:number",["Length"]="p:number",["LimitAngle0"]="p:number",["LimitAngle1"]="p:number",["LimitsEnabled"]="p:boolean",["Thickness"]="p:number"}}
C.types["RolloutValidation"]={parent="Instance",members={}}
C.types["RolloutValidationService"]={parent="Instance",members={}}
C.types["RomarkRbxAnalyticsService"]={parent="Instance",members={}}
C.types["RomarkService"]={parent="Instance",members={["EndRemoteRomarkTest"]="m:nil"}}
C.types["RootImportData"]={parent="BaseImportData",members={["AddModelToInventory"]="p:boolean",["Anchored"]="p:boolean",["AnimationIdForRestPose"]="p:number",["ExistingPackageId"]="p:string",["FileDimensions"]="p:Vector3",["ImportAsModelAsset"]="p:boolean",["ImportAsPackage"]="p:boolean",["InsertInWorkspace"]="p:boolean",["InsertWithScenePosition"]="p:boolean",["InvertNegativeFaces"]="p:boolean",["KeepZeroInfluenceBones"]="p:boolean",["MergeMeshes"]="p:boolean",["PhysicalConstraintType"]="p:EnumPhysicalConstraintType",["PolygonCount"]="p:number",["PreferredUploadId"]="p:number",["RestPose"]="p:EnumRestPose",["RigScale"]="p:EnumRigScale",["RigType"]="p:EnumRigType",["RigVisualization"]="p:boolean",["ScaleFactor"]="p:number",["ScaleUnit"]="p:EnumMeshScaleUnit",["UseSceneOriginAsPivot"]="p:boolean",["UsesCages"]="p:boolean",["VersionedAssetId"]="p:number",["WorldForward"]="p:EnumNormalId",["WorldUp"]="p:EnumNormalId"}}
C.types["RopeConstraint"]={parent="Constraint",members={["CurrentDistance"]="p:number",["Length"]="p:number",["Restitution"]="p:number",["Thickness"]="p:number",["WinchEnabled"]="p:boolean",["WinchForce"]="p:number",["WinchResponsiveness"]="p:number",["WinchSpeed"]="p:number",["WinchTarget"]="p:number"}}
C.types["Rotate"]={parent="JointInstance",members={}}
C.types["RotateP"]={parent="DynamicRotate",members={}}
C.types["RotateV"]={parent="DynamicRotate",members={}}
C.types["RotationCurve"]={parent="Instance",members={["GetKeyAtIndex"]="m:RotationCurveKey",["GetKeyIndicesAtTime"]="m:?",["GetKeys"]="m:?",["GetValueAtTime"]="m:CFrame",["InsertKey"]="m:?",["Length"]="p:number",["RemoveKeyAtIndex"]="m:number",["SetKeys"]="m:number"}}
C.types["RotationCurveKey"]={parent=nil,members={["Interpolation"]="p:EnumKeyInterpolationMode",["LeftTangent"]="p:number",["RightTangent"]="p:number",["Time"]="p:number",["Value"]="p:CFrame"}}
C.types["RtMessagingService"]={parent="Instance",members={}}
C.types["RunService"]={parent="Instance",members={["BindToAnimation"]="m:RBXScriptConnection",["BindToAnimationParallel"]="m:RBXScriptConnection",["BindToRenderStep"]="m:?",["BindToSimulation"]="m:RBXScriptConnection",["BindToSimulationParallel"]="m:RBXScriptConnection",["FrameNumber"]="p:number",["GetPredictionStatus"]="m:EnumPredictionStatus",["Heartbeat"]="e:RBXScriptSignal",["IsClient"]="m:boolean",["IsEdit"]="m:boolean",["IsResimulating"]="m:boolean",["IsRunMode"]="m:boolean",["IsRunning"]="m:boolean",["IsServer"]="m:boolean",["IsStudio"]="m:boolean",["Misprediction"]="e:RBXScriptSignal",["PostSimulation"]="e:RBXScriptSignal",["PreAnimation"]="e:RBXScriptSignal",["PreRender"]="e:RBXScriptSignal",["PreSimulation"]="e:RBXScriptSignal",["RenderStepped"]="e:RBXScriptSignal",["Rollback"]="e:RBXScriptSignal",["RunState"]="p:EnumRunState",["SetPredictionMode"]="m:nil",["Stepped"]="e:RBXScriptSignal",["UnbindFromRenderStep"]="m:nil"}}
C.types["RunningAverageItemDouble"]={parent="StatsItem",members={}}
C.types["RunningAverageItemInt"]={parent="StatsItem",members={}}
C.types["RunningAverageTimeIntervalItem"]={parent="StatsItem",members={}}
C.types["RuntimeContentService"]={parent="Instance",members={["RuntimeContentFail"]="e:RBXScriptSignal",["RuntimeContentQuery"]="e:RBXScriptSignal",["RuntimeContentShare"]="e:RBXScriptSignal"}}
C.types["RuntimeScriptService"]={parent="Instance",members={}}
C.types["SafetyService"]={parent="Instance",members={}}
C.types["SceneAnalysisService"]={parent="Instance",members={["GetAnimationMemoryAsync"]="m:?",["GetAudioMemoryAsync"]="m:?",["GetCollisionGeometryMemoryAsync"]="m:?",["GetInstanceCompositionAsync"]="m:?",["GetScriptMemoryAsync"]="m:?",["GetTriangleCompositionAsync"]="m:?",["GetUnparentedInstancesAsync"]="m:?"}}
C.types["SceneSnapshot"]={parent="Object",members={}}
C.types["ScreenGui"]={parent="LayerCollector",members={["ClipToDeviceSafeArea"]="p:boolean",["DisplayOrder"]="p:number",["IgnoreGuiInset"]="p:boolean",["SafeAreaCompatibility"]="p:EnumSafeAreaCompatibility",["ScreenInsets"]="p:EnumScreenInsets"}}
C.types["ScreenshotCapture"]={parent="Capture",members={}}
C.types["ScreenshotHud"]={parent="Instance",members={["CameraButtonIcon"]="p:ContentId",["CameraButtonIconContent"]="p:Content",["CameraButtonPosition"]="p:UDim2",["CloseButtonPosition"]="p:UDim2",["CloseWhenScreenshotTaken"]="p:boolean",["HideCoreGuiForCaptures"]="p:boolean",["HidePlayerGuiForCaptures"]="p:boolean",["Visible"]="p:boolean"}}
C.types["Script"]={parent="BaseScript",members={["Source"]="p:ProtectedString"}}
C.types["ScriptBuilder"]={parent="Instance",members={}}
C.types["ScriptChangeService"]={parent="Instance",members={}}
C.types["ScriptCloneWatcher"]={parent="Instance",members={}}
C.types["ScriptCloneWatcherHelper"]={parent="Instance",members={}}
C.types["ScriptCommitService"]={parent="Instance",members={}}
C.types["ScriptContext"]={parent="Instance",members={["EnableCoverage"]="m:nil",["Error"]="e:RBXScriptSignal",["GetCoverageStats"]="m:?"}}
C.types["ScriptDebugger"]={parent="Instance",members={["AddWatch"]="m:Instance",["BreakpointAdded"]="e:RBXScriptSignal",["BreakpointRemoved"]="e:RBXScriptSignal",["CurrentLine"]="p:number",["EncounteredBreak"]="e:RBXScriptSignal",["GetBreakpoints"]="m:?",["GetGlobals"]="m:?",["GetLocals"]="m:?",["GetStack"]="m:?",["GetUpvalues"]="m:?",["GetWatchValue"]="m:any",["GetWatches"]="m:?",["IsDebugging"]="p:boolean",["IsPaused"]="p:boolean",["Resuming"]="e:RBXScriptSignal",["Script"]="p:Instance",["SetBreakpoint"]="m:Instance",["SetGlobal"]="m:nil",["SetLocal"]="m:nil",["SetUpvalue"]="m:nil",["WatchAdded"]="e:RBXScriptSignal",["WatchRemoved"]="e:RBXScriptSignal"}}
C.types["ScriptDebuggerService"]={parent="Instance",members={}}
C.types["ScriptDiagnosticsService"]={parent="Instance",members={}}
C.types["ScriptDocument"]={parent="Instance",members={}}
C.types["ScriptEditorService"]={parent="Instance",members={}}
C.types["ScriptProfilerService"]={parent="Instance",members={}}
C.types["ScriptRegistrationService"]={parent="Instance",members={}}
C.types["ScriptRuntime"]={parent="Instance",members={}}
C.types["ScriptScannerService"]={parent="Instance",members={}}
C.types["ScriptService"]={parent="Instance",members={["ResolveModulePath"]="m:Instance"}}
C.types["ScrollingFrame"]={parent="GuiObject",members={["AbsoluteCanvasSize"]="p:Vector2",["AbsoluteWindowSize"]="p:Vector2",["AutomaticCanvasSize"]="p:EnumAutomaticSize",["BottomImage"]="p:ContentId",["BottomImageContent"]="p:Content",["CanvasPosition"]="p:Vector2",["CanvasSize"]="p:UDim2",["ElasticBehavior"]="p:EnumElasticBehavior",["GetScrollVelocity"]="m:Vector2",["HorizontalScrollBarInset"]="p:EnumScrollBarInset",["MidImage"]="p:ContentId",["MidImageContent"]="p:Content",["ResetScrollVelocity"]="m:nil",["ScrollBarImageColor3"]="p:Color3",["ScrollBarImageTransparency"]="p:number",["ScrollBarThickness"]="p:number",["ScrollingDirection"]="p:EnumScrollingDirection",["ScrollingEnabled"]="p:boolean",["TopImage"]="p:ContentId",["TopImageContent"]="p:Content",["VerticalScrollBarInset"]="p:EnumScrollBarInset",["VerticalScrollBarPosition"]="p:EnumVerticalScrollBarPosition"}}
C.types["Seat"]={parent="Part",members={["Disabled"]="p:boolean",["Occupant"]="p:Humanoid",["RemoteCreateSeatWeld"]="e:RBXScriptSignal",["RemoteDestroySeatWeld"]="e:RBXScriptSignal",["Sit"]="m:nil"}}
C.types["Secret"]={parent=nil,members={["AddPrefix"]="m:Secret",["AddSuffix"]="m:Secret"}}
C.types["SecurityCapabilities"]={parent=nil,members={["Add"]="m:SecurityCapabilities",["Contains"]="m:SecurityCapabilities",["Remove"]="m:SecurityCapabilities"}}
C.types["Selection"]={parent="Instance",members={["SelectionChanged"]="e:RBXScriptSignal",["SelectionThickness"]="p:number"}}
C.types["SelectionBox"]={parent="InstanceAdornment",members={["LineThickness"]="p:number",["SurfaceColor3"]="p:Color3",["SurfaceTransparency"]="p:number"}}
C.types["SelectionHighlightManager"]={parent="Instance",members={}}
C.types["SelectionLasso"]={parent="GuiBase3d",members={["Humanoid"]="p:Humanoid"}}
C.types["SelectionPartLasso"]={parent="SelectionLasso",members={["Part"]="p:BasePart"}}
C.types["SelectionPointLasso"]={parent="SelectionLasso",members={["Point"]="p:Vector3"}}
C.types["SelectionSphere"]={parent="PVAdornment",members={["SurfaceColor3"]="p:Color3",["SurfaceTransparency"]="p:number"}}
C.types["SelfViewConfiguration"]={parent="BaseCoreGuiConfiguration",members={["Open"]="p:boolean"}}
C.types["SensorBase"]={parent="Instance",members={["OnSensorOutputChanged"]="e:RBXScriptSignal",["Sense"]="m:nil",["UpdateType"]="p:EnumSensorUpdateType"}}
C.types["SerializationService"]={parent="Instance",members={["DeserializeInstancesAsync"]="m:?",["DeserializeValue"]="m:any",["SerializeInstancesAsync"]="m:buffer",["SerializeValue"]="m:buffer"}}
C.types["ServerReplicator"]={parent="NetworkReplicator",members={}}
C.types["ServerScriptService"]={parent="Instance",members={}}
C.types["ServerStorage"]={parent="Instance",members={}}
C.types["ServiceProvider"]={parent="Instance",members={["Close"]="e:RBXScriptSignal",["FindService"]="m:Instance",["GetService"]="m:Instance",["ServiceAdded"]="e:RBXScriptSignal",["ServiceRemoving"]="e:RBXScriptSignal",["getService"]="m:Instance",["service"]="m:Instance"}}
C.types["ServiceVisibilityService"]={parent="Instance",members={}}
C.types["SessionCheckService"]={parent="Instance",members={}}
C.types["SessionService"]={parent="Instance",members={}}
C.types["SessionStorage"]={parent="Instance",members={}}
C.types["SharedTable"]={parent=nil,members={}}
C.types["SharedTableRegistry"]={parent="Instance",members={["GetSharedTable"]="m:SharedTable",["SetSharedTable"]="m:nil"}}
C.types["Shirt"]={parent="Clothing",members={["ShirtTemplate"]="p:ContentId",["ShirtTemplateContent"]="p:Content"}}
C.types["ShirtGraphic"]={parent="CharacterAppearance",members={["Color3"]="p:Color3",["Graphic"]="p:ContentId",["TextureContent"]="p:Content"}}
C.types["SkateboardController"]={parent="Controller",members={["AxisChanged"]="e:RBXScriptSignal",["Steer"]="p:number",["Throttle"]="p:number"}}
C.types["SkateboardPlatform"]={parent="Part",members={["ApplySpecificImpulse"]="m:nil",["Controller"]="p:SkateboardController",["ControllingHumanoid"]="p:Humanoid",["Equipped"]="e:RBXScriptSignal",["MoveStateChanged"]="e:RBXScriptSignal",["RemoteCreateMotor6D"]="e:RBXScriptSignal",["RemoteDestroyMotor6D"]="e:RBXScriptSignal",["Steer"]="p:number",["StickyWheels"]="p:boolean",["Throttle"]="p:number",["Unequipped"]="e:RBXScriptSignal"}}
C.types["Skin"]={parent="CharacterAppearance",members={["SkinColor"]="p:BrickColor"}}
C.types["Sky"]={parent="Instance",members={["CelestialBodiesShown"]="p:boolean",["MoonAngularSize"]="p:number",["MoonTextureContent"]="p:Content",["MoonTextureId"]="p:ContentId",["SkyboxBackContent"]="p:Content",["SkyboxBk"]="p:ContentId",["SkyboxDn"]="p:ContentId",["SkyboxDownContent"]="p:Content",["SkyboxFrontContent"]="p:Content",["SkyboxFt"]="p:ContentId",["SkyboxLeftContent"]="p:Content",["SkyboxLf"]="p:ContentId",["SkyboxOrientation"]="p:Vector3",["SkyboxRightContent"]="p:Content",["SkyboxRt"]="p:ContentId",["SkyboxUp"]="p:ContentId",["SkyboxUpContent"]="p:Content",["StarCount"]="p:number",["SunAngularSize"]="p:number",["SunTextureContent"]="p:Content",["SunTextureId"]="p:ContentId"}}
C.types["SlidingBallConstraint"]={parent="Constraint",members={["ActuatorType"]="p:EnumActuatorType",["CurrentPosition"]="p:number",["LimitsEnabled"]="p:boolean",["LinearResponsiveness"]="p:number",["LowerLimit"]="p:number",["MotorMaxAcceleration"]="p:number",["MotorMaxForce"]="p:number",["Restitution"]="p:number",["ServoMaxForce"]="p:number",["Size"]="p:number",["Speed"]="p:number",["TargetPosition"]="p:number",["UpperLimit"]="p:number",["Velocity"]="p:number"}}
C.types["SlimAnimationDataEntity"]={parent="Instance",members={}}
C.types["SlimAnimationReplicationService"]={parent="Instance",members={}}
C.types["SlimContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["SlimDebugSettings"]={parent="Instance",members={}}
C.types["SlimReplicationService"]={parent="Instance",members={}}
C.types["SlimService"]={parent="Instance",members={}}
C.types["Smoke"]={parent="Instance",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["LocalTransparencyModifier"]="p:number",["Opacity"]="p:number",["RiseVelocity"]="p:number",["Size"]="p:number",["TimeScale"]="p:number"}}
C.types["SmoothVoxelsUpgraderService"]={parent="Instance",members={}}
C.types["Snap"]={parent="JointInstance",members={}}
C.types["SocialService"]={parent="Instance",members={["CanSendCallInviteAsync"]="m:boolean",["CanSendGameInviteAsync"]="m:boolean",["GameInvitePromptClosed"]="e:RBXScriptSignal",["GetEventRsvpStatusAsync"]="m:EnumRsvpStatus",["GetExperienceEventAsync"]="m:?",["GetPartyAsync"]="m:?",["GetPlayersByPartyId"]="m:?",["GetUpcomingExperienceEventsAsync"]="m:?",["HideSelfView"]="m:nil",["PromptFeedbackSubmissionAsync"]="m:nil",["PromptGameInvite"]="m:nil",["PromptLinkSharing"]="m:?",["PromptLinkSharingAsync"]="m:?",["PromptPhoneBook"]="m:nil",["PromptRateExperienceAsync"]="m:EnumExperienceRatingResult",["PromptRsvpToEventAsync"]="m:EnumRsvpStatus",["ShareSheetClosed"]="e:RBXScriptSignal",["ShowSelfView"]="m:nil"}}
C.types["SolidModelContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["Sound"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AudioContent"]="p:Content",["DidLoop"]="e:RBXScriptSignal",["Ended"]="e:RBXScriptSignal",["IsLoaded"]="p:boolean",["IsPaused"]="p:boolean",["IsPlaying"]="p:boolean",["Loaded"]="e:RBXScriptSignal",["LoopRegion"]="p:NumberRange",["Looped"]="p:boolean",["Pause"]="m:nil",["Paused"]="e:RBXScriptSignal",["Play"]="m:nil",["PlayOnRemove"]="p:boolean",["PlaybackLoudness"]="p:number",["PlaybackRegion"]="p:NumberRange",["PlaybackRegionsEnabled"]="p:boolean",["PlaybackSpeed"]="p:number",["Played"]="e:RBXScriptSignal",["Playing"]="p:boolean",["Resume"]="m:nil",["Resumed"]="e:RBXScriptSignal",["RollOffMaxDistance"]="p:number",["RollOffMinDistance"]="p:number",["RollOffMode"]="p:EnumRollOffMode",["SoundGroup"]="p:SoundGroup",["SoundId"]="p:ContentId",["Stop"]="m:nil",["Stopped"]="e:RBXScriptSignal",["TimeLength"]="p:number",["TimePosition"]="p:number",["Volume"]="p:number",["pause"]="m:nil",["play"]="m:nil",["stop"]="m:nil"}}
C.types["SoundEffect"]={parent="Instance",members={["Enabled"]="p:boolean",["Priority"]="p:number"}}
C.types["SoundGroup"]={parent="Instance",members={["Volume"]="p:number"}}
C.types["SoundService"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AmbientReverb"]="p:EnumReverbType",["CharacterSoundsUseNewApi"]="p:EnumRolloutState",["DefaultListenerLocation"]="p:EnumListenerLocation",["DiffractionEnabled"]="p:boolean",["DistanceFactor"]="p:number",["DopplerScale"]="p:number",["GetInputDevice"]="m:?",["GetListener"]="m:?",["GetMixerTime"]="m:number",["ListenerCFrame"]="p:CFrame",["ListenerObject"]="p:Instance",["ListenerType"]="p:EnumListenerType",["OcclusionEnabled"]="p:boolean",["PlayLocalSound"]="m:nil",["RespectFilteringEnabled"]="p:boolean",["ReverbEnabled"]="p:boolean",["RolloffScale"]="p:number",["SetInputDevice"]="m:nil",["SetListener"]="m:nil"}}
C.types["SoundShimService"]={parent="Instance",members={}}
C.types["Sparkles"]={parent="Instance",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["LocalTransparencyModifier"]="p:number",["SparkleColor"]="p:Color3",["TimeScale"]="p:number"}}
C.types["SpawnLocation"]={parent="Part",members={["AllowTeamChangeOnTouch"]="p:boolean",["Duration"]="p:number",["Enabled"]="p:boolean",["Neutral"]="p:boolean",["TeamColor"]="p:BrickColor"}}
C.types["SpawnerService"]={parent="Instance",members={}}
C.types["SpecialMesh"]={parent="FileMesh",members={["MeshType"]="p:EnumMeshType"}}
C.types["SphereHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Radius"]="p:number",["Shading"]="p:EnumAdornShading"}}
C.types["SpotLight"]={parent="Light",members={["Angle"]="p:number",["Face"]="p:EnumNormalId",["Range"]="p:number"}}
C.types["SpringConstraint"]={parent="Constraint",members={["Coils"]="p:number",["CurrentLength"]="p:number",["Damping"]="p:number",["FreeLength"]="p:number",["LimitsEnabled"]="p:boolean",["MaxForce"]="p:number",["MaxLength"]="p:number",["MinLength"]="p:number",["Radius"]="p:number",["Stiffness"]="p:number",["Thickness"]="p:number"}}
C.types["StackFrame"]={parent="Instance",members={}}
C.types["StandalonePluginScripts"]={parent="Instance",members={}}
C.types["StandardPages"]={parent="Pages",members={}}
C.types["StandardQueue"]={parent="Instance",members={["BatchCommitAsync"]="m:nil",["PublishAsync"]="m:nil",["SubscribeAsync"]="m:RBXScriptConnection"}}
C.types["StartPageService"]={parent="Instance",members={}}
C.types["StarterCharacterScripts"]={parent="StarterPlayerScripts",members={}}
C.types["StarterGear"]={parent="Instance",members={["Loaded"]="p:boolean"}}
C.types["StarterGui"]={parent="BasePlayerGui",members={["GetCore"]="m:any",["GetCoreGuiEnabled"]="m:boolean",["InteractionMode"]="p:EnumUIInteractionMode",["ScreenOrientation"]="p:EnumScreenOrientation",["SetCore"]="m:nil",["SetCoreGuiEnabled"]="m:nil",["ShowDevelopmentGui"]="p:boolean"}}
C.types["StarterPack"]={parent="Instance",members={}}
C.types["StarterPlayer"]={parent="Instance",members={["AllowCustomAnimations"]="p:boolean",["AutoJumpEnabled"]="p:boolean",["CameraMaxZoomDistance"]="p:number",["CameraMinZoomDistance"]="p:number",["CameraMode"]="p:EnumCameraMode",["CharacterBreakJointsOnDeath"]="p:boolean",["CharacterJumpHeight"]="p:number",["CharacterJumpPower"]="p:number",["CharacterMaxSlopeAngle"]="p:number",["CharacterUseJumpPower"]="p:boolean",["CharacterWalkSpeed"]="p:number",["ClassicDeath"]="p:boolean",["CreateDefaultPlayerModule"]="p:boolean",["DevCameraOcclusionMode"]="p:EnumDevCameraOcclusionMode",["DevComputerCameraMovementMode"]="p:EnumDevComputerCameraMovementMode",["DevComputerMovementMode"]="p:EnumDevComputerMovementMode",["DevTouchCameraMovementMode"]="p:EnumDevTouchCameraMovementMode",["DevTouchMovementMode"]="p:EnumDevTouchMovementMode",["EnableMouseLockOption"]="p:boolean",["GetLoadCharacterLayeredClothing"]="m:EnumLoadCharacterLayeredClothing",["HealthDisplayDistance"]="p:number",["LoadCharacterAppearance"]="p:boolean",["LuaCharacterController"]="p:EnumCharacterControlMode",["NameDisplayDistance"]="p:number",["PlaceAvatarRules"]="p:Instance",["SetLoadCharacterLayeredClothing"]="m:nil",["UserEmotesEnabled"]="p:boolean"}}
C.types["StarterPlayerScripts"]={parent="Instance",members={}}
C.types["StartupMessageService"]={parent="Instance",members={}}
C.types["StateMachineDefinition"]={parent="Instance",members={}}
C.types["StateMachineTransitionDefinition"]={parent="Instance",members={["From"]="p:Instance",["Priority"]="p:number",["To"]="p:Instance",["TransitionId"]="p:string"}}
C.types["Stats"]={parent="Instance",members={["ContactsCount"]="p:number",["DataReceiveKbps"]="p:number",["DataSendKbps"]="p:number",["FrameTime"]="p:number",["GetHarmonyQualityLevel"]="m:number",["GetMemoryCategoryNames"]="m:?",["GetMemoryUsageMbAllCategories"]="m:?",["GetMemoryUsageMbAllCategoriesFiltered"]="m:?",["GetMemoryUsageMbFiltered"]="m:number",["GetMemoryUsageMbForTag"]="m:number",["GetTotalMemoryUsageMb"]="m:number",["HeartbeatTime"]="p:number",["InstanceCount"]="p:number",["MemoryTrackingEnabled"]="p:boolean",["MovingPrimitivesCount"]="p:number",["PhysicsReceiveKbps"]="p:number",["PhysicsSendKbps"]="p:number",["PhysicsStepTime"]="p:number",["PrimitivesCount"]="p:number",["RenderCPUFrameTime"]="p:number",["RenderGPUFrameTime"]="p:number",["ResetHarmonyMemoryTarget"]="m:nil",["SceneDrawcallCount"]="p:number",["SceneTriangleCount"]="p:number",["SetHarmonyMemoryTarget"]="m:nil",["ShadowsDrawcallCount"]="p:number",["ShadowsTriangleCount"]="p:number",["UI2DDrawcallCount"]="p:number",["UI2DTriangleCount"]="p:number",["UI3DDrawcallCount"]="p:number",["UI3DTriangleCount"]="p:number"}}
C.types["StatsItem"]={parent="Instance",members={}}
C.types["Status"]={parent="Model",members={}}
C.types["StopWatchReporter"]={parent="Instance",members={}}
C.types["StringValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:string"}}
C.types["Studio"]={parent="Instance",members={["LocalAssetsFolder"]="p:QDir",["Theme"]="p:StudioTheme"}}
C.types["StudioActionOverride"]={parent="Object",members={}}
C.types["StudioAssetService"]={parent="Instance",members={}}
C.types["StudioAttachment"]={parent="Instance",members={["AutoHideParent"]="p:boolean",["IsArrowVisible"]="p:boolean",["Offset"]="p:Vector2",["SourceAnchorPoint"]="p:Vector2",["TargetAnchorPoint"]="p:Vector2"}}
C.types["StudioCallout"]={parent="Instance",members={}}
C.types["StudioCameraService"]={parent="Instance",members={}}
C.types["StudioCaptureService"]={parent="Instance",members={}}
C.types["StudioData"]={parent="Instance",members={}}
C.types["StudioDeviceEmulatorService"]={parent="Instance",members={}}
C.types["StudioDeviceSimulatorService"]={parent="Instance",members={["GetSimulatorStateAsync"]="m:?",["SetSimulatorControlAsync"]="m:nil"}}
C.types["StudioObjectBase"]={parent="Instance",members={}}
C.types["StudioPublishService"]={parent="Instance",members={}}
C.types["StudioScreenshotCapture"]={parent="Instance",members={}}
C.types["StudioScriptDebugEventListener"]={parent="Instance",members={}}
C.types["StudioSdkService"]={parent="Instance",members={}}
C.types["StudioService"]={parent="Instance",members={["ActiveScript"]="p:Instance",["DraggerSolveConstraints"]="p:boolean",["GizmoRaycast"]="m:?",["GridSize"]="p:number",["RotateIncrement"]="p:number",["ShowConstraintDetails"]="p:boolean",["StudioLocaleId"]="p:string",["UseLocalSpace"]="p:boolean"}}
C.types["StudioTestService"]={parent="Instance",members={["AddPlayers"]="m:nil",["CanLeaveTest"]="m:boolean",["EndTest"]="m:nil",["GetTestArgs"]="m:any",["LeaveTest"]="m:nil"}}
C.types["StudioTheme"]={parent="Instance",members={}}
C.types["StudioUserService"]={parent="Instance",members={}}
C.types["StudioWidget"]={parent="StudioObjectBase",members={}}
C.types["StudioWidgetsService"]={parent="Instance",members={}}
C.types["StyleBase"]={parent="Instance",members={["GetStyleRules"]="m:?",["InsertStyleRule"]="m:nil",["SetStyleRules"]="m:nil",["StyleRulesChanged"]="e:RBXScriptSignal"}}
C.types["StyleDerive"]={parent="Instance",members={["Priority"]="p:number",["StyleSheet"]="p:StyleSheet"}}
C.types["StyleLink"]={parent="Instance",members={["StyleSheet"]="p:StyleSheet"}}
C.types["StyleQuery"]={parent="Instance",members={["GetCondition"]="m:any",["GetConditions"]="m:?",["IsActive"]="p:boolean",["SetCondition"]="m:nil",["SetConditions"]="m:nil"}}
C.types["StyleRule"]={parent="StyleBase",members={["GetDefaultPropertyTransition"]="m:any",["GetProperties"]="m:?",["GetProperty"]="m:any",["GetPropertyTransitions"]="m:?",["Priority"]="p:number",["Selector"]="p:string",["SelectorError"]="p:string",["SetDefaultPropertyTransition"]="m:nil",["SetProperties"]="m:nil",["SetProperty"]="m:nil",["SetPropertyTransition"]="m:nil",["SetPropertyTransitions"]="m:nil"}}
C.types["StyleSheet"]={parent="StyleBase",members={["GetDerives"]="m:?",["SetDerives"]="m:nil"}}
C.types["StylingService"]={parent="Instance",members={}}
C.types["SunRaysEffect"]={parent="PostEffect",members={["Intensity"]="p:number",["Spread"]="p:number"}}
C.types["SurfaceAppearance"]={parent="Instance",members={["AlphaMode"]="p:EnumAlphaMode",["Color"]="p:Color3",["ColorMapContent"]="p:Content",["EmissiveMaskContent"]="p:Content",["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["MetalnessMapContent"]="p:Content",["NormalMapContent"]="p:Content",["ResampleMode"]="p:EnumResamplerMode",["RoughnessMapContent"]="p:Content",["SurfaceSlot"]="p:number"}}
C.types["SurfaceGui"]={parent="SurfaceGuiBase",members={["AlwaysOnTop"]="p:boolean",["Brightness"]="p:number",["CanvasSize"]="p:Vector2",["ClipsDescendants"]="p:boolean",["LightInfluence"]="p:number",["MaxDistance"]="p:number",["PixelsPerStud"]="p:number",["SizingMode"]="p:EnumSurfaceGuiSizingMode",["ToolPunchThroughDistance"]="p:number",["ZOffset"]="p:number"}}
C.types["SurfaceGuiBase"]={parent="LayerCollector",members={["Active"]="p:boolean",["Adornee"]="p:Instance",["Face"]="p:EnumNormalId"}}
C.types["SurfaceLight"]={parent="Light",members={["Angle"]="p:number",["Face"]="p:EnumNormalId",["Range"]="p:number"}}
C.types["SurfaceSelection"]={parent="PartAdornment",members={["TargetSurface"]="p:EnumNormalId"}}
C.types["SwimController"]={parent="ControllerBase",members={["AccelerationTime"]="p:number",["PitchMaxTorque"]="p:number",["PitchSpeedFactor"]="p:number",["RollMaxTorque"]="p:number",["RollSpeedFactor"]="p:number"}}
C.types["SyncScriptBuilder"]={parent="ScriptBuilder",members={["CompileTarget"]="p:EnumCompileTarget",["CoverageInfo"]="p:boolean",["DebugInfo"]="p:boolean",["PackAsSource"]="p:boolean"}}
C.types["SystemThemeService"]={parent="Instance",members={}}
C.types["TaskScheduler"]={parent="Instance",members={["SchedulerDutyCycle"]="p:number",["SchedulerRate"]="p:number",["ThreadPoolConfig"]="p:EnumThreadPoolConfig",["ThreadPoolSize"]="p:number"}}
C.types["Team"]={parent="Instance",members={["AutoAssignable"]="p:boolean",["GetPlayers"]="m:?",["PlayerAdded"]="e:RBXScriptSignal",["PlayerRemoved"]="e:RBXScriptSignal",["TeamColor"]="p:BrickColor"}}
C.types["TeamCreateData"]={parent="Instance",members={}}
C.types["TeamCreatePublishService"]={parent="Instance",members={}}
C.types["TeamCreateService"]={parent="Instance",members={}}
C.types["Teams"]={parent="Instance",members={["GetTeams"]="m:?",["RebalanceTeams"]="m:nil"}}
C.types["TelemetryService"]={parent="Instance",members={}}
C.types["TeleportAsyncResult"]={parent="Instance",members={["PrivateServerId"]="p:string",["ReservedServerAccessCode"]="p:string"}}
C.types["TeleportOptions"]={parent="Instance",members={["ForcePublicServer"]="p:boolean",["GetTeleportData"]="m:TeleportData",["ReservedServerId"]="p:string",["ServerInstanceId"]="p:string",["SetTeleportData"]="m:?",["VipServerId"]="p:string"}}
C.types["TeleportService"]={parent="Instance",members={["GetArrivingTeleportGui"]="m:ScreenGui",["GetLocalPlayerTeleportData"]="m:TeleportData",["GetPlayerPlaceInstanceAsync"]="m:?",["GetTeleportSetting"]="m:any",["LocalPlayerArrivedFromTeleport"]="e:RBXScriptSignal",["PromptExperienceDetailsAsync"]="m:EnumPromptExperienceDetailsResult",["ReserveServer"]="m:?",["ReserveServerAsync"]="m:?",["SetTeleportGui"]="m:nil",["SetTeleportSetting"]="m:nil",["Teleport"]="m:?",["TeleportAsync"]="m:TeleportAsyncResult",["TeleportInitFailed"]="e:RBXScriptSignal",["TeleportPartyAsync"]="m:string",["TeleportToPlaceInstance"]="m:?",["TeleportToPrivateServer"]="m:nil",["TeleportToSpawnByName"]="m:?"}}
C.types["TemporaryCageMeshProvider"]={parent="Instance",members={}}
C.types["TemporaryScriptService"]={parent="Instance",members={}}
C.types["Terrain"]={parent="BasePart",members={["AutowedgeCell"]="m:boolean",["AutowedgeCells"]="m:nil",["CellCenterToWorld"]="m:Vector3",["CellCornerToWorld"]="m:Vector3",["Clear"]="m:nil",["ClearVoxelsAsync_beta"]="m:nil",["CopyRegion"]="m:TerrainRegion",["CountCells"]="m:number",["Decoration"]="p:boolean",["FillBall"]="m:nil",["FillBlock"]="m:nil",["FillCylinder"]="m:nil",["FillRegion"]="m:nil",["FillWedge"]="m:nil",["GetCell"]="m:?",["GetMaterialColor"]="m:Color3",["GetMaterialSlot"]="m:?",["GetWaterCell"]="m:?",["GrassLength"]="p:number",["IterateVoxelsAsync_beta"]="m:TerrainIterateOperation",["MaxExtents"]="p:Region3int16",["ModifyVoxelsAsync_beta"]="m:TerrainModifyOperation",["PasteRegion"]="m:nil",["ReadVoxelChannels"]="m:?",["ReadVoxels"]="m:?",["ReadVoxelsAsync_beta"]="m:TerrainReadOperation",["ReplaceMaterial"]="m:nil",["ResetMaterialSlot"]="m:nil",["SetCell"]="m:nil",["SetCells"]="m:nil",["SetMaterialColor"]="m:nil",["SetMaterialSlot"]="m:nil",["SetWaterCell"]="m:nil",["WaterColor"]="p:Color3",["WaterReflectance"]="p:number",["WaterTransparency"]="p:number",["WaterWaveSize"]="p:number",["WaterWaveSpeed"]="p:number",["WorldToCell"]="m:Vector3",["WorldToCellPreferEmpty"]="m:Vector3",["WorldToCellPreferSolid"]="m:Vector3",["WriteVoxelChannels"]="m:nil",["WriteVoxels"]="m:nil",["WriteVoxelsAsync_beta"]="m:TerrainWriteOperation"}}
C.types["TerrainDetail"]={parent="Instance",members={["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["Face"]="p:EnumTerrainFace",["MaterialPattern"]="p:EnumMaterialPattern",["StudsPerTile"]="p:number"}}
C.types["TerrainIterateOperation"]={parent="Object",members={["CommitBlock"]="m:RBXScriptSignal",["Ready"]="e:RBXScriptSignal"}}
C.types["TerrainModifyOperation"]={parent="Object",members={["CommitBlock"]="m:RBXScriptSignal",["Ready"]="e:RBXScriptSignal"}}
C.types["TerrainReadOperation"]={parent="Object",members={["Ready"]="e:RBXScriptSignal"}}
C.types["TerrainRegion"]={parent="Instance",members={["SizeInCells"]="p:Vector3"}}
C.types["TerrainWriteOperation"]={parent="Object",members={["CommitBlock"]="m:RBXScriptSignal",["GetBlock"]="m:?"}}
C.types["TestCase"]={parent="Object",members={["Assert"]="m:nil",["AssertLegacy"]="m:nil",["Check"]="m:nil",["EndTest"]="m:nil",["GetTestTags"]="m:?",["Message"]="m:nil",["Require"]="m:nil",["RequireLegacy"]="m:nil",["SuiteName"]="p:string",["TestId"]="p:string",["TestName"]="p:string",["TimeoutSec"]="p:number"}}
C.types["TestCoordinatorService"]={parent="Instance",members={["AwaitAllAsync"]="m:?",["AwaitAnyAsync"]="m:?",["AwaitSignalAsync"]="m:?",["BarrierAsync"]="m:nil",["Participant"]="m:ParticipantHandle",["Signal"]="m:nil"}}
C.types["TestExecutionContext"]={parent="Object",members={["Skip"]="m:nil"}}
C.types["TestFailure"]={parent="Object",members={["GetActual"]="m:any",["GetExpected"]="m:any",["GetSource"]="m:Instance",["Line"]="p:number",["Matcher"]="p:string",["Message"]="p:string",["StackTrace"]="p:string"}}
C.types["TestResult"]={parent="Object",members={["Duration"]="p:number",["FailedChecks"]="p:number",["GetFailures"]="m:?",["GetTestTags"]="m:?",["PassedChecks"]="p:number",["SkipReason"]="p:string",["Status"]="p:EnumTestCaseStatus",["SuiteName"]="p:string",["TestId"]="p:string",["TestName"]="p:string",["UncaughtError"]="p:string"}}
C.types["TestRunResult"]={parent="Object",members={["Duration"]="p:number",["Failed"]="p:number",["GetTests"]="m:?",["Passed"]="p:number",["Skipped"]="p:number",["Status"]="p:EnumTestRunStatus",["Summary"]="p:string",["Total"]="p:number"}}
C.types["TestService"]={parent="Instance",members={["AutoRuns"]="p:boolean",["CaptureScreenshotAsync"]="m:?",["Check"]="m:nil",["Checkpoint"]="m:nil",["Description"]="p:string",["Done"]="m:nil",["Enabled"]="p:boolean",["Error"]="m:nil",["ErrorCount"]="p:number",["ExecuteWithStudioRun"]="p:boolean",["Fail"]="m:nil",["FetchTestControlsAsync"]="m:?",["GetTestControlSchema"]="m:?",["GetTestControls"]="m:?",["IsPhysicsEnvironmentalThrottled"]="p:boolean",["IsSleepAllowed"]="p:boolean",["ListTests"]="m:?",["Message"]="m:nil",["NumberOfPlayers"]="p:number",["RegisterSuite"]="m:TestSuite",["RegisterTest"]="m:TestCase",["RegisterTestLegacy"]="m:TestCase",["RequestValidationAsync"]="m:?",["Require"]="m:nil",["ResetTestControl"]="m:nil",["ResetTestRegistry"]="m:nil",["RunTestsAsync"]="m:TestRunResult",["ScopeTime"]="m:?",["ServerCollectConditionalResult"]="e:RBXScriptSignal",["ServerCollectResult"]="e:RBXScriptSignal",["SetTestControl"]="m:nil",["SignalProfilingCapture"]="m:nil",["SignalProfilingStart"]="m:nil",["SignalProfilingStop"]="m:nil",["SimulateSecondsLag"]="p:number",["StartAudioCaptureAsync"]="m:?",["StartTestSession"]="m:nil",["StartVideoCaptureAsync"]="m:?",["StopAudioCaptureAsync"]="m:?",["StopTestSession"]="m:nil",["StopVideoCaptureAsync"]="m:?",["TakeSnapshot"]="m:nil",["TestCount"]="p:number",["TestRegistryChanged"]="e:RBXScriptSignal",["ThrottlePhysicsToRealtime"]="p:boolean",["Timeout"]="p:number",["Warn"]="m:nil",["WarnCount"]="p:number",["getTestSessionProviderStats"]="m:?",["isFeatureEnabled"]="m:boolean"}}
C.types["TestSuite"]={parent="Object",members={["GetTestTags"]="m:?",["RegisterTest"]="m:TestCase",["SuiteName"]="p:string",["TimeoutSec"]="p:number"}}
C.types["TextBox"]={parent="GuiObject",members={["CaptureFocus"]="m:nil",["ClearTextOnFocus"]="p:boolean",["ContentText"]="p:string",["CursorPosition"]="p:number",["FocusLost"]="e:RBXScriptSignal",["Focused"]="e:RBXScriptSignal",["Font"]="p:EnumFont",["FontFace"]="p:Font",["IsFocused"]="m:boolean",["LineHeight"]="p:number",["MaxVisibleGraphemes"]="p:number",["MultiLine"]="p:boolean",["OpenTypeFeatures"]="p:string",["OpenTypeFeaturesError"]="p:string",["PlaceholderColor3"]="p:Color3",["PlaceholderText"]="p:string",["ReleaseFocus"]="m:nil",["ReturnPressedFromOnScreenKeyboard"]="e:RBXScriptSignal",["RichText"]="p:boolean",["SelectionStart"]="p:number",["ShowNativeInput"]="p:boolean",["Text"]="p:string",["TextBounds"]="p:Vector2",["TextColor3"]="p:Color3",["TextDirection"]="p:EnumTextDirection",["TextEditable"]="p:boolean",["TextFits"]="p:boolean",["TextScaled"]="p:boolean",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["TextTransparency"]="p:number",["TextTruncate"]="p:EnumTextTruncate",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["TextBoxService"]={parent="Instance",members={}}
C.types["TextButton"]={parent="GuiButton",members={["ContentText"]="p:string",["Font"]="p:EnumFont",["FontFace"]="p:Font",["LineHeight"]="p:number",["LocalizedText"]="p:string",["MaxVisibleGraphemes"]="p:number",["OpenTypeFeatures"]="p:string",["OpenTypeFeaturesError"]="p:string",["RichText"]="p:boolean",["Text"]="p:string",["TextBounds"]="p:Vector2",["TextColor3"]="p:Color3",["TextDirection"]="p:EnumTextDirection",["TextFits"]="p:boolean",["TextScaled"]="p:boolean",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["TextTransparency"]="p:number",["TextTruncate"]="p:EnumTextTruncate",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["TextChannel"]={parent="Instance",members={["AddPlayersOnJoin"]="p:boolean",["AddUserAsync"]="m:?",["DirectChatRequester"]="p:Player",["DisplaySystemMessage"]="m:TextChatMessage",["MessageReceived"]="e:RBXScriptSignal",["OnIncomingMessage"]="p:?",["SendAsync"]="m:TextChatMessage",["SetDirectChatRequester"]="m:nil",["ShouldDeliverCallback"]="p:?"}}
C.types["TextChannelWindow"]={parent="GuiObject",members={["FontFace"]="p:Font",["ShowAvatars"]="p:boolean",["Target"]="p:TextChannel",["UseDefaultFont"]="p:boolean"}}
C.types["TextChatCommand"]={parent="Instance",members={["AutocompleteVisible"]="p:boolean",["DeliverMessage"]="p:boolean",["Enabled"]="p:boolean",["MatchMode"]="p:EnumTextChatCommandMatchMode",["PrimaryAlias"]="p:string",["SecondaryAlias"]="p:string",["Triggered"]="e:RBXScriptSignal"}}
C.types["TextChatConfigurations"]={parent="Instance",members={}}
C.types["TextChatMessage"]={parent="Instance",members={["BubbleChatMessageProperties"]="p:BubbleChatMessageProperties",["ChatWindowMessageProperties"]="p:ChatWindowMessageProperties",["MessageId"]="p:string",["Metadata"]="p:string",["PrefixText"]="p:string",["Status"]="p:EnumTextChatMessageStatus",["Text"]="p:string",["TextChannel"]="p:TextChannel",["TextSource"]="p:TextSource",["Timestamp"]="p:DateTime",["Translation"]="p:string"}}
C.types["TextChatMessageProperties"]={parent="Instance",members={["PrefixText"]="p:string",["Text"]="p:string",["Translation"]="p:string"}}
C.types["TextChatService"]={parent="Instance",members={["BubbleChatConfiguration"]="p:BubbleChatConfiguration",["BubbleDisplayed"]="e:RBXScriptSignal",["CanUserChatAsync"]="m:boolean",["CanUsersChatAsync"]="m:boolean",["CanUsersDirectChatAsync"]="m:?",["ChannelTabsConfiguration"]="p:ChannelTabsConfiguration",["ChatInputBarConfiguration"]="p:ChatInputBarConfiguration",["ChatTranslationEnabled"]="p:boolean",["ChatVersion"]="p:EnumChatVersion",["ChatWindowConfiguration"]="p:ChatWindowConfiguration",["CreateDefaultCommands"]="p:boolean",["CreateDefaultTextChannels"]="p:boolean",["DisplayBubble"]="m:nil",["GetChatGroupsAsync"]="m:?",["MessageReceived"]="e:RBXScriptSignal",["OnBubbleAdded"]="p:?",["OnChatWindowAdded"]="p:?",["OnIncomingMessage"]="p:?",["SendingMessage"]="e:RBXScriptSignal"}}
C.types["TextDocument"]={parent="Instance",members={["ReadAsync"]="m:string",["TextContent"]="p:Content"}}
C.types["TextFilterResult"]={parent="Instance",members={["GetChatForUserAsync"]="m:string",["GetNonChatStringForBroadcastAsync"]="m:string",["GetNonChatStringForUserAsync"]="m:string"}}
C.types["TextFilterTranslatedResult"]={parent="Instance",members={["GetTranslationForLocale"]="m:TextFilterResult",["GetTranslations"]="m:?",["SourceLanguage"]="p:string",["SourceText"]="p:TextFilterResult"}}
C.types["TextGenerator"]={parent="Instance",members={["GenerateTextAsync"]="m:?",["Seed"]="p:number",["SystemPrompt"]="p:string",["Temperature"]="p:number",["TopP"]="p:number"}}
C.types["TextLabel"]={parent="GuiLabel",members={["ContentText"]="p:string",["Font"]="p:EnumFont",["FontFace"]="p:Font",["LineHeight"]="p:number",["LocalizedText"]="p:string",["MaxVisibleGraphemes"]="p:number",["OpenTypeFeatures"]="p:string",["OpenTypeFeaturesError"]="p:string",["RichText"]="p:boolean",["Text"]="p:string",["TextBounds"]="p:Vector2",["TextColor3"]="p:Color3",["TextDirection"]="p:EnumTextDirection",["TextFits"]="p:boolean",["TextScaled"]="p:boolean",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["TextTransparency"]="p:number",["TextTruncate"]="p:EnumTextTruncate",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["TextService"]={parent="Instance",members={["FilterAndTranslateStringAsync"]="m:TextFilterTranslatedResult",["FilterStringAsync"]="m:TextFilterResult",["GetFamilyInfoAsync"]="m:?",["GetTextBoundsAsync"]="m:Vector2",["GetTextSize"]="m:Vector2",["GetTextSizeOffsetAsync"]="m:number"}}
C.types["TextSource"]={parent="Instance",members={["CanSend"]="p:boolean",["UserId"]="p:number"}}
C.types["Texture"]={parent="Decal",members={["OffsetStudsU"]="p:number",["OffsetStudsV"]="p:number",["StudsPerTileU"]="p:number",["StudsPerTileV"]="p:number"}}
C.types["TextureGenerationPartGroup"]={parent="Instance",members={}}
C.types["TextureGenerationService"]={parent="Instance",members={}}
C.types["TextureGenerationUnwrappingRequest"]={parent="Instance",members={}}
C.types["ThirdPartyUserService"]={parent="Instance",members={}}
C.types["ThreadState"]={parent="Instance",members={}}
C.types["TimerService"]={parent="Instance",members={}}
C.types["ToastNotificationService"]={parent="Instance",members={}}
C.types["Tool"]={parent="BackpackItem",members={["Activate"]="m:nil",["Activated"]="e:RBXScriptSignal",["CanBeDropped"]="p:boolean",["Deactivate"]="m:nil",["Deactivated"]="e:RBXScriptSignal",["Enabled"]="p:boolean",["Equipped"]="e:RBXScriptSignal",["Grip"]="p:CFrame",["GripForward"]="p:Vector3",["GripPos"]="p:Vector3",["GripRight"]="p:Vector3",["GripUp"]="p:Vector3",["ManualActivationOnly"]="p:boolean",["RequiresHandle"]="p:boolean",["ToolTip"]="p:string",["Unequipped"]="e:RBXScriptSignal"}}
C.types["Torque"]={parent="Constraint",members={["RelativeTo"]="p:EnumActuatorRelativeTo",["Torque"]="p:Vector3"}}
C.types["TorsionSpringConstraint"]={parent="Constraint",members={["Coils"]="p:number",["CurrentAngle"]="p:number",["Damping"]="p:number",["LimitsEnabled"]="p:boolean",["MaxAngle"]="p:number",["MaxTorque"]="p:number",["Radius"]="p:number",["Restitution"]="p:number",["Stiffness"]="p:number"}}
C.types["TotalCountTimeIntervalItem"]={parent="StatsItem",members={}}
C.types["TouchInputService"]={parent="Instance",members={}}
C.types["TouchTransmitter"]={parent="Instance",members={}}
C.types["TraceRouteService"]={parent="Instance",members={}}
C.types["TracerService"]={parent="Instance",members={}}
C.types["TrackerLodController"]={parent="Instance",members={["AudioMode"]="p:EnumTrackerLodFlagMode",["VideoExtrapolationMode"]="p:EnumTrackerExtrapolationFlagMode",["VideoLodMode"]="p:EnumTrackerLodValueMode",["VideoMode"]="p:EnumTrackerLodFlagMode"}}
C.types["TrackerStreamAnimation"]={parent="Instance",members={}}
C.types["Trail"]={parent="Instance",members={["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["Brightness"]="p:number",["Clear"]="m:nil",["Color"]="p:ColorSequence",["Enabled"]="p:boolean",["FaceCamera"]="p:boolean",["Lifetime"]="p:number",["LightEmission"]="p:number",["LightInfluence"]="p:number",["LocalTransparencyModifier"]="p:number",["MaxLength"]="p:number",["MinLength"]="p:number",["OnClearRequested"]="e:RBXScriptSignal",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["TextureLength"]="p:number",["TextureMode"]="p:EnumTextureMode",["Transparency"]="p:NumberSequence",["WidthScale"]="p:NumberSequence"}}
C.types["Translator"]={parent="Instance",members={["FormatByKey"]="m:string",["LocaleId"]="p:string",["Translate"]="m:string"}}
C.types["TremoloSoundEffect"]={parent="SoundEffect",members={["Depth"]="p:number",["Duty"]="p:number",["Frequency"]="p:number"}}
C.types["TriangleMeshPart"]={parent="BasePart",members={["CollisionFidelity"]="p:EnumCollisionFidelity",["CollisionPrecision"]="p:number",["FluidFidelity"]="p:EnumFluidFidelity",["MeshSize"]="p:Vector3"}}
C.types["TrussPart"]={parent="BasePart",members={["Style"]="p:EnumStyle"}}
C.types["TutorialService"]={parent="Instance",members={}}
C.types["Tween"]={parent="TweenBase",members={["Instance"]="p:Instance",["TweenInfo"]="p:TweenInfo"}}
C.types["TweenBase"]={parent="Instance",members={["Cancel"]="m:nil",["Completed"]="e:RBXScriptSignal",["Pause"]="m:nil",["Play"]="m:nil",["PlaybackState"]="p:EnumPlaybackState"}}
C.types["TweenInfo"]={parent=nil,members={["DelayTime"]="p:number",["EasingDirection"]="p:EnumEasingDirection",["EasingStyle"]="p:EnumEasingStyle",["RepeatCount"]="p:number",["Reverses"]="p:boolean",["Time"]="p:number"}}
C.types["TweenService"]={parent="Instance",members={["Create"]="m:Tween",["GetValue"]="m:number",["SmoothDamp"]="m:?"}}
C.types["UDim"]={parent=nil,members={["Offset"]="p:number",["Scale"]="p:number"}}
C.types["UDim2"]={parent=nil,members={["Height"]="p:UDim",["Lerp"]="m:UDim2",["Width"]="p:UDim",["X"]="p:UDim",["Y"]="p:UDim"}}
C.types["UGCAvatarService"]={parent="Instance",members={}}
C.types["UGCValidationService"]={parent="Instance",members={}}
C.types["UIAspectRatioConstraint"]={parent="UIConstraint",members={["AspectRatio"]="p:number",["AspectType"]="p:EnumAspectType",["DominantAxis"]="p:EnumDominantAxis"}}
C.types["UIBase"]={parent="Instance",members={}}
C.types["UIBlur"]={parent="UIComponent",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["Strength"]="p:EnumUIBlurStrength",["Transparency"]="p:number"}}
C.types["UIComponent"]={parent="UIBase",members={}}
C.types["UIConstraint"]={parent="UIComponent",members={}}
C.types["UICorner"]={parent="UIComponent",members={["BottomLeftRadius"]="p:UDim",["BottomRightRadius"]="p:UDim",["CornerRadius"]="p:UDim",["TopLeftRadius"]="p:UDim",["TopRightRadius"]="p:UDim"}}
C.types["UIDragDetector"]={parent="UIComponent",members={["ActivatedCursorIcon"]="p:ContentId",["ActivatedCursorIconContent"]="p:Content",["AddConstraintFunction"]="m:RBXScriptConnection",["BoundingBehavior"]="p:EnumUIDragDetectorBoundingBehavior",["BoundingUI"]="p:GuiBase2d",["CursorIcon"]="p:ContentId",["CursorIconContent"]="p:Content",["DragAxis"]="p:Vector2",["DragContinue"]="e:RBXScriptSignal",["DragEnd"]="e:RBXScriptSignal",["DragRelativity"]="p:EnumUIDragDetectorDragRelativity",["DragRotation"]="p:number",["DragSpace"]="p:EnumUIDragDetectorDragSpace",["DragStart"]="e:RBXScriptSignal",["DragStyle"]="p:EnumUIDragDetectorDragStyle",["DragUDim2"]="p:UDim2",["Enabled"]="p:boolean",["GetReferencePosition"]="m:UDim2",["GetReferenceRotation"]="m:number",["MaxDragAngle"]="p:number",["MaxDragTranslation"]="p:UDim2",["MinDragAngle"]="p:number",["MinDragTranslation"]="p:UDim2",["ReferenceUIInstance"]="p:GuiObject",["ResponseStyle"]="p:EnumUIDragDetectorResponseStyle",["Selectable"]="p:boolean",["SelectionModeDragSpeed"]="p:UDim2",["SelectionModeRotateSpeed"]="p:number",["SetDragStyleFunction"]="m:nil",["UIDragSpeedAxisMapping"]="p:EnumUIDragSpeedAxisMapping"}}
C.types["UIDragDetectorService"]={parent="Instance",members={}}
C.types["UIFlexItem"]={parent="UIComponent",members={["FlexMode"]="p:EnumUIFlexMode",["GrowRatio"]="p:number",["ItemLineAlignment"]="p:EnumItemLineAlignment",["ShrinkRatio"]="p:number"}}
C.types["UIGradient"]={parent="UIComponent",members={["Color"]="p:ColorSequence",["Enabled"]="p:boolean",["Offset"]="p:Vector2",["Rotation"]="p:number",["Scale"]="p:number",["TileMode"]="p:EnumGradientTileMode",["Transparency"]="p:NumberSequence",["Type"]="p:EnumGradientType"}}
C.types["UIGridLayout"]={parent="UIGridStyleLayout",members={["AbsoluteCellCount"]="p:Vector2",["AbsoluteCellSize"]="p:Vector2",["CellPadding"]="p:UDim2",["CellSize"]="p:UDim2",["FillDirectionMaxCells"]="p:number",["StartCorner"]="p:EnumStartCorner"}}
C.types["UIGridStyleLayout"]={parent="UILayout",members={["AbsoluteContentSize"]="p:Vector2",["ApplyLayout"]="m:nil",["FillDirection"]="p:EnumFillDirection",["HorizontalAlignment"]="p:EnumHorizontalAlignment",["SetCustomSortFunction"]="m:nil",["SortOrder"]="p:EnumSortOrder",["VerticalAlignment"]="p:EnumVerticalAlignment"}}
C.types["UILayout"]={parent="UIComponent",members={}}
C.types["UIListLayout"]={parent="UIGridStyleLayout",members={["HorizontalFlex"]="p:EnumUIFlexAlignment",["ItemLineAlignment"]="p:EnumItemLineAlignment",["Padding"]="p:UDim",["VerticalFlex"]="p:EnumUIFlexAlignment",["Wraps"]="p:boolean"}}
C.types["UIPadding"]={parent="UIComponent",members={["PaddingBottom"]="p:UDim",["PaddingLeft"]="p:UDim",["PaddingRight"]="p:UDim",["PaddingTop"]="p:UDim"}}
C.types["UIPageLayout"]={parent="UIGridStyleLayout",members={["Animated"]="p:boolean",["Circular"]="p:boolean",["CurrentPage"]="p:GuiObject",["EasingDirection"]="p:EnumEasingDirection",["EasingStyle"]="p:EnumEasingStyle",["GamepadInputEnabled"]="p:boolean",["JumpTo"]="m:nil",["JumpToIndex"]="m:nil",["Next"]="m:nil",["Padding"]="p:UDim",["PageEnter"]="e:RBXScriptSignal",["PageLeave"]="e:RBXScriptSignal",["Previous"]="m:nil",["ScrollWheelInputEnabled"]="p:boolean",["Stopped"]="e:RBXScriptSignal",["TouchInputEnabled"]="p:boolean",["TweenTime"]="p:number"}}
C.types["UIScale"]={parent="UIComponent",members={["Scale"]="p:number"}}
C.types["UIShadow"]={parent="UIComponent",members={["BlurRadius"]="p:UDim",["Color"]="p:Color3",["Enabled"]="p:boolean",["Inset"]="p:boolean",["Mode"]="p:EnumApplyShadowMode",["Offset"]="p:UDim2",["ShowBehindParent"]="p:boolean",["Spread"]="p:UDim2",["Transparency"]="p:number",["ZIndex"]="p:number"}}
C.types["UISizeConstraint"]={parent="UIConstraint",members={["MaxSize"]="p:Vector2",["MinSize"]="p:Vector2"}}
C.types["UIStroke"]={parent="UIComponent",members={["ApplyStrokeMode"]="p:EnumApplyStrokeMode",["BorderOffset"]="p:UDim",["BorderStrokePosition"]="p:EnumBorderStrokePosition",["Color"]="p:Color3",["Enabled"]="p:boolean",["LineJoinMode"]="p:EnumLineJoinMode",["StrokeSizingMode"]="p:EnumStrokeSizingMode",["Thickness"]="p:number",["Transparency"]="p:number",["ZIndex"]="p:number"}}
C.types["UITableLayout"]={parent="UIGridStyleLayout",members={["FillEmptySpaceColumns"]="p:boolean",["FillEmptySpaceRows"]="p:boolean",["MajorAxis"]="p:EnumTableMajorAxis",["Padding"]="p:UDim2"}}
C.types["UITextSizeConstraint"]={parent="UIConstraint",members={["MaxTextSize"]="p:number",["MinTextSize"]="p:number"}}
C.types["UnionOperation"]={parent="PartOperation",members={}}
C.types["UniqueIdLookupService"]={parent="Instance",members={["GetOrCreateUniqueIdRemoteCommand"]="m:string"}}
C.types["UniversalConstraint"]={parent="Constraint",members={["LimitsEnabled"]="p:boolean",["MaxAngle"]="p:number",["Radius"]="p:number",["Restitution"]="p:number"}}
C.types["UnreliableRemoteEvent"]={parent="BaseRemoteEvent",members={["FireAllClients"]="m:?",["FireClient"]="m:?",["FireServer"]="m:?",["OnClientEvent"]="e:RBXScriptSignal",["OnServerEvent"]="e:RBXScriptSignal"}}
C.types["UnvalidatedAssetService"]={parent="Instance",members={}}
C.types["User"]={parent=nil,members={["DomainId"]="p:number",["DomainType"]="p:EnumDomainType",["Id"]="p:number",["ToString"]="m:string"}}
C.types["UserGameSettings"]={parent="Instance",members={["ComputerCameraMovementMode"]="p:EnumComputerCameraMovementMode",["ComputerMovementMode"]="p:EnumComputerMovementMode",["ControlMode"]="p:EnumControlMode",["FullscreenChanged"]="e:RBXScriptSignal",["GamepadCameraSensitivity"]="p:number",["GetCameraYInvertValue"]="m:number",["GetOnboardingCompleted"]="m:boolean",["InFullScreen"]="m:boolean",["InStudioMode"]="m:boolean",["MouseSensitivity"]="p:number",["RCCProfilerRecordFrameRate"]="p:number",["RCCProfilerRecordTimeFrame"]="p:number",["RotationType"]="p:EnumRotationType",["SavedQualityLevel"]="p:EnumSavedQualitySetting",["SetCameraYInvertVisible"]="m:nil",["SetGamepadCameraSensitivityVisible"]="m:nil",["SetOnboardingCompleted"]="m:nil",["StudioModeChanged"]="e:RBXScriptSignal",["TouchCameraMovementMode"]="p:EnumTouchCameraMovementMode",["TouchMovementMode"]="p:EnumTouchMovementMode",["VRSmoothRotationEnabled"]="p:boolean",["VignetteEnabled"]="p:boolean"}}
C.types["UserInputService"]={parent="Instance",members={["AccelerometerEnabled"]="p:boolean",["CreateVirtualInput"]="m:Object",["DeviceAccelerationChanged"]="e:RBXScriptSignal",["DeviceGravityChanged"]="e:RBXScriptSignal",["DeviceRotationChanged"]="e:RBXScriptSignal",["GamepadConnected"]="e:RBXScriptSignal",["GamepadDisconnected"]="e:RBXScriptSignal",["GamepadEnabled"]="p:boolean",["GamepadSupports"]="m:boolean",["GetConnectedGamepads"]="m:?",["GetDeviceAcceleration"]="m:InputObject",["GetDeviceGravity"]="m:InputObject",["GetDeviceRotation"]="m:?",["GetFocusedTextBox"]="m:TextBox",["GetGamepadConnected"]="m:boolean",["GetGamepadState"]="m:?",["GetImageForKeyCode"]="m:ContentId",["GetKeysPressed"]="m:?",["GetLastInputType"]="m:EnumUserInputType",["GetMouseButtonsPressed"]="m:?",["GetMouseDelta"]="m:Vector2",["GetMouseLocation"]="m:Vector2",["GetNavigationGamepads"]="m:?",["GetStringForKeyCode"]="m:string",["GetSupportedGamepadKeyCodes"]="m:?",["GetUserCFrame"]="m:CFrame",["GyroscopeEnabled"]="p:boolean",["InputBegan"]="e:RBXScriptSignal",["InputChanged"]="e:RBXScriptSignal",["InputEnded"]="e:RBXScriptSignal",["IsGamepadButtonDown"]="m:boolean",["IsKeyDown"]="m:boolean",["IsMouseButtonPressed"]="m:boolean",["IsNavigationGamepad"]="m:boolean",["JumpRequest"]="e:RBXScriptSignal",["KeyboardEnabled"]="p:boolean",["LastInputTypeChanged"]="e:RBXScriptSignal",["MouseBehavior"]="p:EnumMouseBehavior",["MouseDeltaSensitivity"]="p:number",["MouseEnabled"]="p:boolean",["MouseIcon"]="p:ContentId",["MouseIconContent"]="p:Content",["MouseIconEnabled"]="p:boolean",["OnScreenKeyboardPosition"]="p:Vector2",["OnScreenKeyboardSize"]="p:Vector2",["OnScreenKeyboardVisible"]="p:boolean",["PointerAction"]="e:RBXScriptSignal",["PreferredInput"]="p:EnumPreferredInput",["RecenterUserHeadCFrame"]="m:nil",["SetNavigationGamepad"]="m:nil",["TextBoxFocusReleased"]="e:RBXScriptSignal",["TextBoxFocused"]="e:RBXScriptSignal",["TouchDrag"]="e:RBXScriptSignal",["TouchEnabled"]="p:boolean",["TouchEnded"]="e:RBXScriptSignal",["TouchLongPress"]="e:RBXScriptSignal",["TouchMoved"]="e:RBXScriptSignal",["TouchPan"]="e:RBXScriptSignal",["TouchPinch"]="e:RBXScriptSignal",["TouchRotate"]="e:RBXScriptSignal",["TouchStarted"]="e:RBXScriptSignal",["TouchSwipe"]="e:RBXScriptSignal",["TouchTap"]="e:RBXScriptSignal",["TouchTapInWorld"]="e:RBXScriptSignal",["VREnabled"]="p:boolean",["WindowFocusReleased"]="e:RBXScriptSignal",["WindowFocused"]="e:RBXScriptSignal"}}
C.types["UserService"]={parent="Instance",members={["GetUserFromGlobalUserIdAsync"]="m:User",["GetUserInfosByUserIdsAsync"]="m:?"}}
C.types["UserSettings"]={parent="GenericSettings",members={["GameSettings"]="p:UserGameSettings",["GetService"]="m:UserGameSettings",["IsUserFeatureEnabled"]="m:boolean",["Reset"]="m:nil"}}
C.types["UserStorageService"]={parent="LocalStorageService",members={}}
C.types["VRService"]={parent="Instance",members={["AutomaticScaling"]="p:EnumVRScaling",["AvatarGestures"]="p:boolean",["ControllerModels"]="p:EnumVRControllerModelMode",["FadeOutViewOnCollision"]="p:boolean",["GetTouchpadMode"]="m:EnumVRTouchpadMode",["GetUserCFrame"]="m:CFrame",["GetUserCFrameEnabled"]="m:boolean",["GuiInputUserCFrame"]="p:EnumUserCFrame",["LaserPointer"]="p:EnumVRLaserPointerMode",["NavigationRequested"]="e:RBXScriptSignal",["RecenterUserHeadCFrame"]="m:nil",["RequestNavigation"]="m:nil",["SetTouchpadMode"]="m:nil",["ThirdPersonFollowCamEnabled"]="p:boolean",["TouchpadModeChanged"]="e:RBXScriptSignal",["UserCFrameChanged"]="e:RBXScriptSignal",["UserCFrameEnabled"]="e:RBXScriptSignal",["VREnabled"]="p:boolean"}}
C.types["VRStatusService"]={parent="Instance",members={}}
C.types["ValueBase"]={parent="Instance",members={}}
C.types["ValueCurve"]={parent="Instance",members={["GetKeyAtIndex"]="m:ValueCurveKey",["GetKeyIndicesAtTime"]="m:?",["GetKeys"]="m:?",["GetValueAtTime"]="m:any",["InsertKey"]="m:?",["InsertKeyValue"]="m:?",["Length"]="p:number",["RemoveKeyAtIndex"]="m:number",["SetKeys"]="m:number",["ValueType"]="p:string"}}
C.types["ValueCurveKey"]={parent=nil,members={["Interpolation"]="p:EnumKeyInterpolationMode",["LeftTangent"]="p:number",["RightTangent"]="p:number",["Time"]="p:number",["Value"]="p:any"}}
C.types["Vector2"]={parent=nil,members={["Abs"]="m:Vector2",["Angle"]="m:number",["Ceil"]="m:Vector2",["Cross"]="m:number",["Dot"]="m:number",["Floor"]="m:Vector2",["FuzzyEq"]="m:boolean",["Lerp"]="m:Vector2",["Magnitude"]="p:number",["Max"]="m:Vector2",["Min"]="m:Vector2",["Sign"]="m:Vector2",["Unit"]="p:Vector2",["X"]="p:number",["Y"]="p:number",["lerp"]="m:Vector2"}}
C.types["Vector2int16"]={parent=nil,members={["X"]="p:number",["Y"]="p:number"}}
C.types["Vector3"]={parent=nil,members={["Abs"]="m:Vector3",["Angle"]="m:number",["Ceil"]="m:Vector3",["Cross"]="m:Vector3",["Dot"]="m:number",["Floor"]="m:Vector3",["FuzzyEq"]="m:boolean",["Lerp"]="m:Vector3",["Magnitude"]="p:number",["Max"]="m:Vector3",["Min"]="m:Vector3",["Sign"]="m:Vector3",["Unit"]="p:Vector3",["X"]="p:number",["Y"]="p:number",["Z"]="p:number",["lerp"]="m:Vector3"}}
C.types["Vector3Curve"]={parent="Instance",members={["GetValueAtTime"]="m:?",["X"]="m:FloatCurve",["Y"]="m:FloatCurve",["Z"]="m:FloatCurve"}}
C.types["Vector3Value"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Vector3"}}
C.types["Vector3int16"]={parent=nil,members={["X"]="p:number",["Y"]="p:number",["Z"]="p:number"}}
C.types["VectorForce"]={parent="Constraint",members={["ApplyAtCenterOfMass"]="p:boolean",["Force"]="p:Vector3",["RelativeTo"]="p:EnumActuatorRelativeTo"}}
C.types["VehicleController"]={parent="Controller",members={}}
C.types["VehicleSeat"]={parent="BasePart",members={["AreHingesDetected"]="p:number",["Disabled"]="p:boolean",["HeadsUpDisplay"]="p:boolean",["MaxSpeed"]="p:number",["Occupant"]="p:Humanoid",["RemoteCreateSeatWeld"]="e:RBXScriptSignal",["RemoteDestroySeatWeld"]="e:RBXScriptSignal",["Sit"]="m:nil",["Steer"]="p:number",["SteerFloat"]="p:number",["Throttle"]="p:number",["ThrottleFloat"]="p:number",["Torque"]="p:number",["TurnSpeed"]="p:number"}}
C.types["VelocityMotor"]={parent="JointInstance",members={["CurrentAngle"]="p:number",["DesiredAngle"]="p:number",["Hole"]="p:Hole",["MaxVelocity"]="p:number"}}
C.types["VersionControlService"]={parent="Instance",members={}}
C.types["VideoCapture"]={parent="Capture",members={["TimeLength"]="p:number"}}
C.types["VideoCaptureService"]={parent="Instance",members={["ClearMockInput"]="m:nil",["SetMockInputAsync"]="m:?"}}
C.types["VideoDeviceInput"]={parent="Instance",members={["Active"]="p:boolean",["CameraId"]="p:string",["CaptureQuality"]="p:EnumVideoDeviceCaptureQuality",["IsReady"]="p:boolean"}}
C.types["VideoDisplay"]={parent="GuiObject",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["ResampleMode"]="p:EnumResamplerMode",["ScaleType"]="p:EnumScaleType",["TileSize"]="p:UDim2",["VideoColor3"]="p:Color3",["VideoRectOffset"]="p:Vector2",["VideoRectSize"]="p:Vector2",["VideoTransparency"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["VideoFrame"]={parent="GuiObject",members={["DidLoop"]="e:RBXScriptSignal",["Ended"]="e:RBXScriptSignal",["InternalVideoUsage"]="p:EnumInternalVideoUsage",["InternalVideoUsageLabel"]="p:string",["IsLoaded"]="p:boolean",["Loaded"]="e:RBXScriptSignal",["Looped"]="p:boolean",["MaximumResolution"]="p:EnumVideoSampleSize",["Pause"]="m:nil",["Paused"]="e:RBXScriptSignal",["Play"]="m:nil",["Played"]="e:RBXScriptSignal",["Playing"]="p:boolean",["Resolution"]="p:Vector2",["RollOffMaxDistance"]="p:number",["RollOffMinDistance"]="p:number",["RollOffMode"]="p:EnumRollOffMode",["SubtitlesChanged"]="e:RBXScriptSignal",["TimeLength"]="p:number",["TimePosition"]="p:number",["Video"]="p:ContentId",["VideoContent"]="p:Content",["Volume"]="p:number"}}
C.types["VideoPlayer"]={parent="Instance",members={["DidEnd"]="e:RBXScriptSignal",["DidLoop"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["InternalVideoUsage"]="p:EnumInternalVideoUsage",["InternalVideoUsageLabel"]="p:string",["IsLoaded"]="p:boolean",["IsPlaying"]="p:boolean",["LoadAsync"]="m:EnumAssetFetchStatus",["Looping"]="p:boolean",["MaximumResolution"]="p:EnumVideoSampleSize",["Pause"]="m:nil",["Play"]="m:nil",["PlayFailed"]="e:RBXScriptSignal",["PlaybackSpeed"]="p:number",["Resolution"]="p:Vector2",["TimeLength"]="p:number",["TimePosition"]="p:number",["Unload"]="m:nil",["VideoContent"]="p:Content",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["VideoSampler"]={parent="Object",members={["GetSamplesAtTimesAsync"]="m:?",["TimeLength"]="p:number",["VideoContent"]="p:Content"}}
C.types["VideoScreenCaptureService"]={parent="Instance",members={}}
C.types["VideoService"]={parent="Instance",members={["CreateVideoSamplerAsync"]="m:VideoSampler"}}
C.types["ViewportCamera"]={parent="Camera",members={}}
C.types["ViewportFrame"]={parent="GuiObject",members={["Ambient"]="p:Color3",["CurrentCamera"]="p:Camera",["ImageColor3"]="p:Color3",["ImageTransparency"]="p:number",["LightColor"]="p:Color3",["LightDirection"]="p:Vector3"}}
C.types["VirtualFileSystem"]={parent="Instance",members={}}
C.types["VirtualInput"]={parent="Object",members={["ScreenInsets"]="p:EnumScreenInsets",["SendKey"]="m:nil",["SendMouseButton"]="m:nil",["SendMouseDelta"]="m:nil",["SendMousePosition"]="m:nil",["SendPointerAction"]="m:nil",["SendTextInput"]="m:nil",["SendTouch"]="m:nil"}}
C.types["VirtualInputManager"]={parent="Instance",members={}}
C.types["VirtualUser"]={parent="Instance",members={}}
C.types["VisibilityCheckDispatcher"]={parent="Instance",members={}}
C.types["Visit"]={parent="Instance",members={}}
C.types["VisualizationMode"]={parent="Instance",members={}}
C.types["VisualizationModeCategory"]={parent="Instance",members={}}
C.types["VisualizationModeService"]={parent="Instance",members={}}
C.types["VoiceChatInternal"]={parent="Instance",members={["GetAudioProcessingSettings"]="m:?",["GetMicDevices"]="m:?",["GetParticipants"]="m:?",["GetVoiceChatApiVersion"]="m:number",["GetVoiceChatAvailable"]="m:number",["IsPublishPaused"]="m:boolean",["IsSubscribePaused"]="m:boolean",["IsVoiceEnabledForUserIdAsync"]="m:boolean",["JoinByGroupId"]="m:boolean",["JoinByGroupIdToken"]="m:boolean",["Leave"]="m:nil",["PublishPause"]="m:boolean",["SetMicDevice"]="m:nil",["SubscribePause"]="m:boolean",["SubscribePauseAll"]="m:boolean"}}
C.types["VoiceChatService"]={parent="Instance",members={["DefaultDistanceAttenuation"]="p:EnumVoiceChatDistanceAttenuationType",["EnableDefaultVoice"]="p:boolean",["GetChatGroupsAsync"]="m:?",["IsVoiceEnabledForUserIdAsync"]="m:boolean",["UseAudioApi"]="p:EnumAudioApiRollout"}}
C.types["VoxelBuffer"]={parent="Object",members={}}
C.types["WebSocketClient"]={parent="Instance",members={["Close"]="m:nil",["Closed"]="e:RBXScriptSignal",["ConnectionState"]="p:EnumWebSocketState",["MessageReceived"]="e:RBXScriptSignal",["Opened"]="e:RBXScriptSignal",["Send"]="m:nil"}}
C.types["WebSocketService"]={parent="Instance",members={["CreateClient"]="m:WebSocketClient"}}
C.types["WebStreamClient"]={parent="Object",members={["Close"]="m:nil",["Closed"]="e:RBXScriptSignal",["ConnectionState"]="p:EnumWebStreamClientState",["Error"]="e:RBXScriptSignal",["MessageReceived"]="e:RBXScriptSignal",["Opened"]="e:RBXScriptSignal",["Send"]="m:nil"}}
C.types["WebViewService"]={parent="Instance",members={}}
C.types["WedgePart"]={parent="FormFactorPart",members={}}
C.types["Weld"]={parent="JointInstance",members={}}
C.types["WeldConstraint"]={parent="Instance",members={["Active"]="p:boolean",["Enabled"]="p:boolean",["Part0"]="p:BasePart",["Part1"]="p:BasePart"}}
C.types["WindowProtocolService"]={parent="Instance",members={}}
C.types["Wire"]={parent="Instance",members={["Connected"]="p:boolean",["SourceInstance"]="p:Instance",["SourceName"]="p:string",["TargetInstance"]="p:Instance",["TargetName"]="p:string"}}
C.types["WireframeHandleAdornment"]={parent="HandleAdornment",members={["AddLine"]="m:nil",["AddLines"]="m:nil",["AddPath"]="m:nil",["AddText"]="m:nil",["Clear"]="m:nil",["Scale"]="p:Vector3",["Thickness"]="p:number"}}
C.types["Workspace"]={parent="WorldRoot",members={["AirDensity"]="p:number",["AirTurbulenceIntensity"]="p:number",["AllowThirdPartySales"]="p:boolean",["AuthorityMode"]="p:EnumAuthorityMode",["ClientAnimatorThrottling"]="p:EnumClientAnimatorThrottlingMode",["CurrentCamera"]="p:Camera",["DistributedGameTime"]="p:number",["FallHeightEnabled"]="p:boolean",["FallenPartsDestroyHeight"]="p:number",["GetNumAwakeParts"]="m:number",["GetPhysicsThrottling"]="m:number",["GetRealPhysicsFPS"]="m:number",["GetServerTimeNow"]="m:number",["GlobalWind"]="p:Vector3",["Gravity"]="p:number",["InsertPoint"]="p:Vector3",["JoinToOutsiders"]="m:nil",["LuauTypeCheckMode"]="p:EnumLuauTypeCheckMode",["NextGenerationPhysicsSolver"]="p:EnumRolloutState",["PGSIsEnabled"]="m:boolean",["PersistentLoaded"]="e:RBXScriptSignal",["PredictiveStreamingMode"]="p:EnumPredictiveStreamingMode",["ReplicationFrequency"]="p:EnumReplicationMode",["ReplicationThroughput"]="p:EnumReplicationMode",["Retargeting"]="p:EnumAnimatorRetargetingMode",["StreamOutBehavior"]="p:EnumStreamOutBehavior",["StreamingAdaptiveRadius"]="p:boolean",["StreamingEnabled"]="p:boolean",["StreamingIntegrityMode"]="p:EnumStreamingIntegrityMode",["StreamingMinRadius"]="p:number",["StreamingTargetRadius"]="p:number",["Terrain"]="p:Terrain",["UnjoinFromOutsiders"]="m:nil"}}
C.types["WorkspaceAnnotation"]={parent="Annotation",members={}}
C.types["WorldModel"]={parent="WorldRoot",members={["UseWorkspaceCollisionGroups"]="p:boolean"}}
C.types["WorldRoot"]={parent="Model",members={["ArePartsTouchingOthers"]="m:boolean",["Blockcast"]="m:RaycastResult",["BulkMoveTo"]="m:nil",["CollisionGroupSetCollidable"]="m:nil",["CollisionGroupsAreCollidable"]="m:boolean",["FindPartOnRay"]="m:?",["FindPartOnRayWithIgnoreList"]="m:?",["FindPartOnRayWithWhitelist"]="m:?",["FindPartsInRegion3"]="m:?",["FindPartsInRegion3WithIgnoreList"]="m:?",["FindPartsInRegion3WithWhiteList"]="m:?",["GetMaxCollisionGroups"]="m:number",["GetPartBoundsInBox"]="m:?",["GetPartBoundsInRadius"]="m:?",["GetPartsInPart"]="m:?",["GetRegisteredCollisionGroups"]="m:?",["IsCollisionGroupRegistered"]="m:boolean",["IsRegion3Empty"]="m:boolean",["IsRegion3EmptyWithIgnoreList"]="m:boolean",["Raycast"]="m:RaycastResult",["RegisterCollisionGroup"]="m:nil",["RenameCollisionGroup"]="m:nil",["Shapecast"]="m:RaycastResult",["Spherecast"]="m:RaycastResult",["UnregisterCollisionGroup"]="m:nil",["findPartOnRay"]="m:?",["findPartsInRegion3"]="m:?"}}
C.types["WrapContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["WrapDeformer"]={parent="BaseWrap",members={["CreateEditableMeshAsync"]="m:EditableMesh",["GetDeformedCFrameAsync"]="m:CFrame",["SetCageMeshContent"]="m:nil"}}
C.types["WrapLayer"]={parent="BaseWrap",members={["AutoSkin"]="p:EnumWrapLayerAutoSkin",["BindOffset"]="p:CFrame",["Enabled"]="p:boolean",["NonUniformScaleContent"]="p:Content",["Order"]="p:number",["ReferenceMeshContent"]="p:Content",["ReferenceMeshId"]="p:ContentId",["ReferenceOrigin"]="p:CFrame",["ReferenceOriginWorld"]="p:CFrame",["RotateUniformScaleContent"]="p:Content",["TargetShaping"]="p:number",["UniformScaleContent"]="p:Content"}}
C.types["WrapTarget"]={parent="BaseWrap",members={["CreateTextureInCageSpaceAsync"]="m:EditableImage",["CreateTextureInTargetSpaceAsync"]="m:EditableImage"}}
C.types["WrapTextureTransfer"]={parent="Instance",members={["PrepareProjectionMeshDataAsync"]="m:nil",["ReferenceCageMeshContent"]="p:Content",["UVMaxBound"]="p:Vector2",["UVMinBound"]="p:Vector2"}}
C.libraries["Axes"]={["new"]=true}
C.libraries["BrickColor"]={["Black"]=true,["Blue"]=true,["DarkGray"]=true,["Gray"]=true,["Green"]=true,["Random"]=true,["Red"]=true,["White"]=true,["Yellow"]=true,["new"]=true,["palette"]=true,["random"]=true}
C.libraries["CFrame"]={["Angles"]=true,["fromAxisAngle"]=true,["fromEulerAngles"]=true,["fromEulerAnglesXYZ"]=true,["fromEulerAnglesYXZ"]=true,["fromMatrix"]=true,["fromOrientation"]=true,["fromRotationBetweenVectors"]=true,["identity"]=true,["lookAlong"]=true,["lookAt"]=true,["new"]=true}
C.libraries["CatalogSearchParams"]={["new"]=true}
C.libraries["Color3"]={["fromHSV"]=true,["fromHex"]=true,["fromRGB"]=true,["new"]=true,["toHSV"]=true}
C.libraries["ColorSequence"]={["new"]=true}
C.libraries["ColorSequenceKeypoint"]={["new"]=true}
C.libraries["Content"]={["fromAssetId"]=true,["fromObject"]=true,["fromUri"]=true,["none"]=true}
C.libraries["DateTime"]={["fromIsoDate"]=true,["fromLocalTime"]=true,["fromUniversalTime"]=true,["fromUnixTimestamp"]=true,["fromUnixTimestampMillis"]=true,["now"]=true}
C.libraries["DockWidgetPluginGuiInfo"]={["new"]=true}
C.libraries["Faces"]={["new"]=true}
C.libraries["FloatCurveKey"]={["new"]=true}
C.libraries["Font"]={["fromEnum"]=true,["fromId"]=true,["fromName"]=true,["new"]=true}
C.libraries["Instance"]={["fromExisting"]=true,["new"]=true}
C.libraries["InstanceHandle"]={["new"]=true}
C.libraries["NumberRange"]={["new"]=true}
C.libraries["NumberSequence"]={["new"]=true}
C.libraries["NumberSequenceKeypoint"]={["new"]=true}
C.libraries["OverlapParams"]={["new"]=true}
C.libraries["Path2DControlPoint"]={["new"]=true}
C.libraries["PathWaypoint"]={["new"]=true}
C.libraries["PhysicalProperties"]={["new"]=true}
C.libraries["Random"]={["new"]=true}
C.libraries["Ray"]={["new"]=true}
C.libraries["RaycastParams"]={["new"]=true}
C.libraries["Rect"]={["new"]=true}
C.libraries["Region3"]={["new"]=true}
C.libraries["Region3int16"]={["new"]=true}
C.libraries["RotationCurveKey"]={["new"]=true}
C.libraries["Secret"]={}
C.libraries["SecurityCapabilities"]={["fromCurrent"]=true,["new"]=true}
C.libraries["SharedTable"]={["clear"]=true,["clone"]=true,["cloneAndFreeze"]=true,["increment"]=true,["isFrozen"]=true,["new"]=true,["size"]=true,["update"]=true}
C.libraries["TweenInfo"]={["new"]=true}
C.libraries["UDim"]={["new"]=true}
C.libraries["UDim2"]={["fromOffset"]=true,["fromScale"]=true,["new"]=true}
C.libraries["User"]={["fromId"]=true,["fromString"]=true}
C.libraries["ValueCurveKey"]={["new"]=true}
C.libraries["Vector2"]={["max"]=true,["min"]=true,["new"]=true,["one"]=true,["xAxis"]=true,["yAxis"]=true,["zero"]=true}
C.libraries["Vector2int16"]={["new"]=true}
C.libraries["Vector3"]={["FromAxis"]=true,["FromNormalId"]=true,["fromAxis"]=true,["fromNormalId"]=true,["max"]=true,["min"]=true,["new"]=true,["one"]=true,["xAxis"]=true,["yAxis"]=true,["zAxis"]=true,["zero"]=true}
C.libraries["Vector3int16"]={["new"]=true}
C.libraries["bit32"]={["arshift"]=true,["band"]=true,["bnot"]=true,["bor"]=true,["btest"]=true,["bxor"]=true,["countlz"]=true,["countrz"]=true,["extract"]=true,["lrotate"]=true,["lshift"]=true,["replace"]=true,["rrotate"]=true,["rshift"]=true}
C.libraries["buffer"]={["copy"]=true,["create"]=true,["fill"]=true,["fromstring"]=true,["len"]=true,["readbits"]=true,["readf32"]=true,["readf64"]=true,["readi16"]=true,["readi32"]=true,["readi8"]=true,["readstring"]=true,["readu16"]=true,["readu32"]=true,["readu8"]=true,["tostring"]=true,["writebits"]=true,["writef32"]=true,["writef64"]=true,["writei16"]=true,["writei32"]=true,["writei8"]=true,["writestring"]=true,["writeu16"]=true,["writeu32"]=true,["writeu8"]=true}
C.libraries["coroutine"]={["close"]=true,["create"]=true,["isyieldable"]=true,["resume"]=true,["running"]=true,["status"]=true,["wrap"]=true,["yield"]=true}
C.libraries["debug"]={["getmemorycategory"]=true,["info"]=true,["profilebegin"]=true,["profileend"]=true,["resetmemorycategory"]=true,["setmemorycategory"]=true,["traceback"]=true}
C.libraries["math"]={["abs"]=true,["acos"]=true,["asin"]=true,["atan"]=true,["atan2"]=true,["ceil"]=true,["clamp"]=true,["cos"]=true,["cosh"]=true,["deg"]=true,["exp"]=true,["floor"]=true,["fmod"]=true,["frexp"]=true,["ldexp"]=true,["log"]=true,["log10"]=true,["max"]=true,["min"]=true,["modf"]=true,["noise"]=true,["pow"]=true,["rad"]=true,["random"]=true,["randomseed"]=true,["round"]=true,["sign"]=true,["sin"]=true,["sinh"]=true,["sqrt"]=true,["tan"]=true,["tanh"]=true}
C.libraries["os"]={["clock"]=true,["date"]=true,["difftime"]=true,["time"]=true}
C.libraries["string"]={["byte"]=true,["char"]=true,["find"]=true,["format"]=true,["gmatch"]=true,["gsub"]=true,["len"]=true,["lower"]=true,["match"]=true,["pack"]=true,["packsize"]=true,["rep"]=true,["reverse"]=true,["split"]=true,["sub"]=true,["unpack"]=true,["upper"]=true}
C.libraries["table"]={["clear"]=true,["clone"]=true,["concat"]=true,["create"]=true,["find"]=true,["freeze"]=true,["getn"]=true,["insert"]=true,["isfrozen"]=true,["maxn"]=true,["move"]=true,["pack"]=true,["remove"]=true,["sort"]=true,["unpack"]=true}
C.libraries["task"]={["cancel"]=true,["defer"]=true,["delay"]=true,["desynchronize"]=true,["spawn"]=true,["synchronize"]=true,["wait"]=true}
C.libraries["utf8"]={["char"]=true,["charpattern"]=true,["codepoint"]=true,["codes"]=true,["graphemes"]=true,["len"]=true,["nfcnormalize"]=true,["nfdnormalize"]=true,["offset"]=true}
C.enums["AccessModifierType"]={["Allow"]=true,["Deny"]=true}
C.enums["AccessoryType"]={["Back"]=true,["DressSkirt"]=true,["Eyebrow"]=true,["Eyelash"]=true,["Face"]=true,["Front"]=true,["Hair"]=true,["Hat"]=true,["Jacket"]=true,["LeftShoe"]=true,["Neck"]=true,["Pants"]=true,["RightShoe"]=true,["Shirt"]=true,["Shorts"]=true,["Shoulder"]=true,["Sweater"]=true,["TShirt"]=true,["Unknown"]=true,["Waist"]=true}
C.enums["ActionOnAutoResumeSync"]={["DontResume"]=true,["KeepLocal"]=true,["KeepStudio"]=true}
C.enums["ActionOnStopSync"]={["AlwaysAsk"]=true,["DeleteLocalFiles"]=true,["KeepLocalFiles"]=true}
C.enums["ActionType"]={["Draw"]=true,["Lose"]=true,["Nothing"]=true,["Pause"]=true,["Win"]=true}
C.enums["ActivePayerStatus"]={["Casual50Percent"]=true,["Intermediate35Percent"]=true,["Lapsed"]=true,["Never"]=true,["Top15Percent"]=true,["Unknown"]=true}
C.enums["ActuatorRelativeTo"]={["Attachment0"]=true,["Attachment1"]=true,["World"]=true}
C.enums["ActuatorType"]={["Motor"]=true,["None"]=true,["Servo"]=true}
C.enums["AdAvailabilityResult"]={["DeviceIneligible"]=true,["ExperienceIneligible"]=true,["InternalError"]=true,["IsAvailable"]=true,["NoFill"]=true,["PlayerIneligible"]=true,["PublisherIneligible"]=true}
C.enums["AdEventType"]={["RewardedAdGrant"]=true,["RewardedAdLoaded"]=true,["RewardedAdUnloaded"]=true,["UserCompletedVideo"]=true,["VideoLoaded"]=true,["VideoRemoved"]=true}
C.enums["AdFormat"]={["RewardedVideo"]=true}
C.enums["AdShape"]={["HorizontalRectangle"]=true}
C.enums["AdTeleportMethod"]={["InGameMenuBackButton"]=true,["PortalForward"]=true,["UIBackButton"]=true,["Undefined"]=true}
C.enums["AdUIEventType"]={["AdLabelClicked"]=true,["CloseButtonClicked"]=true,["FullscreenButtonClicked"]=true,["PauseButtonClicked"]=true,["PauseEventTriggered"]=true,["PlayButtonClicked"]=true,["PlayEventTriggered"]=true,["VolumeButtonClicked"]=true,["WhyThisAdClicked"]=true}
C.enums["AdUIType"]={["Image"]=true,["None"]=true,["Video"]=true}
C.enums["AdUnitStatus"]={["Active"]=true,["Inactive"]=true}
C.enums["AdornCullingMode"]={["Automatic"]=true,["Never"]=true}
C.enums["AdornShading"]={["AlwaysOnTop"]=true,["Default"]=true,["Shaded"]=true,["XRay"]=true,["XRayShaded"]=true}
C.enums["AgeCheckStatus"]={["Checked"]=true,["Unchecked"]=true}
C.enums["AlignType"]={["AllAxes"]=true,["Parallel"]=true,["Perpendicular"]=true,["PrimaryAxisLookAt"]=true,["PrimaryAxisParallel"]=true,["PrimaryAxisPerpendicular"]=true}
C.enums["AlphaMode"]={["Opaque"]=true,["Overlay"]=true,["TintMask"]=true,["Transparency"]=true}
C.enums["AnalyticsCustomFieldKeys"]={["CustomField01"]=true,["CustomField02"]=true,["CustomField03"]=true}
C.enums["AnalyticsEconomyAction"]={["Acquire"]=true,["Default"]=true,["Spend"]=true}
C.enums["AnalyticsEconomyFlowType"]={["Sink"]=true,["Source"]=true}
C.enums["AnalyticsEconomyTransactionType"]={["ContextualPurchase"]=true,["Gameplay"]=true,["IAP"]=true,["Onboarding"]=true,["Shop"]=true,["TimedReward"]=true}
C.enums["AnalyticsLogLevel"]={["Debug"]=true,["Error"]=true,["Fatal"]=true,["Information"]=true,["Trace"]=true,["Warning"]=true}
C.enums["AnalyticsProgressionStatus"]={["Abandon"]=true,["Begin"]=true,["Complete"]=true,["Default"]=true,["Fail"]=true}
C.enums["AnalyticsProgressionType"]={["Complete"]=true,["Custom"]=true,["Fail"]=true,["Start"]=true}
C.enums["AnimatedImageScaleType"]={["Crop"]=true,["Fit"]=true,["Stretch"]=true,["Tile"]=true}
C.enums["AnimationClipFromVideoStatus"]={["Cancelled"]=true,["ErrorGeneric"]=true,["ErrorMultiplePeople"]=true,["ErrorNoPersonDetected"]=true,["ErrorUploadingVideo"]=true,["ErrorVideoTooLong"]=true,["ErrorVideoUnstable"]=true,["Initializing"]=true,["Pending"]=true,["Processing"]=true,["Success"]=true,["Timeout"]=true}
C.enums["AnimationNodeBlend2DInputMode"]={["Cartesian"]=true,["Polar"]=true}
C.enums["AnimationNodeBlendMode"]={["Add"]=true,["Over"]=true,["Subtract"]=true}
C.enums["AnimationNodeInterruptible"]={["Always"]=true,["Finished"]=true,["Trigger"]=true}
C.enums["AnimationNodePhaseSync"]={["Synced"]=true,["Unsynced"]=true}
C.enums["AnimationNodePlayMode"]={["Loop"]=true,["OnceAndHold"]=true,["OnceAndReset"]=true,["PingPong"]=true}
C.enums["AnimationNodeTransitionType"]={["CrossFade"]=true,["DeadBlend"]=true,["InertialBlend"]=true}
C.enums["AnimationNodeTransitionWhen"]={["BeforeFinished"]=true,["Finished"]=true}
C.enums["AnimationNodeType"]={["AddNode"]=true,["Blend1DNode"]=true,["Blend2DNode"]=true,["ClipNode"]=true,["CompositeNode"]=true,["GraphOutput"]=true,["InvalidNode"]=true,["MaskNode"]=true,["OneShotNode"]=true,["OverNode"]=true,["PrioritySelectNode"]=true,["RandomSequenceNode"]=true,["SelectNode"]=true,["SequenceNode"]=true,["SpeedNode"]=true,["StateMachineNode"]=true,["SubtractNode"]=true}
C.enums["AnimationNodeWaitFor"]={["Finished"]=true,["Trigger"]=true}
C.enums["AnimationPriority"]={["Action"]=true,["Action2"]=true,["Action3"]=true,["Action4"]=true,["Core"]=true,["Idle"]=true,["Movement"]=true}
C.enums["AnimationValueNodeType"]={["Expression"]=true,["FeatureMatching"]=true,["Invalid"]=true}
C.enums["AnimatorRetargetingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["AnnotationChannelContentPreference"]={["All"]=true,["None"]=true,["Unknown"]=true}
C.enums["AnnotationEditingMode"]={["None"]=true,["PlacingNew"]=true,["WritingNew"]=true}
C.enums["AnnotationPlaceContentPreference"]={["All"]=true,["MentionsAndReplies"]=true,["None"]=true,["Unknown"]=true}
C.enums["AnnotationRequestStatus"]={["ErrorInternalFailure"]=true,["ErrorModerated"]=true,["ErrorNotFound"]=true,["Loading"]=true,["Success"]=true}
C.enums["AnnotationRequestType"]={["Create"]=true,["Delete"]=true,["Edit"]=true,["Resolve"]=true,["Unknown"]=true}
C.enums["AntiAliasing"]={["Disabled"]=true,["Enabled"]=true}
C.enums["AppLifecycleManagerState"]={["Active"]=true,["Detached"]=true,["Hidden"]=true,["Inactive"]=true}
C.enums["AppShellActionType"]={["AvatarEditorPageLoaded"]=true,["CampaignPageLoaded"]=true,["GamePageLoaded"]=true,["HomePageInteractive"]=true,["HomePageLoaded"]=true,["None"]=true,["OpenApp"]=true,["ReadConversation"]=true,["TapAvatarTab"]=true,["TapCampaignPageTab"]=true,["TapChatTab"]=true,["TapConversationEntry"]=true,["TapGamePageTab"]=true,["TapHomePageTab"]=true}
C.enums["AppShellFeature"]={["AvatarEditor"]=true,["Chat"]=true,["GamePage"]=true,["HomePage"]=true,["Landing"]=true,["More"]=true,["None"]=true,["WatchPage"]=true}
C.enums["AppUpdateStatus"]={["Available"]=true,["AvailableBetaProgram"]=true,["AvailableBoundChannel"]=true,["Failed"]=true,["NotAvailable"]=true,["NotSupported"]=true,["Unknown"]=true}
C.enums["ApplyShadowMode"]={["Shape"]=true,["Text"]=true}
C.enums["ApplyStrokeMode"]={["Border"]=true,["Contextual"]=true}
C.enums["AspectType"]={["FitWithinMaxSize"]=true,["ScaleWithParentSize"]=true}
C.enums["AssetCreatorType"]={["Group"]=true,["User"]=true}
C.enums["AssetFetchStatus"]={["Failure"]=true,["Loading"]=true,["None"]=true,["Success"]=true,["TimedOut"]=true}
C.enums["AssetRepresentation"]={["FullLength"]=true,["ShortPreview"]=true}
C.enums["AssetType"]={["AnimatedImage"]=true,["Animation"]=true,["Audio"]=true,["AvatarBackground"]=true,["BackAccessory"]=true,["Badge"]=true,["ClimbAnimation"]=true,["ComputeFunction"]=true,["DeathAnimation"]=true,["Decal"]=true,["DressSkirtAccessory"]=true,["DynamicHead"]=true,["EarAccessory"]=true,["EmoteAnimation"]=true,["EyeAccessory"]=true,["EyeMakeup"]=true,["EyebrowAccessory"]=true,["EyelashAccessory"]=true,["Face"]=true,["FaceAccessory"]=true,["FaceMakeup"]=true,["FallAnimation"]=true,["FontFamily"]=true,["FrontAccessory"]=true,["GamePass"]=true,["Gear"]=true,["HairAccessory"]=true,["Hat"]=true,["Head"]=true,["IdleAnimation"]=true,["Image"]=true,["JacketAccessory"]=true,["JumpAnimation"]=true,["LeftArm"]=true,["LeftLeg"]=true,["LeftShoeAccessory"]=true,["LipMakeup"]=true,["Lua"]=true,["Mesh"]=true,["MeshPart"]=true,["Model"]=true,["MoodAnimation"]=true,["NeckAccessory"]=true,["Package"]=true,["Pants"]=true,["PantsAccessory"]=true,["Place"]=true,["Plugin"]=true,["PoseAnimation"]=true,["RightArm"]=true,["RightLeg"]=true,["RightShoeAccessory"]=true,["RunAnimation"]=true,["Shirt"]=true,["ShirtAccessory"]=true,["ShortsAccessory"]=true,["ShoulderAccessory"]=true,["SpawnEffect"]=true,["SweaterAccessory"]=true,["SwimAnimation"]=true,["TShirt"]=true,["TShirtAccessory"]=true,["TextDocument"]=true,["Torso"]=true,["Video"]=true,["WaistAccessory"]=true,["WalkAnimation"]=true}
C.enums["AssetTypeVerification"]={["Always"]=true,["ClientOnly"]=true,["Default"]=true}
C.enums["AudioApiRollout"]={["Automatic"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["AudioCaptureMode"]={}
C.enums["AudioChannelLayout"]={["Mono"]=true,["Quad"]=true,["Stereo"]=true,["Surround_5"]=true,["Surround_5_1"]=true,["Surround_7_1"]=true,["Surround_7_1_4"]=true}
C.enums["AudioFilterType"]={["Bandpass"]=true,["HighShelf"]=true,["Highpass12dB"]=true,["Highpass24dB"]=true,["Highpass48dB"]=true,["LowShelf"]=true,["Lowpass12dB"]=true,["Lowpass24dB"]=true,["Lowpass48dB"]=true,["Lowpass6dB"]=true,["Notch"]=true,["Peak"]=true}
C.enums["AudioPositionType"]={["Instance"]=true,["Parent"]=true}
C.enums["AudioSampleFormat"]={["Float32"]=true,["Int16"]=true}
C.enums["AudioSimulationFidelity"]={["Automatic"]=true,["None"]=true}
C.enums["AudioSortType"]={["LongestToShortest"]=true,["MostUsed"]=true,["RecentlyCreated"]=true,["Relevance"]=true,["ShortestToLongest"]=true,["Trending"]=true}
C.enums["AudioSubType"]={["Music"]=true,["SoundEffect"]=true}
C.enums["AudioWindowSize"]={["Large"]=true,["Medium"]=true,["Small"]=true}
C.enums["AuthorityMode"]={["Automatic"]=true,["Server"]=true}
C.enums["AutoIndentRule"]={["Absolute"]=true,["Off"]=true,["Relative"]=true}
C.enums["AutomaticSize"]={["None"]=true,["X"]=true,["XY"]=true,["Y"]=true}
C.enums["AvatarAssetType"]={["AvatarBackground"]=true,["BackAccessory"]=true,["ClimbAnimation"]=true,["DressSkirtAccessory"]=true,["DynamicHead"]=true,["EmoteAnimation"]=true,["EyeMakeup"]=true,["EyebrowAccessory"]=true,["EyelashAccessory"]=true,["Face"]=true,["FaceAccessory"]=true,["FaceMakeup"]=true,["FallAnimation"]=true,["FrontAccessory"]=true,["Gear"]=true,["HairAccessory"]=true,["Hat"]=true,["Head"]=true,["IdleAnimation"]=true,["JacketAccessory"]=true,["JumpAnimation"]=true,["LeftArm"]=true,["LeftLeg"]=true,["LeftShoeAccessory"]=true,["LipMakeup"]=true,["MoodAnimation"]=true,["NeckAccessory"]=true,["Pants"]=true,["PantsAccessory"]=true,["RightArm"]=true,["RightLeg"]=true,["RightShoeAccessory"]=true,["RunAnimation"]=true,["Shirt"]=true,["ShirtAccessory"]=true,["ShortsAccessory"]=true,["ShoulderAccessory"]=true,["SpawnEffect"]=true,["SweaterAccessory"]=true,["SwimAnimation"]=true,["TShirt"]=true,["TShirtAccessory"]=true,["Torso"]=true,["WaistAccessory"]=true,["WalkAnimation"]=true}
C.enums["AvatarChatServiceFeature"]={["None"]=true,["PlaceAudio"]=true,["PlaceVideo"]=true,["UniverseAudio"]=true,["UniverseVideo"]=true,["UserAudio"]=true,["UserAudioEligible"]=true,["UserBanned"]=true,["UserVerifiedForVoice"]=true,["UserVideo"]=true,["UserVideoEligible"]=true}
C.enums["AvatarContextMenuOption"]={["Chat"]=true,["Emote"]=true,["Friend"]=true,["InspectMenu"]=true}
C.enums["AvatarEffectType"]={["None"]=true,["Spawn"]=true}
C.enums["AvatarGenerationError"]={["Canceled"]=true,["DownloadFailed"]=true,["JobNotFound"]=true,["None"]=true,["Offensive"]=true,["Timeout"]=true,["Unknown"]=true}
C.enums["AvatarItemType"]={["Asset"]=true,["Bundle"]=true}
C.enums["AvatarPromptResult"]={["Failed"]=true,["PermissionDenied"]=true,["Success"]=true}
C.enums["AvatarSettingsAccessoryLimitMethod"]={["PreviewRemove"]=true,["PreviewScale"]=true,["Remove"]=true,["Scale"]=true}
C.enums["AvatarSettingsAccessoryMode"]={["CustomLimit"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsAnimationClipsMode"]={["CustomClips"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsAnimationPacksMode"]={["PlayerChoice"]=true,["StandardR15"]=true,["StandardR6"]=true}
C.enums["AvatarSettingsAppearanceMode"]={["CustomBody"]=true,["CustomParts"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsBuildMode"]={["CustomBuild"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsCharacterControllerMode"]={["LegacyHumanoid"]=true,["LuaCharacterController"]=true}
C.enums["AvatarSettingsClothingMode"]={["CustomLimit"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsCollisionMode"]={["Default"]=true,["Legacy"]=true,["SingleCollider"]=true}
C.enums["AvatarSettingsCustomAccessoryMode"]={["CustomAccessories"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsCustomBodyType"]={["AvatarReference"]=true,["BundleId"]=true}
C.enums["AvatarSettingsCustomClothingMode"]={["CustomClothing"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsHitAndTouchDetectionMode"]={["UseCollider"]=true,["UseHitbox"]=true,["UseParts"]=true}
C.enums["AvatarSettingsJumpMode"]={["JumpHeight"]=true,["JumpPower"]=true}
C.enums["AvatarSettingsLegacyCollisionMode"]={["InnerBoxColliders"]=true,["R6Colliders"]=true}
C.enums["AvatarSettingsScaleMode"]={["CustomScale"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsTouchAndQueryDetectionMode"]={["UseCollider"]=true,["UseHitbox"]=true,["UseParts"]=true}
C.enums["AvatarThumbnailCustomizationType"]={["Closeup"]=true,["FullBody"]=true}
C.enums["AvatarUnificationMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["Axis"]={["X"]=true,["Y"]=true,["Z"]=true}
C.enums["BasicMeshPartShape"]={["Capsule"]=true,["Cone"]=true,["RoundedBox"]=true}
C.enums["BenefitType"]={["AvatarAsset"]=true,["AvatarBundle"]=true,["DeveloperProduct"]=true}
C.enums["BinType"]={["Clone"]=true,["GameTool"]=true,["Grab"]=true,["Hammer"]=true,["Script"]=true}
C.enums["BodyPart"]={["Head"]=true,["LeftArm"]=true,["LeftLeg"]=true,["RightArm"]=true,["RightLeg"]=true,["Torso"]=true}
C.enums["BodyPartR15"]={["Head"]=true,["LeftFoot"]=true,["LeftHand"]=true,["LeftLowerArm"]=true,["LeftLowerLeg"]=true,["LeftUpperArm"]=true,["LeftUpperLeg"]=true,["LowerTorso"]=true,["RightFoot"]=true,["RightHand"]=true,["RightLowerArm"]=true,["RightLowerLeg"]=true,["RightUpperArm"]=true,["RightUpperLeg"]=true,["RootPart"]=true,["Unknown"]=true,["UpperTorso"]=true}
C.enums["BorderMode"]={["Inset"]=true,["Middle"]=true,["Outline"]=true}
C.enums["BorderStrokePosition"]={["Center"]=true,["Inner"]=true,["Outer"]=true}
C.enums["BranchStatus"]={["Archived"]=true,["Draft"]=true,["Merged"]=true,["ReadyToMerge"]=true}
C.enums["BreakReason"]={["Error"]=true,["Other"]=true,["SpecialBreakpoint"]=true,["UserBreakpoint"]=true}
C.enums["BreakpointRemoveReason"]={["Requested"]=true,["ScriptChanged"]=true,["ScriptRemoved"]=true}
C.enums["BulkMoveMode"]={["FireAllEvents"]=true,["FireCFrameChanged"]=true}
C.enums["BundleType"]={["Animations"]=true,["BodyParts"]=true,["DynamicHead"]=true,["DynamicHeadAvatar"]=true,["Shoes"]=true}
C.enums["Button"]={["Dismount"]=true,["Jump"]=true}
C.enums["ButtonStyle"]={["Custom"]=true,["RobloxButton"]=true,["RobloxButtonDefault"]=true,["RobloxRoundButton"]=true,["RobloxRoundDefaultButton"]=true,["RobloxRoundDropdownButton"]=true}
C.enums["CageType"]={["Inner"]=true,["Outer"]=true}
C.enums["CameraMode"]={["Classic"]=true,["LockFirstPerson"]=true}
C.enums["CameraNavigationModel"]={["IndustryCompatible"]=true,["Roblox"]=true}
C.enums["CameraPanMode"]={["Classic"]=true,["EdgeBump"]=true}
C.enums["CameraRotateCursorLock"]={["BothModes"]=true,["FpsOnly"]=true,["Never"]=true}
C.enums["CameraSpeedAdjustBinding"]={["AltScroll"]=true,["None"]=true,["RmbScroll"]=true}
C.enums["CameraType"]={["Attach"]=true,["Custom"]=true,["Fixed"]=true,["Follow"]=true,["Orbital"]=true,["Scriptable"]=true,["Track"]=true,["Watch"]=true}
C.enums["CanCollaborateError"]={["AgeVerificationCountryBlocked"]=true,["Invalid"]=true,["None"]=true,["NotAgeVerified"]=true,["NotAuthorized"]=true,["NotFound"]=true,["OtherCollaboratorSettingsPreventTrust"]=true,["OtherUserCannotCollaborate"]=true,["OutsideAgeBucket"]=true,["OutsideAgeBucketTcPc"]=true,["OutsideOwnerAgeBucket"]=true,["PCBlock"]=true,["TooManyCollaborators"]=true}
C.enums["CaptureGalleryPermission"]={["ReadAndUpload"]=true}
C.enums["CaptureType"]={["Screenshot"]=true,["Video"]=true}
C.enums["CatalogCategoryFilter"]={["Collectibles"]=true,["CommunityCreations"]=true,["Featured"]=true,["None"]=true,["Premium"]=true,["Recommended"]=true}
C.enums["CatalogSortAggregation"]={["AllTime"]=true,["Past12Hours"]=true,["Past3Days"]=true,["PastDay"]=true,["PastMonth"]=true,["PastWeek"]=true}
C.enums["CatalogSortType"]={["Bestselling"]=true,["MostFavorited"]=true,["PriceHighToLow"]=true,["PriceLowToHigh"]=true,["RecentlyCreated"]=true,["Relevance"]=true}
C.enums["CellBlock"]={["CornerWedge"]=true,["HorizontalWedge"]=true,["InverseCornerWedge"]=true,["Solid"]=true,["VerticalWedge"]=true}
C.enums["CellMaterial"]={["Aluminum"]=true,["Asphalt"]=true,["BluePlastic"]=true,["Brick"]=true,["Cement"]=true,["CinderBlock"]=true,["Empty"]=true,["Gold"]=true,["Granite"]=true,["Grass"]=true,["Gravel"]=true,["Iron"]=true,["MossyStone"]=true,["RedPlastic"]=true,["Sand"]=true,["Water"]=true,["WoodLog"]=true,["WoodPlank"]=true}
C.enums["CellOrientation"]={["NegX"]=true,["NegZ"]=true,["X"]=true,["Z"]=true}
C.enums["CenterDialogType"]={["ModalDialog"]=true,["PlayerInitiatedDialog"]=true,["QuitDialog"]=true,["UnsolicitedDialog"]=true}
C.enums["CharacterControlMode"]={["Default"]=true,["Legacy"]=true,["LuaCharacterController"]=true,["NoCharacterController"]=true}
C.enums["ChatCallbackType"]={["OnClientFormattingMessage"]=true,["OnClientSendingMessage"]=true,["OnCreatingChatWindow"]=true,["OnServerReceivingMessage"]=true}
C.enums["ChatColor"]={["Blue"]=true,["Green"]=true,["Red"]=true,["White"]=true}
C.enums["ChatMode"]={["Menu"]=true,["TextAndMenu"]=true}
C.enums["ChatPrivacyMode"]={["AllUsers"]=true,["Friends"]=true,["NoOne"]=true}
C.enums["ChatRestrictionStatus"]={["NotRestricted"]=true,["Restricted"]=true,["Unknown"]=true}
C.enums["ChatStyle"]={["Bubble"]=true,["Classic"]=true,["ClassicAndBubble"]=true}
C.enums["ChatVersion"]={["LegacyChatService"]=true,["TextChatService"]=true}
C.enums["ClientAnimatorThrottlingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["CloseReason"]={["DeveloperShutdown"]=true,["DeveloperUpdate"]=true,["Moderation"]=true,["OutOfMemory"]=true,["RobloxMaintenance"]=true,["ServerEmpty"]=true,["Unknown"]=true}
C.enums["CollaboratorStatus"]={["Editing3D"]=true,["None"]=true,["PrivateScripting"]=true,["Scripting"]=true}
C.enums["CollisionFidelity"]={["Box"]=true,["Default"]=true,["Hull"]=true,["PreciseConvexDecomposition"]=true,["Tunable"]=true}
C.enums["CommandPermission"]={["LocalUser"]=true,["Plugin"]=true}
C.enums["CompileTarget"]={["Client"]=true,["CoreScript"]=true,["CoreScriptRaw"]=true,["Studio"]=true}
C.enums["CompletionAcceptanceBehavior"]={["Insert"]=true,["InsertOnEnterReplaceOnTab"]=true,["Replace"]=true,["ReplaceOnEnterInsertOnTab"]=true}
C.enums["CompletionItemKind"]={["Class"]=true,["Color"]=true,["Constant"]=true,["Constructor"]=true,["Enum"]=true,["EnumMember"]=true,["Event"]=true,["Field"]=true,["File"]=true,["Folder"]=true,["Function"]=true,["Interface"]=true,["Keyword"]=true,["Method"]=true,["Module"]=true,["Operator"]=true,["Property"]=true,["Reference"]=true,["Snippet"]=true,["Struct"]=true,["Text"]=true,["TypeParameter"]=true,["Unit"]=true,["Value"]=true,["Variable"]=true}
C.enums["CompletionItemTag"]={["AddParens"]=true,["ClientServerBoundaryViolation"]=true,["CommandLinePermissions"]=true,["Deprecated"]=true,["IncorrectIndexType"]=true,["Invalidated"]=true,["PluginPermissions"]=true,["PutCursorBeforeEnd"]=true,["PutCursorInParens"]=true,["RobloxPermissions"]=true,["TypeCorrect"]=true}
C.enums["CompletionTriggerKind"]={["Invoked"]=true,["TriggerCharacter"]=true,["TriggerForIncompleteCompletions"]=true}
C.enums["CompositeValueCurveType"]={["ColorHSV"]=true,["ColorRGB"]=true,["NumberRange"]=true,["Rect"]=true,["UDim"]=true,["UDim2"]=true,["Vector2"]=true,["Vector3"]=true}
C.enums["CompressionAlgorithm"]={["Zstd"]=true}
C.enums["ComputerCameraMovementMode"]={["CameraToggle"]=true,["Classic"]=true,["Default"]=true,["Follow"]=true,["Orbital"]=true}
C.enums["ComputerMovementMode"]={["ClickToMove"]=true,["Default"]=true,["KeyboardMouse"]=true}
C.enums["ConfigSnapshotErrorState"]={["LoadFailed"]=true,["None"]=true}
C.enums["ConnectionError"]={["AlreadyConnected"]=true,["AndroidAnticheatKick"]=true,["AndroidEmulatorKick"]=true,["AndroidRootedKick"]=true,["ConnectErrors"]=true,["ConnectionBanned"]=true,["DisconnectBadhash"]=true,["DisconnectBlockedIP"]=true,["DisconnectBySecurityPolicy"]=true,["DisconnectClientFailure"]=true,["DisconnectClientRequest"]=true,["DisconnectCloudEditKick"]=true,["DisconnectCollaboratorNotAgeVerified"]=true,["DisconnectCollaboratorOwnerActionRequired"]=true,["DisconnectCollaboratorPermissionRevoked"]=true,["DisconnectCollaboratorRequestedEviction"]=true,["DisconnectCollaboratorTooManyCollaborators"]=true,["DisconnectCollaboratorTrustedConnectionsRequired"]=true,["DisconnectCollaboratorTrustedConnectionsRequiredPC"]=true,["DisconnectCollaboratorUnderage"]=true,["DisconnectCollaboratorUnknownError"]=true,["DisconnectConnectionLost"]=true,["DisconnectDevMaintenance"]=true,["DisconnectDuplicatePlayer"]=true,["DisconnectDuplicateTicket"]=true,["DisconnectErrors"]=true,["DisconnectEvicted"]=true,["DisconnectHashTimeout"]=true,["DisconnectIdle"]=true,["DisconnectIllegalTeleport"]=true,["DisconnectLuaKick"]=true,["DisconnectModeratedGame"]=true,["DisconnectNewSecurityKeyMismatch"]=true,["DisconnectOnRemoteSysStats"]=true,["DisconnectOutOfMemoryKeepPlayingLeave"]=true,["DisconnectPlayerless"]=true,["DisconnectPrivateServerKickout"]=true,["DisconnectProtocolMismatch"]=true,["DisconnectRaknetErrors"]=true,["DisconnectReceivePacketError"]=true,["DisconnectReceivePacketStreamError"]=true,["DisconnectRejoin"]=true,["DisconnectRemoteAttestationBootValidationFailure"]=true,["DisconnectRemoteAttestationGeneralFailure"]=true,["DisconnectRemoteAttestationOSOutOfDate"]=true,["DisconnectRemoteAttestationTimeout"]=true,["DisconnectRemoteAttestationUnsupported"]=true,["DisconnectRobloxMaintenance"]=true,["DisconnectRomarkEndOfTest"]=true,["DisconnectSecurityKeyMismatch"]=true,["DisconnectSendPacketError"]=true,["DisconnectTimeout"]=true,["DisconnectTransportIoError"]=true,["DisconnectTransportIoInternetError"]=true,["DisconnectTransportNgtcp2Error"]=true,["DisconnectTransportProtocolError"]=true,["DisconnectTransportQuicError"]=true,["DisconnectTransportRnaError"]=true,["DisconnectVerboselyModeratedGame"]=true,["DisconnectWrongVersion"]=true,["DisconnectionNotification"]=true,["IPRecentlyConnected"]=true,["IncompatibleProtocolVersion"]=true,["InvalidPassword"]=true,["NetworkInternal"]=true,["NetworkMisbehavior"]=true,["NetworkSecurity"]=true,["NetworkSend"]=true,["NetworkTimeout"]=true,["NoFreeIncomingConnections"]=true,["OK"]=true,["OurSystemRequiresSecurity"]=true,["PhantomFreeze"]=true,["PlacelaunchAgeVerificationRequired"]=true,["PlacelaunchCollaborationCoreGated"]=true,["PlacelaunchCoreGated"]=true,["PlacelaunchCreatorBan"]=true,["PlacelaunchCustomMessage"]=true,["PlacelaunchDeviceBlock"]=true,["PlacelaunchDisabled"]=true,["PlacelaunchError"]=true,["PlacelaunchErrors"]=true,["PlacelaunchFlooded"]=true,["PlacelaunchGameEnded"]=true,["PlacelaunchGameFull"]=true,["PlacelaunchHashException"]=true,["PlacelaunchHashExpired"]=true,["PlacelaunchHttpError"]=true,["PlacelaunchOtherError"]=true,["PlacelaunchParentalApprovalRequired"]=true,["PlacelaunchPartyCannotFit"]=true,["PlacelaunchRestricted"]=true,["PlacelaunchUnauthorized"]=true,["PlacelaunchUserLeft"]=true,["PlacelaunchUserPrivacyUnauthorized"]=true,["PlacelaunchVipOwnerNotPresent"]=true,["PlayerRemoved"]=true,["ReplacementReady"]=true,["ReplicatorTimeout"]=true,["ScreentimeLockoutKick"]=true,["SecurityKeyMismatch"]=true,["ServerEmpty"]=true,["ServerOutOfMemory"]=true,["ServerShutdown"]=true,["TeleportErrors"]=true,["TeleportFailure"]=true,["TeleportFlooded"]=true,["TeleportGameEnded"]=true,["TeleportGameFull"]=true,["TeleportGameNotFound"]=true,["TeleportIsTeleporting"]=true,["TeleportUnauthorized"]=true,["TransportErrors"]=true,["Unknown"]=true}
C.enums["ConnectionState"]={["Connected"]=true,["Disconnected"]=true}
C.enums["ContentSourceType"]={["None"]=true,["Object"]=true,["Opaque"]=true,["Uri"]=true}
C.enums["ContextActionPriority"]={["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["ContextActionResult"]={["Pass"]=true,["Sink"]=true}
C.enums["ControlMode"]={["Classic"]=true,["MouseLockSwitch"]=true}
C.enums["CoreGuiType"]={["All"]=true,["AvatarSwitcher"]=true,["Backpack"]=true,["Captures"]=true,["Chat"]=true,["EmotesMenu"]=true,["ExperienceShop"]=true,["Health"]=true,["PlayerList"]=true,["SelfView"]=true}
C.enums["CreateAssetResult"]={["PermissionDenied"]=true,["Success"]=true,["Unknown"]=true,["UploadFailed"]=true}
C.enums["CreateContentResult"]={["PermissionDenied"]=true,["StorageLimitExceeded"]=true,["Success"]=true,["Unknown"]=true,["UploadFailed"]=true}
C.enums["CreateOutfitFailure"]={["InvalidName"]=true,["Other"]=true,["OutfitLimitReached"]=true}
C.enums["CreatorType"]={["Group"]=true,["User"]=true}
C.enums["CreatorTypeFilter"]={["All"]=true,["Group"]=true,["User"]=true}
C.enums["CurrencyType"]={["Default"]=true,["Robux"]=true,["Tix"]=true}
C.enums["CustomCameraMode"]={["Classic"]=true,["Default"]=true,["Follow"]=true}
C.enums["DataModelChangeType"]={["Add"]=true,["AddPackage"]=true,["Modify"]=true,["Remove"]=true}
C.enums["DataModelExtractorFileType"]={["FirstSlice"]=true,["NonFirstSlice"]=true,["PlaceFile"]=true}
C.enums["DataStoreRequestType"]={["GetAsync"]=true,["GetSortedAsync"]=true,["GetVersionAsync"]=true,["ListAsync"]=true,["OnUpdate"]=true,["OrderedList"]=true,["OrderedRead"]=true,["OrderedRemove"]=true,["OrderedWrite"]=true,["RemoveVersionAsync"]=true,["SetIncrementAsync"]=true,["SetIncrementSortedAsync"]=true,["StandardList"]=true,["StandardRead"]=true,["StandardRemove"]=true,["StandardWrite"]=true,["UpdateAsync"]=true}
C.enums["DebugBreakModeType"]={["Always"]=true,["Never"]=true,["Unhandled"]=true}
C.enums["DebuggerEndReason"]={["ClientRequest"]=true,["ConfigurationFailed"]=true,["Disconnected"]=true,["InvalidHost"]=true,["RpcError"]=true,["ServerProtocolMismatch"]=true,["ServerShutdown"]=true,["Timeout"]=true}
C.enums["DebuggerExceptionBreakMode"]={["Always"]=true,["Never"]=true,["Unhandled"]=true}
C.enums["DebuggerFrameType"]={["C"]=true,["Lua"]=true}
C.enums["DebuggerPauseReason"]={["Breakpoint"]=true,["Entrypoint"]=true,["Exception"]=true,["Requested"]=true,["SingleStep"]=true,["Unknown"]=true}
C.enums["DebuggerResumeType"]={["Resume"]=true,["StepInto"]=true,["StepOut"]=true,["StepOver"]=true}
C.enums["DebuggerStatus"]={["ConnectionClosed"]=true,["ConnectionLost"]=true,["InternalError"]=true,["InvalidArgument"]=true,["InvalidResponse"]=true,["InvalidState"]=true,["RpcError"]=true,["Success"]=true,["Timeout"]=true}
C.enums["DefaultScriptSyncFileType"]={["Lua"]=true,["Luau"]=true}
C.enums["DevCameraOcclusionMode"]={["Invisicam"]=true,["Zoom"]=true}
C.enums["DevComputerCameraMovementMode"]={["CameraToggle"]=true,["Classic"]=true,["Follow"]=true,["Orbital"]=true,["UserChoice"]=true}
C.enums["DevComputerMovementMode"]={["ClickToMove"]=true,["KeyboardMouse"]=true,["Scriptable"]=true,["UserChoice"]=true}
C.enums["DevTouchCameraMovementMode"]={["Classic"]=true,["Follow"]=true,["Orbital"]=true,["UserChoice"]=true}
C.enums["DevTouchMovementMode"]={["ClickToMove"]=true,["DPad"]=true,["DynamicThumbstick"]=true,["Scriptable"]=true,["Thumbpad"]=true,["Thumbstick"]=true,["UserChoice"]=true}
C.enums["DeveloperMemoryTag"]={["Animation"]=true,["BaseParts"]=true,["GeometryCSG"]=true,["GraphicsMeshParts"]=true,["GraphicsParticles"]=true,["GraphicsParts"]=true,["GraphicsSlimModels"]=true,["GraphicsSolidModels"]=true,["GraphicsSpatialHash"]=true,["GraphicsTerrain"]=true,["GraphicsTexture"]=true,["GraphicsTextureCharacter"]=true,["Gui"]=true,["HttpCache"]=true,["Instances"]=true,["Internal"]=true,["LuaHeap"]=true,["Navigation"]=true,["PhysicsCollision"]=true,["Script"]=true,["Signals"]=true,["Sounds"]=true,["StreamingSounds"]=true,["TerrainVoxels"]=true}
C.enums["DeviceFeatureType"]={["DeviceCapture"]=true,["InExperienceFAE"]=true}
C.enums["DeviceForm"]={["Console"]=true,["Desktop"]=true,["Phone"]=true,["Tablet"]=true,["VR"]=true}
C.enums["DeviceLevel"]={["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["DeviceSimulatorScalingMode"]={["ActualResolution"]=true,["FitToWindow"]=true,["ScaleToPhysicalSize"]=true}
C.enums["DeviceType"]={["Desktop"]=true,["Phone"]=true,["TV"]=true,["Tablet"]=true,["Unknown"]=true}
C.enums["DialogBehaviorType"]={["MultiplePlayers"]=true,["SinglePlayer"]=true}
C.enums["DialogPurpose"]={["Help"]=true,["Quest"]=true,["Shop"]=true}
C.enums["DialogTone"]={["Enemy"]=true,["Friendly"]=true,["Neutral"]=true}
C.enums["DigitsRigDescriptionSide"]={["Left"]=true,["None"]=true,["Right"]=true}
C.enums["DiscountType"]={["Uncategorized"]=true}
C.enums["DisplayScalingMode"]={["Default"]=true,["Legacy"]=true,["Responsive"]=true}
C.enums["DisplaySize"]={["Large"]=true,["Medium"]=true,["Small"]=true}
C.enums["DistanceAttenuationMode"]={["Custom"]=true,["Inverse"]=true,["InverseTapered"]=true,["Linear"]=true,["LinearSquared"]=true}
C.enums["DomainType"]={["Experience"]=true,["Global"]=true,["Group"]=true,["OAuth"]=true}
C.enums["DominantAxis"]={["Height"]=true,["Width"]=true}
C.enums["DraftStatusCode"]={["DraftCommitted"]=true,["DraftOutdated"]=true,["OK"]=true,["ScriptRemoved"]=true}
C.enums["DragDetectorDragStyle"]={["BestForDevice"]=true,["RotateAxis"]=true,["RotateTrackball"]=true,["Scriptable"]=true,["TranslateLine"]=true,["TranslateLineOrPlane"]=true,["TranslatePlane"]=true,["TranslatePlaneOrLine"]=true,["TranslateViewPlane"]=true}
C.enums["DragDetectorPermissionPolicy"]={["Everybody"]=true,["Nobody"]=true,["Scriptable"]=true}
C.enums["DragDetectorResponseStyle"]={["Custom"]=true,["Geometric"]=true,["Physical"]=true}
C.enums["DraggerCoordinateSpace"]={["Object"]=true,["World"]=true}
C.enums["DraggerMovementMode"]={["Geometric"]=true,["Physical"]=true}
C.enums["DraggingScrollBar"]={["Horizontal"]=true,["None"]=true,["Vertical"]=true}
C.enums["EasingDirection"]={["In"]=true,["InOut"]=true,["Out"]=true}
C.enums["EasingStyle"]={["Back"]=true,["Bezier"]=true,["Bounce"]=true,["Circular"]=true,["Cubic"]=true,["Elastic"]=true,["Exponential"]=true,["Linear"]=true,["Quad"]=true,["Quart"]=true,["Quint"]=true,["Sine"]=true,["Spring"]=true}
C.enums["EditableStatus"]={["Allowed"]=true,["Disallowed"]=true,["Unknown"]=true}
C.enums["ElasticBehavior"]={["Always"]=true,["Never"]=true,["WhenScrollable"]=true}
C.enums["EmitterPositionType"]={["Instance"]=true,["Parent"]=true}
C.enums["EngagementLevel"]={["High"]=true,["Inactive"]=true,["Low"]=true,["Medium"]=true,["Unknown"]=true}
C.enums["EngineFolder"]={["ClientSettings"]=true,["Logs"]=true,["Screenshots"]=true,["Videos"]=true}
C.enums["EnviromentalPhysicsThrottle"]={["Always"]=true,["DefaultAuto"]=true,["Disabled"]=true,["Skip16"]=true,["Skip2"]=true,["Skip4"]=true,["Skip8"]=true}
C.enums["ExperienceActivationStatus"]={["Active"]=true,["Lapsed"]=true,["New"]=true,["Reactivated"]=true,["Unknown"]=true}
C.enums["ExperienceAuthScope"]={["CreatorAssetsCreate"]=true,["DefaultScope"]=true}
C.enums["ExperienceEventStatus"]={["Active"]=true,["Cancelled"]=true,["Moderated"]=true,["Unknown"]=true,["Unpublished"]=true}
C.enums["ExperienceRatingResult"]={["Completed"]=true,["Dismissed"]=true,["Failed"]=true,["NotAllowed"]=true}
C.enums["ExperienceStateCaptureSelectionMode"]={["Default"]=true,["SafetyHighlightMode"]=true}
C.enums["ExperienceStateRecordingLoadMode"]={["ContiguousSlice"]=true,["NewReplay"]=true,["NoncontiguousSlice"]=true}
C.enums["ExperienceStateRecordingLoadSourceType"]={["File"]=true,["S3Url"]=true}
C.enums["ExperienceStateRecordingPlaybackMode"]={["Playing"]=true,["Rewinding"]=true,["Stopped"]=true,["Undefined"]=true}
C.enums["ExplosionType"]={["Craters"]=true,["NoCraters"]=true}
C.enums["ExternalEditorMode"]={["SystemDefault"]=true,["UserSelectedEditor"]=true}
C.enums["FACSDataLod"]={["LOD0"]=true,["LOD1"]=true,["LODCount"]=true}
C.enums["FacialAgeEstimationResultType"]={["Cancel"]=true,["Complete"]=true,["Error"]=true}
C.enums["FacialAnimationStreamingState"]={["Audio"]=true,["None"]=true,["Place"]=true,["Server"]=true,["Video"]=true}
C.enums["FacsActionUnit"]={["ChinRaiser"]=true,["ChinRaiserUpperLip"]=true,["Corrugator"]=true,["EyesLookDown"]=true,["EyesLookLeft"]=true,["EyesLookRight"]=true,["EyesLookUp"]=true,["FlatPucker"]=true,["Funneler"]=true,["JawDrop"]=true,["JawLeft"]=true,["JawRight"]=true,["LeftBrowLowerer"]=true,["LeftCheekPuff"]=true,["LeftCheekRaiser"]=true,["LeftDimpler"]=true,["LeftEyeClosed"]=true,["LeftEyeUpperLidRaiser"]=true,["LeftInnerBrowRaiser"]=true,["LeftLipCornerDown"]=true,["LeftLipCornerPuller"]=true,["LeftLipStretcher"]=true,["LeftLowerLipDepressor"]=true,["LeftNoseWrinkler"]=true,["LeftOuterBrowRaiser"]=true,["LeftUpperLipRaiser"]=true,["LipPresser"]=true,["LipsTogether"]=true,["LowerLipSuck"]=true,["MouthLeft"]=true,["MouthRight"]=true,["Pucker"]=true,["RightBrowLowerer"]=true,["RightCheekPuff"]=true,["RightCheekRaiser"]=true,["RightDimpler"]=true,["RightEyeClosed"]=true,["RightEyeUpperLidRaiser"]=true,["RightInnerBrowRaiser"]=true,["RightLipCornerDown"]=true,["RightLipCornerPuller"]=true,["RightLipStretcher"]=true,["RightLowerLipDepressor"]=true,["RightNoseWrinkler"]=true,["RightOuterBrowRaiser"]=true,["RightUpperLipRaiser"]=true,["TongueDown"]=true,["TongueOut"]=true,["TongueUp"]=true,["UpperLipSuck"]=true}
C.enums["FeatureChannelEncoding"]={["Float16"]=true,["Float32"]=true}
C.enums["FeatureMatchingSource"]={["Continuity"]=true,["Ignore"]=true,["Input"]=true}
C.enums["FeatureNormalization"]={["None"]=true,["StandardScore"]=true,["UnitL2"]=true}
C.enums["FeatureRestrictionAbuseVector"]={["Communication"]=true,["ExperienceChat"]=true}
C.enums["FeatureSelectionMode"]={["Nearest"]=true,["WeightedRandom"]=true}
C.enums["FeedbackType"]={["Feedback"]=true,["PlayerSupport"]=true}
C.enums["FieldOfViewMode"]={["Diagonal"]=true,["MaxAxis"]=true,["Vertical"]=true}
C.enums["FillDirection"]={["Horizontal"]=true,["Vertical"]=true}
C.enums["FilterErrorType"]={["BackslashNotEscapingAnything"]=true,["BadBespokeFilter"]=true,["BadName"]=true,["IncompleteOr"]=true,["IncompleteParenthesis"]=true,["InvalidDoubleStar"]=true,["InvalidTilde"]=true,["PropertyBadOperator"]=true,["PropertyDoesNotExist"]=true,["PropertyInvalidField"]=true,["PropertyInvalidValue"]=true,["PropertyUnsupportedFields"]=true,["PropertyUnsupportedProperty"]=true,["UnexpectedNameIndex"]=true,["UnexpectedToken"]=true,["UnfinishedBinaryOperator"]=true,["UnfinishedQuote"]=true,["UnknownBespokeFilter"]=true,["WildcardInProperty"]=true}
C.enums["FilterResult"]={["Accepted"]=true,["Rejected"]=true}
C.enums["FilterType"]={["Exclude"]=true,["Include"]=true}
C.enums["FinishRecordingOperation"]={["Append"]=true,["Cancel"]=true,["Commit"]=true}
C.enums["FluidFidelity"]={["Automatic"]=true,["UseCollisionGeometry"]=true,["UsePreciseGeometry"]=true}
C.enums["FluidForces"]={["Default"]=true,["Experimental"]=true}
C.enums["FollowTwistBoneAxisMode"]={["Follower"]=true,["Local"]=true,["StartToEndBone"]=true}
C.enums["Font"]={["AmaticSC"]=true,["Antique"]=true,["Arcade"]=true,["Arial"]=true,["ArialBold"]=true,["Arimo"]=true,["ArimoBold"]=true,["Bangers"]=true,["Bodoni"]=true,["BuilderSans"]=true,["BuilderSansBold"]=true,["BuilderSansExtraBold"]=true,["BuilderSansMedium"]=true,["Cartoon"]=true,["Code"]=true,["Creepster"]=true,["DenkOne"]=true,["Fantasy"]=true,["Fondamento"]=true,["FredokaOne"]=true,["Garamond"]=true,["Gotham"]=true,["GothamBlack"]=true,["GothamBold"]=true,["GothamMedium"]=true,["GrenzeGotisch"]=true,["Highway"]=true,["IndieFlower"]=true,["JosefinSans"]=true,["Jura"]=true,["Kalam"]=true,["Legacy"]=true,["LuckiestGuy"]=true,["Merriweather"]=true,["Michroma"]=true,["Nunito"]=true,["Oswald"]=true,["PatrickHand"]=true,["PermanentMarker"]=true,["Roboto"]=true,["RobotoCondensed"]=true,["RobotoMono"]=true,["Sarpanch"]=true,["SciFi"]=true,["SourceSans"]=true,["SourceSansBold"]=true,["SourceSansItalic"]=true,["SourceSansLight"]=true,["SourceSansSemibold"]=true,["SpecialElite"]=true,["TitilliumWeb"]=true,["Ubuntu"]=true,["Unknown"]=true}
C.enums["FontSize"]={["Size10"]=true,["Size11"]=true,["Size12"]=true,["Size14"]=true,["Size18"]=true,["Size24"]=true,["Size28"]=true,["Size32"]=true,["Size36"]=true,["Size42"]=true,["Size48"]=true,["Size60"]=true,["Size8"]=true,["Size9"]=true,["Size96"]=true}
C.enums["FontStyle"]={["Italic"]=true,["Normal"]=true}
C.enums["FontWeight"]={["Bold"]=true,["ExtraBold"]=true,["ExtraLight"]=true,["Heavy"]=true,["Light"]=true,["Medium"]=true,["Regular"]=true,["SemiBold"]=true,["Thin"]=true}
C.enums["ForceLimitMode"]={["Magnitude"]=true,["PerAxis"]=true}
C.enums["FormFactor"]={["Brick"]=true,["Custom"]=true,["Plate"]=true,["Symmetric"]=true}
C.enums["FrameStyle"]={["ChatBlue"]=true,["ChatGreen"]=true,["ChatRed"]=true,["Custom"]=true,["DropShadow"]=true,["RobloxRound"]=true,["RobloxSquare"]=true}
C.enums["FramerateManagerMode"]={["Automatic"]=true,["Off"]=true,["On"]=true}
C.enums["FriendRequestEvent"]={["Accept"]=true,["Deny"]=true,["Issue"]=true,["Revoke"]=true}
C.enums["FriendStatus"]={["Friend"]=true,["FriendRequestReceived"]=true,["FriendRequestSent"]=true,["NotFriend"]=true,["Unknown"]=true}
C.enums["FriendsCallingEndReason"]={["Canceled"]=true,["Declined"]=true,["Failed"]=true,["LocalHangup"]=true,["Missed"]=true,["NoReason"]=true,["None"]=true,["RemoteHangup"]=true}
C.enums["FriendsCallingParticipantErrors"]={["ConnectionFailed"]=true,["None"]=true,["PermissionDenied"]=true,["PublishFailed"]=true,["Unknown"]=true}
C.enums["FriendsCallingParticipantLeaveReason"]={["Declined"]=true,["Failed"]=true,["Hangup"]=true,["Missed"]=true,["None"]=true,["Removed"]=true,["TimedOut"]=true}
C.enums["FriendsCallingParticipantStatus"]={["Declined"]=true,["Ineligible"]=true,["Invited"]=true,["Joined"]=true,["Left"]=true,["Muted"]=true,["Removed"]=true,["Ringing"]=true,["TimedOut"]=true}
C.enums["FriendsCallingPhase"]={["Active"]=true,["Ended"]=true,["Idle"]=true,["Ringing"]=true}
C.enums["FrustumStreamingMode"]={["Automatic"]=true,["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["FunctionalTestResult"]={["Error"]=true,["Passed"]=true,["Warning"]=true}
C.enums["GameAvatarType"]={["PlayerChoice"]=true,["R15"]=true,["R6"]=true}
C.enums["GameDownloadPhase"]={["CheckingGuards"]=true,["Downloading"]=true,["FetchingManifest"]=true}
C.enums["GameDownloadResult"]={["Cancelled"]=true,["LowPowerMode"]=true,["ManifestUnavailable"]=true,["Moderated"]=true,["NetworkError"]=true,["NetworkMetered"]=true,["NotEnoughSpace"]=true,["NotOnWiFi"]=true,["Success"]=true}
C.enums["GameDownloadStartResult"]={["AlreadyDownloading"]=true,["GameDownloadInProgress"]=true,["LowPowerMode"]=true,["NetworkMetered"]=true,["NotOnWiFi"]=true,["Started"]=true}
C.enums["GamepadType"]={["PS4"]=true,["PS5"]=true,["Unknown"]=true,["XboxOne"]=true}
C.enums["GearGenreSetting"]={["AllGenres"]=true,["MatchingGenreOnly"]=true}
C.enums["GearType"]={["BuildingTools"]=true,["Explosives"]=true,["MeleeWeapons"]=true,["MusicalInstruments"]=true,["NavigationEnhancers"]=true,["PowerUps"]=true,["RangedWeapons"]=true,["SocialItems"]=true,["Transport"]=true}
C.enums["GenerateMomentTextResult"]={["Failed"]=true,["Filtered"]=true,["Pending"]=true,["Success"]=true}
C.enums["Genre"]={["Adventure"]=true,["All"]=true,["Fantasy"]=true,["Funny"]=true,["Ninja"]=true,["Pirate"]=true,["Scary"]=true,["SciFi"]=true,["SkatePark"]=true,["Sports"]=true,["TownAndCity"]=true,["Tutorial"]=true,["War"]=true,["WildWest"]=true}
C.enums["GradientTileMode"]={["Clamp"]=true,["Mirror"]=true,["Repeat"]=true}
C.enums["GradientType"]={["Conical"]=true,["Elliptical"]=true,["Linear"]=true,["Radial"]=true}
C.enums["GraphicsMode"]={["Automatic"]=true,["Direct3D11"]=true,["Metal"]=true,["NoGraphics"]=true,["OpenGL"]=true,["Vulkan"]=true}
C.enums["GraphicsOptimizationMode"]={["Balanced"]=true,["Performance"]=true,["Quality"]=true}
C.enums["GroupMembershipStatus"]={["AlreadyMember"]=true,["JoinRequestPending"]=true,["Joined"]=true,["None"]=true}
C.enums["GuiNavigationDirection"]={["Backward"]=true,["Down"]=true,["Forward"]=true,["Left"]=true,["None"]=true,["Right"]=true,["Up"]=true}
C.enums["GuiState"]={["Hover"]=true,["Idle"]=true,["NonInteractable"]=true,["Press"]=true}
C.enums["GuiType"]={["Core"]=true,["CoreBillboards"]=true,["Custom"]=true,["CustomBillboards"]=true,["PlayerNameplates"]=true}
C.enums["HandlesStyle"]={["Movement"]=true,["Resize"]=true}
C.enums["HapticEffectType"]={["Custom"]=true,["GameplayCollision"]=true,["GameplayExplosion"]=true,["UIClick"]=true,["UIHover"]=true,["UINotification"]=true}
C.enums["HashAlgorithm"]={["Blake2b"]=true,["Blake3"]=true,["Md5"]=true,["Sha1"]=true,["Sha256"]=true}
C.enums["HighlightDepthMode"]={["AlwaysOnTop"]=true,["Occluded"]=true}
C.enums["HorizontalAlignment"]={["Center"]=true,["Left"]=true,["Right"]=true}
C.enums["HoverAnimateSpeed"]={["Fast"]=true,["Medium"]=true,["Slow"]=true,["VeryFast"]=true,["VerySlow"]=true}
C.enums["HttpCachePolicy"]={["DataOnly"]=true,["Default"]=true,["Full"]=true,["InternalRedirectRefresh"]=true,["None"]=true}
C.enums["HttpCompression"]={["Gzip"]=true,["None"]=true}
C.enums["HttpContentType"]={["ApplicationJson"]=true,["ApplicationUrlEncoded"]=true,["ApplicationXml"]=true,["TextPlain"]=true,["TextXml"]=true}
C.enums["HttpError"]={["Aborted"]=true,["ConnectFail"]=true,["ConnectionClosed"]=true,["CreatorEnvironmentsNotSupportedByService"]=true,["DnsResolve"]=true,["InactivityTimeout"]=true,["InvalidRangeResponse"]=true,["InvalidRedirect"]=true,["InvalidUrl"]=true,["NetFail"]=true,["OK"]=true,["OutOfMemory"]=true,["ServerProtocolError"]=true,["SslConnectFail"]=true,["SslVerificationFail"]=true,["TimedOut"]=true,["TooManyOutstandingRequests"]=true,["TooManyRedirects"]=true,["Unknown"]=true}
C.enums["HttpRequestType"]={["Analytics"]=true,["Avatar"]=true,["Chat"]=true,["Default"]=true,["Localization"]=true,["MarketplaceService"]=true,["Players"]=true}
C.enums["HumanoidCollisionType"]={["InnerBox"]=true,["OuterBox"]=true}
C.enums["HumanoidDisplayDistanceType"]={["None"]=true,["Subject"]=true,["Viewer"]=true}
C.enums["HumanoidHealthDisplayType"]={["AlwaysOff"]=true,["AlwaysOn"]=true,["DisplayWhenDamaged"]=true}
C.enums["HumanoidRigType"]={["R15"]=true,["R6"]=true}
C.enums["HumanoidStateType"]={["Climbing"]=true,["Dead"]=true,["FallingDown"]=true,["Flying"]=true,["Freefall"]=true,["GettingUp"]=true,["Jumping"]=true,["Landed"]=true,["None"]=true,["Physics"]=true,["PlatformStanding"]=true,["Ragdoll"]=true,["Running"]=true,["RunningNoPhysics"]=true,["Seated"]=true,["StrafingNoPhysics"]=true,["Swimming"]=true}
C.enums["IKCollisionsMode"]={["IncludeContactedMechanisms"]=true,["NoCollisions"]=true,["OtherMechanismsAnchored"]=true}
C.enums["IKControlConstraintSupport"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["IKControlType"]={["LookAt"]=true,["Position"]=true,["Rotation"]=true,["Transform"]=true}
C.enums["IXPLoadingStatus"]={["ErrorConnection"]=true,["ErrorInvalidUser"]=true,["ErrorJsonParse"]=true,["ErrorTimedOut"]=true,["Initialized"]=true,["None"]=true,["Pending"]=true}
C.enums["ImageAlphaType"]={["Default"]=true,["LockCanvasAlpha"]=true,["LockCanvasColor"]=true}
C.enums["ImageCombineType"]={["Add"]=true,["AlphaBlend"]=true,["BlendSourceOver"]=true,["Darken"]=true,["Difference"]=true,["HardLight"]=true,["Lighten"]=true,["Multiply"]=true,["NormalMapBlend"]=true,["Overlay"]=true,["Overwrite"]=true,["Screen"]=true,["SoftLight"]=true,["Subtract"]=true}
C.enums["InOut"]={["Center"]=true,["Edge"]=true,["Inset"]=true}
C.enums["InfoType"]={["Asset"]=true,["Bundle"]=true,["GamePass"]=true,["Product"]=true,["Subscription"]=true}
C.enums["InitialDockState"]={["Bottom"]=true,["Float"]=true,["Left"]=true,["Right"]=true,["Top"]=true}
C.enums["InputActionType"]={["Bool"]=true,["CFrame"]=true,["Direction1D"]=true,["Direction2D"]=true,["Direction3D"]=true,["ViewportPosition"]=true}
C.enums["InputBindingType"]={["Automatic"]=true,["Scriptable"]=true}
C.enums["InputSink"]={["Activate"]=true,["All"]=true,["None"]=true}
C.enums["InputType"]={["Constant"]=true,["NoInput"]=true,["Sin"]=true}
C.enums["InstanceFileSyncStatus"]={["AncestorErrored"]=true,["Errored"]=true,["NotSynced"]=true,["SyncedAsDescendant"]=true,["SyncedAsRoot"]=true}
C.enums["IntentReplicability"]={}
C.enums["IntermediateMeshGenerationResult"]={["HighQualityMesh"]=true}
C.enums["InternalVideoUsage"]={["Default"]=true,["FeatureTileAd"]=true,["HomeCarousel"]=true,["InterstitialAd"]=true,["WatchPage"]=true}
C.enums["InterpolationThrottlingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["InviteState"]={["Accepted"]=true,["Declined"]=true,["Missed"]=true,["Placed"]=true}
C.enums["ItemLineAlignment"]={["Automatic"]=true,["Center"]=true,["End"]=true,["Start"]=true,["Stretch"]=true}
C.enums["JoinSource"]={["CreatedItemAttribution"]=true}
C.enums["JointCreationMode"]={["All"]=true,["None"]=true,["Surface"]=true}
C.enums["KeyCode"]={["A"]=true,["Ampersand"]=true,["Asterisk"]=true,["At"]=true,["B"]=true,["BackSlash"]=true,["Backquote"]=true,["Backspace"]=true,["Break"]=true,["ButtonA"]=true,["ButtonB"]=true,["ButtonBack"]=true,["ButtonCenter"]=true,["ButtonDown"]=true,["ButtonL1"]=true,["ButtonL2"]=true,["ButtonL3"]=true,["ButtonLeft"]=true,["ButtonR1"]=true,["ButtonR2"]=true,["ButtonR3"]=true,["ButtonRight"]=true,["ButtonSelect"]=true,["ButtonStart"]=true,["ButtonUp"]=true,["ButtonX"]=true,["ButtonY"]=true,["C"]=true,["CapsLock"]=true,["Caret"]=true,["Clear"]=true,["Colon"]=true,["Comma"]=true,["Compose"]=true,["D"]=true,["DPadDown"]=true,["DPadLeft"]=true,["DPadRight"]=true,["DPadUp"]=true,["Delete"]=true,["Dollar"]=true,["Down"]=true,["E"]=true,["Eight"]=true,["End"]=true,["Equals"]=true,["Escape"]=true,["Euro"]=true,["F"]=true,["F1"]=true,["F10"]=true,["F11"]=true,["F12"]=true,["F13"]=true,["F14"]=true,["F15"]=true,["F2"]=true,["F3"]=true,["F4"]=true,["F5"]=true,["F6"]=true,["F7"]=true,["F8"]=true,["F9"]=true,["Five"]=true,["Four"]=true,["G"]=true,["Gravity"]=true,["GreaterThan"]=true,["H"]=true,["Hash"]=true,["Help"]=true,["Home"]=true,["I"]=true,["Insert"]=true,["J"]=true,["K"]=true,["KeypadDivide"]=true,["KeypadEight"]=true,["KeypadEnter"]=true,["KeypadEquals"]=true,["KeypadFive"]=true,["KeypadFour"]=true,["KeypadMinus"]=true,["KeypadMultiply"]=true,["KeypadNine"]=true,["KeypadOne"]=true,["KeypadPeriod"]=true,["KeypadPlus"]=true,["KeypadSeven"]=true,["KeypadSix"]=true,["KeypadThree"]=true,["KeypadTwo"]=true,["KeypadZero"]=true,["L"]=true,["Left"]=true,["LeftAlt"]=true,["LeftBracket"]=true,["LeftControl"]=true,["LeftCurly"]=true,["LeftMeta"]=true,["LeftParenthesis"]=true,["LeftShift"]=true,["LeftSuper"]=true,["LessThan"]=true,["LinearAcceleration"]=true,["M"]=true,["Menu"]=true,["Minus"]=true,["Mode"]=true,["MouseBackButton"]=true,["MouseDelta"]=true,["MouseLeftButton"]=true,["MouseMiddleButton"]=true,["MouseNoButton"]=true,["MousePosition"]=true,["MouseRightButton"]=true,["MouseWheel"]=true,["MouseX"]=true,["MouseY"]=true,["N"]=true,["Nine"]=true,["None"]=true,["NumLock"]=true,["O"]=true,["One"]=true,["P"]=true,["PageDown"]=true,["PageUp"]=true,["Pause"]=true,["Percent"]=true,["Period"]=true,["Pipe"]=true,["PitchRate"]=true,["PitchTilt"]=true,["Plus"]=true,["Power"]=true,["Print"]=true,["Q"]=true,["Question"]=true,["Quote"]=true,["QuotedDouble"]=true,["R"]=true,["Return"]=true,["Right"]=true,["RightAlt"]=true,["RightBracket"]=true,["RightControl"]=true,["RightCurly"]=true,["RightMeta"]=true,["RightParenthesis"]=true,["RightShift"]=true,["RightSuper"]=true,["RollRate"]=true,["RollTilt"]=true,["RotationRate"]=true,["S"]=true,["ScrollLock"]=true,["Semicolon"]=true,["Seven"]=true,["Six"]=true,["Slash"]=true,["Space"]=true,["SpatialOrientation"]=true,["SysReq"]=true,["T"]=true,["Tab"]=true,["Three"]=true,["Thumbstick1"]=true,["Thumbstick1Down"]=true,["Thumbstick1Left"]=true,["Thumbstick1Right"]=true,["Thumbstick1Up"]=true,["Thumbstick2"]=true,["Thumbstick2Down"]=true,["Thumbstick2Left"]=true,["Thumbstick2Right"]=true,["Thumbstick2Up"]=true,["Tilde"]=true,["TouchDelta"]=true,["TouchPinch"]=true,["TouchPosition"]=true,["TrackpadPan"]=true,["TrackpadPinch"]=true,["Two"]=true,["U"]=true,["Underscore"]=true,["Undo"]=true,["Up"]=true,["V"]=true,["W"]=true,["World0"]=true,["World1"]=true,["World10"]=true,["World11"]=true,["World12"]=true,["World13"]=true,["World14"]=true,["World15"]=true,["World16"]=true,["World17"]=true,["World18"]=true,["World19"]=true,["World2"]=true,["World20"]=true,["World21"]=true,["World22"]=true,["World23"]=true,["World24"]=true,["World25"]=true,["World26"]=true,["World27"]=true,["World28"]=true,["World29"]=true,["World3"]=true,["World30"]=true,["World31"]=true,["World32"]=true,["World33"]=true,["World34"]=true,["World35"]=true,["World36"]=true,["World37"]=true,["World38"]=true,["World39"]=true,["World4"]=true,["World40"]=true,["World41"]=true,["World42"]=true,["World43"]=true,["World44"]=true,["World45"]=true,["World46"]=true,["World47"]=true,["World48"]=true,["World49"]=true,["World5"]=true,["World50"]=true,["World51"]=true,["World52"]=true,["World53"]=true,["World54"]=true,["World55"]=true,["World56"]=true,["World57"]=true,["World58"]=true,["World59"]=true,["World6"]=true,["World60"]=true,["World61"]=true,["World62"]=true,["World63"]=true,["World64"]=true,["World65"]=true,["World66"]=true,["World67"]=true,["World68"]=true,["World69"]=true,["World7"]=true,["World70"]=true,["World71"]=true,["World72"]=true,["World73"]=true,["World74"]=true,["World75"]=true,["World76"]=true,["World77"]=true,["World78"]=true,["World79"]=true,["World8"]=true,["World80"]=true,["World81"]=true,["World82"]=true,["World83"]=true,["World84"]=true,["World85"]=true,["World86"]=true,["World87"]=true,["World88"]=true,["World89"]=true,["World9"]=true,["World90"]=true,["World91"]=true,["World92"]=true,["World93"]=true,["World94"]=true,["World95"]=true,["X"]=true,["Y"]=true,["YawRate"]=true,["Z"]=true,["Zero"]=true}
C.enums["KeyCodeStringFormat"]={["Abbreviated"]=true,["Default"]=true}
C.enums["KeyInterpolationMode"]={["Constant"]=true,["Cubic"]=true,["Linear"]=true}
C.enums["KeywordFilterType"]={["Exclude"]=true,["Include"]=true}
C.enums["KnownWindow"]={["Main"]=true}
C.enums["LeftRight"]={["Center"]=true,["Left"]=true,["Right"]=true}
C.enums["LexemeType"]={["And"]=true,["Colon"]=true,["Dot"]=true,["DoubleStar"]=true,["Eof"]=true,["Equal"]=true,["GreaterThan"]=true,["GreaterThanEqual"]=true,["LeftParenthesis"]=true,["LessThan"]=true,["LessThanEqual"]=true,["Name"]=true,["Number"]=true,["Or"]=true,["QuotedString"]=true,["ReservedSpecial"]=true,["RightParenthesis"]=true,["Star"]=true,["TildeEqual"]=true}
C.enums["LightAttenuationMode"]={["Legacy"]=true,["Realistic"]=true}
C.enums["LightingStyle"]={["Realistic"]=true,["Soft"]=true}
C.enums["Limb"]={["Head"]=true,["LeftArm"]=true,["LeftLeg"]=true,["RightArm"]=true,["RightLeg"]=true,["Torso"]=true,["Unknown"]=true}
C.enums["LineJoinMode"]={["Bevel"]=true,["Miter"]=true,["Round"]=true}
C.enums["ListDisplayMode"]={["Horizontal"]=true,["Vertical"]=true}
C.enums["ListenerLocation"]={["Camera"]=true,["Character"]=true,["Default"]=true,["None"]=true}
C.enums["ListenerPositionType"]={["Instance"]=true,["Parent"]=true}
C.enums["ListenerType"]={["CFrame"]=true,["Camera"]=true,["ObjectCFrame"]=true,["ObjectPosition"]=true}
C.enums["LiveEditingAtomicUpdateResponse"]={["FailureGuidNotFound"]=true,["FailureHashMismatch"]=true,["FailureOperationIllegal"]=true,["Success"]=true}
C.enums["LiveEditingBroadcastMessageType"]={["Error"]=true,["Normal"]=true,["Warning"]=true}
C.enums["LoadCharacterLayeredClothing"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["LoadDynamicHeads"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["LocationType"]={["Camera"]=true,["Character"]=true,["ObjectPosition"]=true}
C.enums["LuauTypeCheckMode"]={["Default"]=true,["NoCheck"]=true,["Nonstrict"]=true,["Strict"]=true}
C.enums["MakeupType"]={["Eye"]=true,["Face"]=true,["Lip"]=true}
C.enums["MarketplaceBulkPurchasePromptStatus"]={["Aborted"]=true,["Completed"]=true,["Error"]=true}
C.enums["MarketplaceItemPurchaseStatus"]={["AlreadyOwned"]=true,["InsufficientMembership"]=true,["InsufficientRobux"]=true,["NotAvailableForPurchaser"]=true,["NotForSale"]=true,["PlaceInvalid"]=true,["PriceMismatch"]=true,["PurchaserIsSeller"]=true,["QuantityLimitExceeded"]=true,["QuotaExceeded"]=true,["SoldOut"]=true,["Success"]=true,["SystemError"]=true}
C.enums["MarketplaceProductType"]={["AvatarAsset"]=true,["AvatarBundle"]=true}
C.enums["MarkupKind"]={["Markdown"]=true,["PlainText"]=true}
C.enums["MatchmakingType"]={["Default"]=true,["PlayStationOnly"]=true,["XboxOnly"]=true}
C.enums["Material"]={["Air"]=true,["Asphalt"]=true,["Basalt"]=true,["Brick"]=true,["Cardboard"]=true,["Carpet"]=true,["CeramicTiles"]=true,["ClayRoofTiles"]=true,["Cobblestone"]=true,["Concrete"]=true,["CorrodedMetal"]=true,["CrackedLava"]=true,["DiamondPlate"]=true,["Fabric"]=true,["Foil"]=true,["ForceField"]=true,["Glacier"]=true,["Glass"]=true,["Granite"]=true,["Grass"]=true,["Ground"]=true,["Ice"]=true,["LeafyGrass"]=true,["Leather"]=true,["Limestone"]=true,["Marble"]=true,["Metal"]=true,["Mud"]=true,["Neon"]=true,["Pavement"]=true,["Pebble"]=true,["Plaster"]=true,["Plastic"]=true,["Rock"]=true,["RoofShingles"]=true,["Rubber"]=true,["Salt"]=true,["Sand"]=true,["Sandstone"]=true,["Slate"]=true,["SmoothPlastic"]=true,["Snow"]=true,["Water"]=true,["Wood"]=true,["WoodPlanks"]=true}
C.enums["MaterialPattern"]={["Organic"]=true,["Regular"]=true}
C.enums["MembershipType"]={["BuildersClub"]=true,["None"]=true,["OutrageousBuildersClub"]=true,["Premium"]=true,["TurboBuildersClub"]=true}
C.enums["MemoryPressure"]={["Critical"]=true,["Normal"]=true,["Severe"]=true}
C.enums["MergeResolution"]={["Manual"]=true,["None"]=true,["UseSource"]=true,["UseTarget"]=true}
C.enums["MergeStatus"]={["Loading"]=true,["Merging"]=true,["None"]=true}
C.enums["MeshAttribute"]={["Color"]=true,["Face"]=true,["Normal"]=true,["UV"]=true,["Vertex"]=true}
C.enums["MeshPartDetailLevel"]={["DistanceBased"]=true,["Level00"]=true,["Level01"]=true,["Level02"]=true,["Level03"]=true,["Level04"]=true,["Level05"]=true,["Level06"]=true,["Level07"]=true,["Level08"]=true,["Level09"]=true}
C.enums["MeshPartHeadsAndAccessories"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["MeshScaleUnit"]={["CM"]=true,["Foot"]=true,["Inch"]=true,["MM"]=true,["Meter"]=true,["Stud"]=true}
C.enums["MeshType"]={["Brick"]=true,["CornerWedge"]=true,["Cylinder"]=true,["FileMesh"]=true,["Head"]=true,["ParallelRamp"]=true,["Prism"]=true,["Pyramid"]=true,["RightAngleRamp"]=true,["Sphere"]=true,["Torso"]=true,["Wedge"]=true}
C.enums["MessageType"]={["MessageError"]=true,["MessageInfo"]=true,["MessageOutput"]=true,["MessageWarning"]=true}
C.enums["MetadataFieldType"]={["Buffer"]=true,["CFrame"]=true,["ContentId"]=true,["Float32"]=true,["Float64"]=true,["Int32"]=true,["Int64"]=true,["TagMask32"]=true,["UInt16"]=true,["UInt32"]=true,["UInt64"]=true,["UInt8"]=true,["Vector2"]=true,["Vector3"]=true}
C.enums["ModelLevelOfDetail"]={["Automatic"]=true,["Disabled"]=true,["SLIM"]=true,["StreamingMesh"]=true}
C.enums["ModelStreamingBehavior"]={["Default"]=true,["Improved"]=true,["Legacy"]=true}
C.enums["ModelStreamingMode"]={["Atomic"]=true,["Default"]=true,["Nonatomic"]=true,["Persistent"]=true,["PersistentPerPlayer"]=true}
C.enums["ModerationResultCategory"]={["Borderline"]=true,["NoViolationDetected"]=true,["ViolationDetected"]=true}
C.enums["ModerationResultLabel"]={["Bullying"]=true,["Discrimination"]=true,["HighSeverity"]=true,["Other"]=true,["Profanity"]=true,["RomanticOrSexual"]=true,["Violence"]=true}
C.enums["ModerationStatus"]={["Invalid"]=true,["NotApplicable"]=true,["NotReviewed"]=true,["ReviewedApproved"]=true,["ReviewedRejected"]=true}
C.enums["ModifierKey"]={["Alt"]=true,["Ctrl"]=true,["Meta"]=true,["Shift"]=true}
C.enums["MouseBehavior"]={["Default"]=true,["LockCenter"]=true,["LockCurrentPosition"]=true}
C.enums["MoveState"]={["AirFree"]=true,["Coasting"]=true,["Pushing"]=true,["Stopped"]=true,["Stopping"]=true}
C.enums["MuteState"]={["Muted"]=true,["Unmuted"]=true}
C.enums["NameOcclusion"]={["EnemyOcclusion"]=true,["NoOcclusion"]=true,["OccludeAll"]=true}
C.enums["NegateOperationHiddenHistory"]={["NegatedIntersection"]=true,["NegatedUnion"]=true,["None"]=true}
C.enums["NetworkOwnership"]={["Automatic"]=true,["Manual"]=true,["OnContact"]=true}
C.enums["NetworkStatus"]={["Connected"]=true,["Disconnected"]=true,["Unknown"]=true}
C.enums["NoiseType"]={["SimplexGabor"]=true}
C.enums["NormalId"]={["Back"]=true,["Bottom"]=true,["Front"]=true,["Left"]=true,["Right"]=true,["Top"]=true}
C.enums["NotificationButtonType"]={["Primary"]=true,["Secondary"]=true}
C.enums["OperationType"]={["Intersection"]=true,["Null"]=true,["Primitive"]=true,["Subtraction"]=true,["Union"]=true}
C.enums["OrientationAlignmentMode"]={["OneAttachment"]=true,["TwoAttachment"]=true}
C.enums["OrthographicMode"]={["Diagonal"]=true,["Horizontal"]=true,["MaxAxis"]=true,["Vertical"]=true}
C.enums["OutfitSource"]={["All"]=true,["Created"]=true,["Purchased"]=true}
C.enums["OutfitType"]={["All"]=true,["Avatar"]=true,["DynamicHead"]=true,["Makeup"]=true,["Shoes"]=true}
C.enums["OutputLayoutMode"]={["Horizontal"]=true,["Vertical"]=true}
C.enums["OverrideMouseIconBehavior"]={["ForceHide"]=true,["ForceShow"]=true,["None"]=true}
C.enums["PackagePermission"]={["Edit"]=true,["NoAccess"]=true,["None"]=true,["Own"]=true,["Revoked"]=true,["UseView"]=true}
C.enums["PageMilestoneType"]={["FunctionallyReady"]=true,["Interactive"]=true,["SurfaceMounted"]=true,["SurfaceReady"]=true}
C.enums["PageType"]={["AvatarEditor"]=true,["AvatarMarketplace"]=true,["ExperienceDetail"]=true,["Party"]=true}
C.enums["PartType"]={["Ball"]=true,["Block"]=true,["Capsule"]=true,["CornerWedge"]=true,["Cylinder"]=true,["Wedge"]=true}
C.enums["ParticleEmitter2DEmissionMode"]={["BoundingBox"]=true,["Point"]=true}
C.enums["ParticleEmitterShape"]={["Box"]=true,["Cylinder"]=true,["Disc"]=true,["Sphere"]=true}
C.enums["ParticleEmitterShapeInOut"]={["InAndOut"]=true,["Inward"]=true,["Outward"]=true}
C.enums["ParticleEmitterShapeStyle"]={["Surface"]=true,["Volume"]=true}
C.enums["ParticleFlipbookLayout"]={["Custom"]=true,["Grid2x2"]=true,["Grid4x4"]=true,["Grid8x8"]=true,["None"]=true}
C.enums["ParticleFlipbookMode"]={["Loop"]=true,["OneShot"]=true,["PingPong"]=true,["Random"]=true}
C.enums["ParticleFlipbookTextureCompatible"]={["Compatible"]=true,["NotCompatible"]=true,["Unknown"]=true}
C.enums["ParticleOrientation"]={["FacingCamera"]=true,["FacingCameraWorldUp"]=true,["VelocityParallel"]=true,["VelocityPerpendicular"]=true}
C.enums["PathStatus"]={["ClosestNoPath"]=true,["ClosestOutOfRange"]=true,["FailFinishNotEmpty"]=true,["FailStartNotEmpty"]=true,["NoPath"]=true,["Success"]=true}
C.enums["PathWaypointAction"]={["Custom"]=true,["Jump"]=true,["Walk"]=true}
C.enums["PathfindingUseImprovedSearch"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["PeoplePageLayout"]={["Card"]=true,["List"]=true}
C.enums["PerformanceOverlayMode"]={["Decals"]=true,["Lights"]=true,["Overdraw"]=true,["Transparent"]=true}
C.enums["PermissionLevelShown"]={["Game"]=true,["Roblox"]=true,["RobloxGame"]=true,["RobloxScript"]=true,["Studio"]=true}
C.enums["PhysicalConstraintType"]={["AnimationConstraint"]=true,["Motor6D"]=true}
C.enums["PhysicsSimulationRate"]={["Fixed120Hz"]=true,["Fixed240Hz"]=true,["Fixed60Hz"]=true}
C.enums["PhysicsSteppingMethod"]={["Adaptive"]=true,["Default"]=true,["Fixed"]=true}
C.enums["PinExperienceStatus"]={["AlreadyExists"]=true,["Failure"]=true,["Success"]=true}
C.enums["PioneerSource"]={["DaveyBazooka"]=true,["Oof"]=true,["Roblox"]=true,["RobloxPioneerTest"]=true}
C.enums["PlaceContentPreference"]={["All"]=true,["MentionsAndReplies"]=true,["None"]=true,["Unknown"]=true}
C.enums["PlacePublishType"]={["None"]=true,["Publish"]=true,["Save"]=true}
C.enums["Platform"]={["Android"]=true,["AndroidTV"]=true,["BeOS"]=true,["Chromecast"]=true,["DOS"]=true,["IOS"]=true,["Linux"]=true,["MetaOS"]=true,["NX"]=true,["None"]=true,["OSX"]=true,["Ouya"]=true,["PS3"]=true,["PS4"]=true,["PS5"]=true,["SteamOS"]=true,["UWP"]=true,["Web"]=true,["WebOS"]=true,["WiiU"]=true,["Windows"]=true,["XBox360"]=true,["XBoxOne"]=true}
C.enums["PlaybackState"]={["Begin"]=true,["Cancelled"]=true,["Completed"]=true,["Delayed"]=true,["Paused"]=true,["Playing"]=true}
C.enums["PlayerActions"]={["CharacterBackward"]=true,["CharacterForward"]=true,["CharacterJump"]=true,["CharacterLeft"]=true,["CharacterRight"]=true}
C.enums["PlayerCharacterDestroyBehavior"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["PlayerChatType"]={["All"]=true,["Team"]=true,["Whisper"]=true}
C.enums["PlayerDeviceTrustDecision"]={["Accept"]=true,["Reject"]=true}
C.enums["PlayerDeviceTrustLevel"]={["Full"]=true,["None"]=true,["Pending"]=true,["Standard"]=true,["Unknown"]=true}
C.enums["PlayerExitReason"]={["CreatorKick"]=true,["PlatformKick"]=true,["Unknown"]=true}
C.enums["PlayerPlatformActivationStatus"]={["Active"]=true,["Lapsed"]=true,["New"]=true,["Reactivated"]=true,["Unknown"]=true}
C.enums["PlayerPlatformSpenderStatus"]={["Active"]=true,["OtherPayer"]=true,["Unknown"]=true}
C.enums["PlayerPresence"]={["Connected"]=true,["Loading"]=true}
C.enums["PluginConnectionTargetType"]={["Edit"]=true,["Test"]=true}
C.enums["PoseEasingDirection"]={["In"]=true,["InOut"]=true,["Out"]=true}
C.enums["PoseEasingStyle"]={["Bounce"]=true,["Constant"]=true,["Cubic"]=true,["CubicV2"]=true,["Elastic"]=true,["Linear"]=true}
C.enums["PositionAlignmentMode"]={["OneAttachment"]=true,["TwoAttachment"]=true}
C.enums["PredictionMode"]={["Automatic"]=true,["Off"]=true,["On"]=true}
C.enums["PredictionStatus"]={["Authoritative"]=true,["None"]=true,["Predicted"]=true}
C.enums["PredictiveStreamingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["PreferredInput"]={["Gamepad"]=true,["KeyboardAndMouse"]=true,["MicroGamepad"]=true,["Touch"]=true}
C.enums["PreferredTextSize"]={["Large"]=true,["Larger"]=true,["Largest"]=true,["Medium"]=true}
C.enums["PrefetchDownloadStatus"]={["Completed"]=true,["Failed"]=true,["InProgress"]=true,["NotStarted"]=true}
C.enums["PrimitiveType"]={["Ball"]=true,["Block"]=true,["CornerWedge"]=true,["Cylinder"]=true,["Null"]=true,["Wedge"]=true}
C.enums["PrivilegeType"]={["Admin"]=true,["Banned"]=true,["Member"]=true,["Owner"]=true,["Visitor"]=true}
C.enums["ProductLocationRestriction"]={["AllGames"]=true,["AllowedGames"]=true,["AvatarShop"]=true}
C.enums["ProductPurchaseChannel"]={["AdReward"]=true,["CommerceProduct"]=true,["ExperienceDetailsPage"]=true,["InExperience"]=true}
C.enums["ProductPurchaseDecision"]={["NotProcessedYet"]=true,["PurchaseGranted"]=true}
C.enums["ProjectionType"]={["Orthographic"]=true,["Perspective"]=true}
C.enums["PromptCreateAssetResult"]={["ModeratedName"]=true,["NoUserInput"]=true,["PermissionDenied"]=true,["PurchaseFailure"]=true,["Success"]=true,["Timeout"]=true,["TokenInvalid"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PromptCreateAvatarResult"]={["InvalidHumanoidDescription"]=true,["MaxOutfits"]=true,["ModeratedName"]=true,["NoUserInput"]=true,["PermissionDenied"]=true,["PurchaseFailure"]=true,["Success"]=true,["Timeout"]=true,["TokenInvalid"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PromptCreateOutfitResult"]={["CreationFailure"]=true,["NoUserInput"]=true,["PartialSuccess"]=true,["PermissionDenied"]=true,["Success"]=true,["Timeout"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true}
C.enums["PromptCreatePlatformContentResult"]={["ModeratedName"]=true,["NoUserInput"]=true,["PermissionDenied"]=true,["PurchaseFailure"]=true,["Success"]=true,["Timeout"]=true,["TokenInvalid"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PromptExperienceDetailsResult"]={["PromptClosed"]=true,["TeleportAttempted"]=true}
C.enums["PromptLinkSharingResult"]={["InvalidLaunchData"]=true,["PlayerLeft"]=true,["Success"]=true}
C.enums["PromptPublishAssetResult"]={["NoUserInput"]=true,["PermissionDenied"]=true,["Success"]=true,["Timeout"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PropertyStatus"]={["Error"]=true,["Ok"]=true,["Warning"]=true}
C.enums["ProximityPromptExclusivity"]={["AlwaysShow"]=true,["OneGlobally"]=true,["OnePerButton"]=true}
C.enums["ProximityPromptInputType"]={["Gamepad"]=true,["Keyboard"]=true,["Touch"]=true}
C.enums["ProximityPromptStyle"]={["Custom"]=true,["Default"]=true}
C.enums["PurchaseOption"]={["Permanent"]=true,["TimedOption"]=true}
C.enums["QualityLevel"]={["Automatic"]=true,["Level01"]=true,["Level02"]=true,["Level03"]=true,["Level04"]=true,["Level05"]=true,["Level06"]=true,["Level07"]=true,["Level08"]=true,["Level09"]=true,["Level10"]=true,["Level11"]=true,["Level12"]=true,["Level13"]=true,["Level14"]=true,["Level15"]=true,["Level16"]=true,["Level17"]=true,["Level18"]=true,["Level19"]=true,["Level20"]=true,["Level21"]=true}
C.enums["QueueDecision"]={["Commit"]=true,["Defer"]=true}
C.enums["R15CollisionType"]={["InnerBox"]=true,["OuterBox"]=true}
C.enums["RaycastFilterType"]={["Exclude"]=true,["Include"]=true}
C.enums["ReadCapturesFromGalleryResult"]={["NeedPermission"]=true,["Success"]=true}
C.enums["ReceiptDecision"]={["NotProcessedYet"]=true,["Processed"]=true}
C.enums["ReceiptType"]={["DeveloperProduct"]=true,["RobuxTransferReceiver"]=true,["RobuxTransferSender"]=true}
C.enums["RecommendationActionType"]={["AddReaction"]=true,["Comment"]=true,["Play"]=true,["Purchase"]=true,["RemoveReaction"]=true,["Report"]=true,["Share"]=true}
C.enums["RecommendationDepartureIntent"]={["Negative"]=true,["Neutral"]=true,["Positive"]=true}
C.enums["RecommendationImpressionType"]={["NotViewable"]=true,["View"]=true}
C.enums["RecommendationItemContentType"]={["Dynamic"]=true,["Interactive"]=true,["Static"]=true}
C.enums["RecommendationItemVisibility"]={["Private"]=true,["Public"]=true}
C.enums["RecommendationPreferenceTargetType"]={["CustomTag"]=true,["Universe"]=true,["User"]=true}
C.enums["RecommendationPreferenceType"]={["AddFollow"]=true,["AddMute"]=true,["RemoveFollow"]=true,["RemoveMute"]=true}
C.enums["RejectCharacterDeletions"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RenderFidelity"]={["Automatic"]=true,["Performance"]=true,["Precise"]=true}
C.enums["RenderPriority"]={["Camera"]=true,["Character"]=true,["First"]=true,["Input"]=true,["Last"]=true}
C.enums["RenderingCacheOptimizationMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RenderingTestComparisonMethod"]={["diff"]=true,["psnr"]=true}
C.enums["ReplicateInstanceDestroySetting"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["ReplicationMode"]={["Automatic"]=true,["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["ResamplerMode"]={["Default"]=true,["Pixelated"]=true}
C.enums["ReservedHighlightId"]={["Active"]=true,["Hover"]=true,["NegatedPart"]=true,["Selection"]=true,["Standard"]=true}
C.enums["RestPose"]={["Custom"]=true,["Default"]=true,["RotationsReset"]=true}
C.enums["RestPoseModel"]={["FromCustomClip"]=true,["FromRigInACE"]=true,["FromRigInFile"]=true,["FromRigInFileZeroedRotations"]=true}
C.enums["ReturnKeyType"]={["Default"]=true,["Done"]=true,["Go"]=true,["Next"]=true,["Search"]=true,["Send"]=true}
C.enums["ReverbType"]={["Alley"]=true,["Arena"]=true,["Auditorium"]=true,["Bathroom"]=true,["CarpettedHallway"]=true,["Cave"]=true,["City"]=true,["ConcertHall"]=true,["Forest"]=true,["GenericReverb"]=true,["Hallway"]=true,["Hangar"]=true,["LivingRoom"]=true,["Mountains"]=true,["NoReverb"]=true,["PaddedCell"]=true,["ParkingLot"]=true,["Plain"]=true,["Quarry"]=true,["Room"]=true,["SewerPipe"]=true,["StoneCorridor"]=true,["StoneRoom"]=true,["UnderWater"]=true}
C.enums["ReviewableContentState"]={["Completed"]=true,["Failed"]=true,["Pending"]=true}
C.enums["RibbonTool"]={["ColorPicker"]=true,["Group"]=true,["MaterialPicker"]=true,["Move"]=true,["None"]=true,["PivotEditor"]=true,["Rotate"]=true,["Scale"]=true,["Select"]=true,["Transform"]=true,["Ungroup"]=true}
C.enums["RigLabel"]={["Chest"]=true,["HeadBase"]=true,["Index1"]=true,["Index2"]=true,["Index3"]=true,["Invalid"]=true,["LeftAnkle"]=true,["LeftClavicle"]=true,["LeftElbow"]=true,["LeftHip"]=true,["LeftKnee"]=true,["LeftShoulder"]=true,["LeftToeBase"]=true,["LeftWrist"]=true,["Middle1"]=true,["Middle2"]=true,["Middle3"]=true,["Neck"]=true,["Pinky1"]=true,["Pinky2"]=true,["Pinky3"]=true,["RightAnkle"]=true,["RightClavicle"]=true,["RightElbow"]=true,["RightHip"]=true,["RightKnee"]=true,["RightShoulder"]=true,["RightToeBase"]=true,["RightWrist"]=true,["Ring1"]=true,["Ring2"]=true,["Ring3"]=true,["Root"]=true,["Spine"]=true,["Thumb1"]=true,["Thumb2"]=true,["Thumb3"]=true,["Waist"]=true}
C.enums["RigScale"]={["Default"]=true,["Rthro"]=true,["RthroNarrow"]=true}
C.enums["RigType"]={["Custom"]=true,["CustomHumanoid"]=true,["None"]=true,["R15"]=true}
C.enums["RobuxTransferEligibility"]={["Eligible"]=true,["ReceiverNotEligible"]=true,["SenderNotEligible"]=true,["Unknown"]=true}
C.enums["RollOffMode"]={["Inverse"]=true,["InverseTapered"]=true,["Linear"]=true,["LinearSquare"]=true}
C.enums["RolloutState"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RotationOrder"]={["XYZ"]=true,["XZY"]=true,["YXZ"]=true,["YZX"]=true,["ZXY"]=true,["ZYX"]=true}
C.enums["RotationType"]={["CameraRelative"]=true,["MovementRelative"]=true}
C.enums["RsvpStatus"]={["Going"]=true,["None"]=true,["NotGoing"]=true}
C.enums["RtlTextSupport"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RunContext"]={["Client"]=true,["Legacy"]=true,["Plugin"]=true,["Server"]=true}
C.enums["RunState"]={["Paused"]=true,["Running"]=true,["Stopped"]=true}
C.enums["RuntimeUndoBehavior"]={["Aggregate"]=true,["Hybrid"]=true,["Snapshot"]=true}
C.enums["SafeAreaCompatibility"]={["FullscreenExtension"]=true,["None"]=true}
C.enums["SalesTypeFilter"]={["All"]=true,["Collectibles"]=true,["Premium"]=true,["TimedOptions"]=true}
C.enums["SandboxedInstanceMode"]={["Default"]=true,["Experimental"]=true}
C.enums["SaveAvatarThumbnailCustomizationFailure"]={["BadDistanceScale"]=true,["BadFieldOfViewDeg"]=true,["BadThumbnailType"]=true,["BadYRotDeg"]=true,["Other"]=true,["Throttled"]=true}
C.enums["SaveFilter"]={["SaveAll"]=true,["SaveGame"]=true,["SaveWorld"]=true}
C.enums["SavedQualitySetting"]={["Automatic"]=true,["QualityLevel1"]=true,["QualityLevel10"]=true,["QualityLevel2"]=true,["QualityLevel3"]=true,["QualityLevel4"]=true,["QualityLevel5"]=true,["QualityLevel6"]=true,["QualityLevel7"]=true,["QualityLevel8"]=true,["QualityLevel9"]=true}
C.enums["ScaleType"]={["Crop"]=true,["Fit"]=true,["Slice"]=true,["Stretch"]=true,["Tile"]=true}
C.enums["ScopeCheckResult"]={["BackendError"]=true,["ConsentAccepted"]=true,["ConsentDenied"]=true,["InvalidArgument"]=true,["InvalidScopes"]=true,["NoUserInput"]=true,["Timeout"]=true,["UnexpectedError"]=true}
C.enums["ScreenInsets"]={["CoreUISafeInsets"]=true,["DeviceSafeInsets"]=true,["None"]=true,["TopbarSafeInsets"]=true}
C.enums["ScreenOrientation"]={["LandscapeLeft"]=true,["LandscapeRight"]=true,["LandscapeSensor"]=true,["Portrait"]=true,["Sensor"]=true}
C.enums["ScreenshotCaptureResult"]={["NoDeviceSupport"]=true,["NoSpaceOnDevice"]=true,["OtherError"]=true,["Success"]=true}
C.enums["ScriptScannerUpdateType"]={["Added"]=true,["Init"]=true,["Removed"]=true}
C.enums["ScriptStoppedReason"]={["Breakpoint"]=true,["Entry"]=true,["Exception"]=true,["Pause"]=true,["Step"]=true}
C.enums["ScriptVariableScope"]={["Global"]=true,["Local"]=true,["Upvalue"]=true}
C.enums["ScrollBarInset"]={["Always"]=true,["None"]=true,["ScrollBar"]=true}
C.enums["ScrollState"]={["Idle"]=true,["Scrolling"]=true}
C.enums["ScrollingDirection"]={["X"]=true,["XY"]=true,["Y"]=true}
C.enums["SecurityCapability"]={["AccessOutsideWrite"]=true,["Animation"]=true,["AssetCreateUpdate"]=true,["AssetManagement"]=true,["AssetRead"]=true,["AssetRequire"]=true,["Assistant"]=true,["Audio"]=true,["Avatar"]=true,["AvatarAppearance"]=true,["AvatarBehavior"]=true,["Basic"]=true,["CSG"]=true,["CapabilityControl"]=true,["Capture"]=true,["Chat"]=true,["Consequences"]=true,["CreateInstances"]=true,["DataStore"]=true,["DynamicGeneration"]=true,["Environment"]=true,["Groups"]=true,["Input"]=true,["InternalTest"]=true,["LegacySound"]=true,["LoadOwnedAsset"]=true,["LoadString"]=true,["LoadUnownedAsset"]=true,["LocalUser"]=true,["Logging"]=true,["Material"]=true,["Monetization"]=true,["Network"]=true,["Physics"]=true,["PlatformAvatarEditing"]=true,["Players"]=true,["Plugin"]=true,["PluginOrOpenCloud"]=true,["PromptExternalPurchase"]=true,["RemoteCommand"]=true,["RemoteEvent"]=true,["RobloxEngine"]=true,["RobloxScript"]=true,["RunClientScript"]=true,["RunServerScript"]=true,["ScriptGlobals"]=true,["SensitiveInput"]=true,["ServerCommunication"]=true,["Social"]=true,["Teleport"]=true,["UI"]=true,["Unassigned"]=true,["WritePlayer"]=true}
C.enums["SelectionBehavior"]={["Escape"]=true,["Stop"]=true}
C.enums["SelectionRenderMode"]={["Both"]=true,["BoundingBoxes"]=true,["Outlines"]=true}
C.enums["SelfViewPosition"]={["BottomLeft"]=true,["BottomRight"]=true,["LastPosition"]=true,["TopLeft"]=true,["TopRight"]=true}
C.enums["SensorMode"]={["ClassicFloor"]=true,["ClassicLadder"]=true,["Floor"]=true,["Ladder"]=true}
C.enums["SensorUpdateType"]={["Manual"]=true,["OnRead"]=true}
C.enums["SerializationFormat"]={["Binary"]=true,["Json"]=true,["Luau"]=true}
C.enums["ServerLiveEditingMode"]={["Disabled"]=true,["Enabled"]=true,["Uninitialized"]=true}
C.enums["ServiceVisibility"]={["Always"]=true,["Off"]=true,["WithChildren"]=true}
C.enums["Severity"]={["Error"]=true,["Hint"]=true,["Information"]=true,["Warning"]=true}
C.enums["ShowAdResult"]={["AdAlreadyShowing"]=true,["AdNotReady"]=true,["InsufficientMemory"]=true,["InternalError"]=true,["ShowCompleted"]=true,["ShowInterrupted"]=true}
C.enums["SignalBehavior"]={["AncestryDeferred"]=true,["Default"]=true,["Deferred"]=true,["Immediate"]=true}
C.enums["SimulationMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["SizeConstraint"]={["RelativeXX"]=true,["RelativeXY"]=true,["RelativeYY"]=true}
C.enums["SlimTintMode"]={["ContentId"]=true,["DataModelState"]=true,["LevelOfDetail"]=true,["MeshResourcePtr"]=true,["Meshes"]=true,["None"]=true,["TranscoderStatus"]=true}
C.enums["SlimTranscoderStatus"]={["Failed"]=true,["Succeeded"]=true,["Transcoding"]=true,["Unknown"]=true}
C.enums["SlimViewContext"]={["Editor"]=true,["ImGui"]=true,["Player"]=true}
C.enums["SolverConvergenceMetricType"]={["AlgorithmAgnostic"]=true,["IterationBased"]=true}
C.enums["SolverConvergenceVisualizationMode"]={["Disabled"]=true,["PerEdge"]=true,["PerIsland"]=true}
C.enums["SortDirection"]={["Ascending"]=true,["Descending"]=true}
C.enums["SortOrder"]={["Custom"]=true,["LayoutOrder"]=true,["Name"]=true}
C.enums["SpecialKey"]={["ChatHotkey"]=true,["End"]=true,["Home"]=true,["Insert"]=true,["PageDown"]=true,["PageUp"]=true}
C.enums["StartCorner"]={["BottomLeft"]=true,["BottomRight"]=true,["TopLeft"]=true,["TopRight"]=true}
C.enums["StateObjectFieldType"]={["Boolean"]=true,["CFrame"]=true,["Color3"]=true,["Float"]=true,["INVALID"]=true,["Instance"]=true,["Random"]=true,["Vector2"]=true,["Vector3"]=true}
C.enums["StateReferenceFrame"]={["CurrentState"]=true,["LastObservedState"]=true,["PreviousState"]=true}
C.enums["Status"]={["Confusion"]=true,["Poison"]=true}
C.enums["StepFrequency"]={["Hz1"]=true,["Hz10"]=true,["Hz15"]=true,["Hz30"]=true,["Hz5"]=true,["Hz60"]=true}
C.enums["StreamOutBehavior"]={["Default"]=true,["LowMemory"]=true,["Opportunistic"]=true}
C.enums["StreamingIntegrityMode"]={["Default"]=true,["Disabled"]=true,["MinimumRadiusPause"]=true,["PauseOutsideLoadedArea"]=true}
C.enums["StreamingPauseMode"]={["ClientPhysicsPause"]=true,["Default"]=true,["Disabled"]=true}
C.enums["StrokeSizingMode"]={["FixedSize"]=true,["ScaledSize"]=true}
C.enums["StudioAction"]={["ClearSelection"]=true,["Copy"]=true,["Cut"]=true,["DeleteSelected"]=true,["DuplicateSelection"]=true,["Paste"]=true,["Redo"]=true,["SelectAll"]=true,["Undo"]=true,["ZoomExtents"]=true}
C.enums["StudioCaptureBufferStatus"]={["Error"]=true,["NotStarted"]=true,["Pending"]=true,["Ready"]=true}
C.enums["StudioCaptureScreenshotFormat"]={["PNG"]=true,["RGBA8"]=true}
C.enums["StudioCloseMode"]={["CloseDoc"]=true,["CloseStudio"]=true,["LogOut"]=true,["None"]=true}
C.enums["StudioDataModelType"]={["Edit"]=true,["None"]=true,["PlayClient"]=true,["PlayServer"]=true,["Standalone"]=true}
C.enums["StudioPlaceUpdateFailureReason"]={["Other"]=true,["TeamCreateConflict"]=true}
C.enums["StudioScriptEditorColorCategories"]={["AICOOverlayButtonBackground"]=true,["AICOOverlayButtonBackgroundHover"]=true,["AICOOverlayButtonBackgroundPressed"]=true,["AICOOverlayText"]=true,["ActiveLine"]=true,["Background"]=true,["Bool"]=true,["Bracket"]=true,["Builtin"]=true,["Comment"]=true,["DebuggerCurrentLine"]=true,["DebuggerErrorLine"]=true,["Default"]=true,["DocViewCodeBackground"]=true,["Error"]=true,["FindSelectionBackground"]=true,["Function"]=true,["FunctionName"]=true,["Hint"]=true,["IndentationRuler"]=true,["Info"]=true,["Keyword"]=true,["Local"]=true,["LuauKeyword"]=true,["MatchingWordBackground"]=true,["MenuBackground"]=true,["MenuBorder"]=true,["MenuPrimaryText"]=true,["MenuScrollbarBackground"]=true,["MenuScrollbarHandle"]=true,["MenuSecondaryText"]=true,["MenuSelectedBackground"]=true,["MenuSelectedText"]=true,["Method"]=true,["Nil"]=true,["Number"]=true,["Operator"]=true,["Property"]=true,["ReviewableChangeAddedText"]=true,["ReviewableChangeRemovedText"]=true,["Ruler"]=true,["SelectionBackground"]=true,["SelectionText"]=true,["Self"]=true,["String"]=true,["TODO"]=true,["Type"]=true,["Warning"]=true,["Whitespace"]=true}
C.enums["StudioScriptEditorColorPresets"]={["Custom"]=true,["Extra1"]=true,["Extra2"]=true,["RobloxDefault"]=true}
C.enums["StudioStyleGuideColor"]={["AICOOverlayButtonBackground"]=true,["AICOOverlayButtonBackgroundHover"]=true,["AICOOverlayButtonBackgroundPressed"]=true,["AICOOverlayText"]=true,["AttributeCog"]=true,["Border"]=true,["BreakpointMarker"]=true,["BrightText"]=true,["Button"]=true,["ButtonBorder"]=true,["ButtonText"]=true,["CategoryItem"]=true,["ChatIncomingBgColor"]=true,["ChatIncomingTextColor"]=true,["ChatModeratedMessageColor"]=true,["ChatOutgoingBgColor"]=true,["ChatOutgoingTextColor"]=true,["CheckedFieldBackground"]=true,["CheckedFieldBorder"]=true,["CheckedFieldIndicator"]=true,["ColorPickerFrame"]=true,["CurrentMarker"]=true,["Dark"]=true,["DebuggerCurrentLine"]=true,["DebuggerErrorLine"]=true,["DialogButton"]=true,["DialogButtonBorder"]=true,["DialogButtonText"]=true,["DialogMainButton"]=true,["DialogMainButtonText"]=true,["DiffFilePathBackground"]=true,["DiffFilePathBorder"]=true,["DiffFilePathText"]=true,["DiffLineNum"]=true,["DiffLineNumAdditionBackground"]=true,["DiffLineNumDeletionBackground"]=true,["DiffLineNumHover"]=true,["DiffLineNumNoChangeBackground"]=true,["DiffLineNumSeparatorBackground"]=true,["DiffLineNumSeparatorBackgroundHover"]=true,["DiffTextAddition"]=true,["DiffTextAdditionBackground"]=true,["DiffTextDeletion"]=true,["DiffTextDeletionBackground"]=true,["DiffTextHunkInfo"]=true,["DiffTextNoChange"]=true,["DiffTextNoChangeBackground"]=true,["DiffTextSeparatorBackground"]=true,["DimmedText"]=true,["DocViewCodeBackground"]=true,["DropShadow"]=true,["Dropdown"]=true,["EmulatorBar"]=true,["EmulatorDropDown"]=true,["ErrorText"]=true,["FilterButtonAccent"]=true,["FilterButtonBorder"]=true,["FilterButtonBorderAlt"]=true,["FilterButtonChecked"]=true,["FilterButtonDefault"]=true,["FilterButtonHover"]=true,["GameSettingsTableItem"]=true,["GameSettingsTooltip"]=true,["HeaderSection"]=true,["InfoBarWarningBackground"]=true,["InfoBarWarningText"]=true,["InfoText"]=true,["InputFieldBackground"]=true,["InputFieldBorder"]=true,["Item"]=true,["Light"]=true,["LinkText"]=true,["MainBackground"]=true,["MainButton"]=true,["MainText"]=true,["Mid"]=true,["Midlight"]=true,["Notification"]=true,["OnboardingCover"]=true,["OnboardingHighlight"]=true,["OnboardingShadow"]=true,["RibbonButton"]=true,["RibbonTab"]=true,["RibbonTabTopBar"]=true,["ScriptBackground"]=true,["ScriptBool"]=true,["ScriptBracket"]=true,["ScriptBuiltInFunction"]=true,["ScriptComment"]=true,["ScriptEditorCurrentLine"]=true,["ScriptError"]=true,["ScriptFindSelectionBackground"]=true,["ScriptFunction"]=true,["ScriptFunctionName"]=true,["ScriptHint"]=true,["ScriptInformation"]=true,["ScriptKeyword"]=true,["ScriptLocal"]=true,["ScriptLuauKeyword"]=true,["ScriptMatchingWordSelectionBackground"]=true,["ScriptMethod"]=true,["ScriptNil"]=true,["ScriptNumber"]=true,["ScriptOperator"]=true,["ScriptProperty"]=true,["ScriptRuler"]=true,["ScriptSelectionBackground"]=true,["ScriptSelectionText"]=true,["ScriptSelf"]=true,["ScriptSideWidget"]=true,["ScriptString"]=true,["ScriptText"]=true,["ScriptTodo"]=true,["ScriptWarning"]=true,["ScriptWhitespace"]=true,["ScrollBar"]=true,["ScrollBarBackground"]=true,["SensitiveText"]=true,["Separator"]=true,["Shadow"]=true,["StatusBar"]=true,["SubText"]=true,["Tab"]=true,["TabBar"]=true,["TableItem"]=true,["Titlebar"]=true,["TitlebarText"]=true,["Tooltip"]=true,["ViewPortBackground"]=true,["WarningText"]=true}
C.enums["StudioStyleGuideModifier"]={["Default"]=true,["Disabled"]=true,["Hover"]=true,["Pressed"]=true,["Selected"]=true}
C.enums["Style"]={["AlternatingSupports"]=true,["BridgeStyleSupports"]=true,["NoSupports"]=true}
C.enums["SubscriptionExpirationReason"]={["Lapsed"]=true,["ProductDeleted"]=true,["ProductInactive"]=true,["SubscriberCancelled"]=true,["SubscriberRefunded"]=true}
C.enums["SubscriptionPaymentStatus"]={["Paid"]=true,["Refunded"]=true}
C.enums["SubscriptionPeriod"]={["Month"]=true}
C.enums["SubscriptionState"]={["Expired"]=true,["NeverSubscribed"]=true,["SubscribedRenewalPaymentPending"]=true,["SubscribedWillNotRenew"]=true,["SubscribedWillRenew"]=true}
C.enums["SurfaceConstraint"]={["Hinge"]=true,["Motor"]=true,["None"]=true,["SteppingMotor"]=true}
C.enums["SurfaceGuiShape"]={["CurvedHorizontally"]=true,["Flat"]=true}
C.enums["SurfaceGuiSizingMode"]={["FixedSize"]=true,["PixelsPerStud"]=true}
C.enums["SurfaceType"]={["Glue"]=true,["Hinge"]=true,["Inlet"]=true,["Motor"]=true,["Smooth"]=true,["SmoothNoOutlines"]=true,["SteppingMotor"]=true,["Studs"]=true,["Universal"]=true,["Weld"]=true}
C.enums["SwipeDirection"]={["Down"]=true,["Left"]=true,["None"]=true,["Right"]=true,["Up"]=true}
C.enums["SystemThemeValue"]={["dark"]=true,["error"]=true,["light"]=true,["systemDark"]=true,["systemLight"]=true}
C.enums["TableMajorAxis"]={["ColumnMajor"]=true,["RowMajor"]=true}
C.enums["TeamCreateErrorState"]={["NoError"]=true,["PlaceSizeApproachingLimit"]=true,["PlaceSizeTooLarge"]=true,["PlaceUploadFailing"]=true}
C.enums["Technology"]={["Compatibility"]=true,["Future"]=true,["Legacy"]=true,["ShadowMap"]=true,["Unified"]=true,["Voxel"]=true}
C.enums["TelemetryBackend"]={["Counter"]=true,["EphemeralCounter"]=true,["EphemeralStat"]=true,["EventIngest"]=true,["Points"]=true,["Stat"]=true,["Teletune"]=true,["UNSPECIFIED"]=true}
C.enums["TelemetryStandardizedField"]={["AddArchitectureInfo"]=true,["AddCpuInfo"]=true,["AddCurrentContextName"]=true,["AddDatacenterId"]=true,["AddMemoryInfo"]=true,["AddOsInfo"]=true,["AddPlaceId"]=true,["AddPlaceInstanceId"]=true,["AddPlaySessionId"]=true,["AddSessionInfo"]=true,["AddUniverseId"]=true}
C.enums["TeleportMethod"]={["Teleport"]=true,["TeleportPartyAsync"]=true,["TeleportSwitchServer"]=true,["TeleportToInstanceBack"]=true,["TeleportToPlaceInstance"]=true,["TeleportToPrivateServer"]=true,["TeleportToSpawnByName"]=true,["TeleportToVIPServer"]=true,["TeleportUnknown"]=true}
C.enums["TeleportResult"]={["Failure"]=true,["Flooded"]=true,["GameEnded"]=true,["GameFull"]=true,["GameNotFound"]=true,["IsTeleporting"]=true,["Success"]=true,["Unauthorized"]=true}
C.enums["TeleportState"]={["Failed"]=true,["InProgress"]=true,["RequestedFromServer"]=true,["Started"]=true,["WaitingForServer"]=true}
C.enums["TeleportType"]={["ToInstance"]=true,["ToInstanceBack"]=true,["ToPlace"]=true,["ToReservedServer"]=true,["ToVIPServer"]=true}
C.enums["TerrainAcquisitionMethod"]={["Convert"]=true,["EditAddTool"]=true,["EditReplaceTool"]=true,["EditSeaLevelTool"]=true,["Generate"]=true,["Import"]=true,["Legacy"]=true,["None"]=true,["Other"]=true,["RegionFillTool"]=true,["RegionPasteTool"]=true,["Template"]=true}
C.enums["TerrainFace"]={["Bottom"]=true,["Side"]=true,["Top"]=true}
C.enums["TerrainLiquidMergeOperation"]={["Difference"]=true,["Intersect"]=true,["None"]=true,["Source"]=true,["Union"]=true}
C.enums["TerrainSolidMergeOperation"]={["Cut"]=true,["Difference"]=true,["Dig"]=true,["Intersect"]=true,["None"]=true,["Paint"]=true,["Place"]=true,["Source"]=true,["Union"]=true}
C.enums["TestCaseStatus"]={["Fail"]=true,["Pass"]=true,["Skipped"]=true,["TimedOut"]=true}
C.enums["TestRunStatus"]={["Fail"]=true,["NoTests"]=true,["Pass"]=true,["Skipped"]=true}
C.enums["TextChannelDisplayMode"]={["AllTextChannels"]=true,["DefaultTextChannels"]=true}
C.enums["TextChatCommandMatchMode"]={["Exact"]=true,["StartsWith"]=true,["WholeWord"]=true}
C.enums["TextChatMessageStatus"]={["Floodchecked"]=true,["InvalidPrivacySettings"]=true,["InvalidTextChannelPermissions"]=true,["MessageTooLong"]=true,["ModerationTimeout"]=true,["Sending"]=true,["Success"]=true,["TextFilterFailed"]=true,["Unknown"]=true}
C.enums["TextDirection"]={["Auto"]=true,["LeftToRight"]=true,["RightToLeft"]=true}
C.enums["TextFilterContext"]={["PrivateChat"]=true,["PublicChat"]=true}
C.enums["TextInputType"]={["Default"]=true,["Email"]=true,["NewPassword"]=true,["NewPasswordShown"]=true,["NoSuggestions"]=true,["Number"]=true,["OneTimePassword"]=true,["Password"]=true,["PasswordShown"]=true,["Phone"]=true,["Username"]=true}
C.enums["TextTruncate"]={["AtEnd"]=true,["None"]=true,["SplitWord"]=true}
C.enums["TextXAlignment"]={["Center"]=true,["Left"]=true,["Right"]=true}
C.enums["TextYAlignment"]={["Bottom"]=true,["Center"]=true,["Top"]=true}
C.enums["TextureMode"]={["Static"]=true,["Stretch"]=true,["Wrap"]=true}
C.enums["TextureQueryType"]={["Humanoid"]=true,["HumanoidOrphaned"]=true,["NonHumanoid"]=true,["NonHumanoidOrphaned"]=true}
C.enums["ThreadPoolConfig"]={["Auto"]=true,["PerCore1"]=true,["PerCore2"]=true,["PerCore3"]=true,["PerCore4"]=true,["Threads1"]=true,["Threads16"]=true,["Threads2"]=true,["Threads3"]=true,["Threads4"]=true,["Threads8"]=true}
C.enums["ThrottlingPriority"]={["Default"]=true,["ElevatedOnServer"]=true,["Extreme"]=true}
C.enums["ThumbnailSize"]={["Size100x100"]=true,["Size150x150"]=true,["Size180x180"]=true,["Size352x352"]=true,["Size420x420"]=true,["Size48x48"]=true,["Size60x60"]=true}
C.enums["ThumbnailType"]={["AvatarBust"]=true,["AvatarThumbnail"]=true,["HeadShot"]=true}
C.enums["TickCountSampleMethod"]={["Benchmark"]=true,["Fast"]=true,["Precise"]=true}
C.enums["TitleBarControlsPosition"]={["Left"]=true,["Right"]=true,["Unknown"]=true}
C.enums["TitleBarMode"]={["Custom"]=true,["Native"]=true}
C.enums["TonemapperPreset"]={["Default"]=true,["Retro"]=true}
C.enums["TopBottom"]={["Bottom"]=true,["Center"]=true,["Top"]=true}
C.enums["TouchCameraMovementMode"]={["Classic"]=true,["Default"]=true,["Follow"]=true,["Orbital"]=true}
C.enums["TouchMovementMode"]={["ClickToMove"]=true,["DPad"]=true,["Default"]=true,["DynamicThumbstick"]=true,["Thumbpad"]=true,["Thumbstick"]=true}
C.enums["TrackerError"]={["AudioError"]=true,["AudioNoPermission"]=true,["InitFailed"]=true,["NoAudio"]=true,["NoService"]=true,["NoVideo"]=true,["Ok"]=true,["UnsupportedDevice"]=true,["VideoError"]=true,["VideoNoPermission"]=true,["VideoUnsupported"]=true}
C.enums["TrackerExtrapolationFlagMode"]={["Auto"]=true,["ExtrapolateFacsAndPose"]=true,["ExtrapolateFacsOnly"]=true,["ForceDisabled"]=true}
C.enums["TrackerFaceTrackingStatus"]={["FaceTrackingHasTrackingError"]=true,["FaceTrackingIsOccluded"]=true,["FaceTrackingLost"]=true,["FaceTrackingNoFaceFound"]=true,["FaceTrackingSuccess"]=true,["FaceTrackingUninitialized"]=true,["FaceTrackingUnknown"]=true}
C.enums["TrackerLodFlagMode"]={["Auto"]=true,["ForceFalse"]=true,["ForceTrue"]=true}
C.enums["TrackerLodValueMode"]={["Auto"]=true,["Force0"]=true,["Force1"]=true}
C.enums["TrackerMode"]={["Audio"]=true,["AudioVideo"]=true,["None"]=true,["Video"]=true}
C.enums["TrackerPromptEvent"]={["LODCameraRecommendDisable"]=true}
C.enums["TrackerType"]={["Face"]=true,["None"]=true,["UpperBody"]=true}
C.enums["TriStateBoolean"]={["False"]=true,["True"]=true,["Unknown"]=true}
C.enums["TweenStatus"]={["Canceled"]=true,["Completed"]=true}
C.enums["UIBlurStrength"]={["Heavy"]=true,["Light"]=true,["Medium"]=true}
C.enums["UICaptureMode"]={["All"]=true,["None"]=true}
C.enums["UIDragDetectorBoundingBehavior"]={["Automatic"]=true,["EntireObject"]=true,["HitPoint"]=true}
C.enums["UIDragDetectorDragRelativity"]={["Absolute"]=true,["Relative"]=true}
C.enums["UIDragDetectorDragSpace"]={["LayerCollector"]=true,["Parent"]=true,["Reference"]=true}
C.enums["UIDragDetectorDragStyle"]={["Rotate"]=true,["Scriptable"]=true,["TranslateLine"]=true,["TranslatePlane"]=true}
C.enums["UIDragDetectorResponseStyle"]={["CustomOffset"]=true,["CustomScale"]=true,["Offset"]=true,["Scale"]=true}
C.enums["UIDragSpeedAxisMapping"]={["XX"]=true,["XY"]=true,["YY"]=true}
C.enums["UIFlexAlignment"]={["Fill"]=true,["None"]=true,["SpaceAround"]=true,["SpaceBetween"]=true,["SpaceEvenly"]=true}
C.enums["UIFlexMode"]={["Custom"]=true,["Fill"]=true,["Grow"]=true,["None"]=true,["Shrink"]=true}
C.enums["UIInteractionMode"]={["AllowUserChoice"]=true,["FocusSelection"]=true,["VirtualCursor"]=true}
C.enums["UITheme"]={["Dark"]=true,["Light"]=true}
C.enums["UiMessageType"]={["UiMessageError"]=true,["UiMessageInfo"]=true}
C.enums["UpdateState"]={["UpdateAvailable"]=true,["UpdateFailed"]=true,["UpdateInProgress"]=true,["UpdateNotAvailable"]=true,["UpdateReady"]=true}
C.enums["UploadCaptureResult"]={["CaptureModerated"]=true,["CaptureNotInGallery"]=true,["IneligibleCapture"]=true,["NeedPermission"]=true,["Success"]=true,["UploadFailed"]=true,["UploadPending"]=true,["UploadQuotaReached"]=true}
C.enums["UsageContext"]={["Default"]=true,["Preview"]=true}
C.enums["UserAcquisitionSource"]={["Ads"]=true,["ContinueToPlay"]=true,["Curation"]=true,["Friends"]=true,["HomeOther"]=true,["HomeRecommendation"]=true,["Other"]=true,["PendingAttribution"]=true,["Search"]=true,["Teleport"]=true,["Unknown"]=true}
C.enums["UserCFrame"]={["Floor"]=true,["Head"]=true,["LeftHand"]=true,["RightHand"]=true}
C.enums["UserIdMode"]={["Domain"]=true,["Global"]=true,["Invalid"]=true}
C.enums["UserInputState"]={["Begin"]=true,["Cancel"]=true,["Change"]=true,["End"]=true,["None"]=true}
C.enums["UserInputType"]={["Accelerometer"]=true,["Focus"]=true,["Gamepad1"]=true,["Gamepad2"]=true,["Gamepad3"]=true,["Gamepad4"]=true,["Gamepad5"]=true,["Gamepad6"]=true,["Gamepad7"]=true,["Gamepad8"]=true,["Gyro"]=true,["InputMethod"]=true,["Keyboard"]=true,["MouseButton1"]=true,["MouseButton2"]=true,["MouseButton3"]=true,["MouseMovement"]=true,["MouseWheel"]=true,["None"]=true,["TextInput"]=true,["Touch"]=true}
C.enums["UserNewReturningStatus"]={["New"]=true,["Returning"]=true,["Unknown"]=true}
C.enums["UserReturnStatus"]={["New"]=true,["Returning"]=true,["Unknown"]=true}
C.enums["VRComfortSetting"]={["Comfort"]=true,["Custom"]=true,["Expert"]=true,["Normal"]=true}
C.enums["VRControllerModelMode"]={["Disabled"]=true,["Transparent"]=true}
C.enums["VRDeviceType"]={["HTCVive"]=true,["OculusQuest"]=true,["OculusRift"]=true,["Unknown"]=true,["ValveIndex"]=true}
C.enums["VRLaserPointerMode"]={["Disabled"]=true,["DualPointer"]=true,["Pointer"]=true}
C.enums["VRPresentationMode"]={["Flat"]=true,["Stereo"]=true}
C.enums["VRSafetyBubbleMode"]={["Anyone"]=true,["NoOne"]=true,["OnlyFriends"]=true}
C.enums["VRScaling"]={["Off"]=true,["World"]=true}
C.enums["VRSessionState"]={["Focused"]=true,["Idle"]=true,["Stopping"]=true,["Undefined"]=true,["Visible"]=true}
C.enums["VRTouchpad"]={["Left"]=true,["Right"]=true}
C.enums["VRTouchpadMode"]={["ABXY"]=true,["Touch"]=true,["VirtualThumbstick"]=true}
C.enums["VelocityConstraintMode"]={["Line"]=true,["Plane"]=true,["Vector"]=true}
C.enums["VerifiedLevel"]={["High"]=true,["Low"]=true}
C.enums["VerticalAlignment"]={["Bottom"]=true,["Center"]=true,["Top"]=true}
C.enums["VerticalScrollBarPosition"]={["Left"]=true,["Right"]=true}
C.enums["VibrationMotor"]={["Large"]=true,["LeftHand"]=true,["LeftTrigger"]=true,["RightHand"]=true,["RightTrigger"]=true,["Small"]=true}
C.enums["VideoCaptureResult"]={["OtherError"]=true,["ScreenSizeChanged"]=true,["Success"]=true,["TimeLimitReached"]=true}
C.enums["VideoCaptureStartedResult"]={["CapturingAlready"]=true,["NoDeviceSupport"]=true,["NoSpaceOnDevice"]=true,["OtherError"]=true,["Success"]=true}
C.enums["VideoDeviceCaptureQuality"]={["Default"]=true,["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["VideoError"]={["AllocFailed"]=true,["BadParameter"]=true,["CodecCloseFailed"]=true,["CodecInitFailed"]=true,["CreateFailed"]=true,["DecodeFailed"]=true,["DownloadFailed"]=true,["EAgain"]=true,["EncodeFailed"]=true,["Eof"]=true,["Generic"]=true,["NoPermission"]=true,["NoService"]=true,["Ok"]=true,["ParsingFailed"]=true,["ReleaseFailed"]=true,["StreamNotFound"]=true,["Unknown"]=true,["Unsupported"]=true}
C.enums["VideoSampleSize"]={["Full"]=true,["Large"]=true,["Medium"]=true,["Small"]=true}
C.enums["ViewMode"]={["Decal"]=true,["GeometryComplexity"]=true,["None"]=true,["Transparent"]=true}
C.enums["VirtualCursorMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["VirtualFileAccessMode"]={["Read"]=true,["ReadWrite"]=true}
C.enums["VirtualInputMode"]={["None"]=true,["Playing"]=true,["Recording"]=true}
C.enums["VoiceChatDistanceAttenuationType"]={["Inverse"]=true,["Legacy"]=true}
C.enums["VoiceChatState"]={["Ended"]=true,["Failed"]=true,["Idle"]=true,["Joined"]=true,["Joining"]=true,["JoiningRetry"]=true,["Leaving"]=true}
C.enums["VoiceClientLeaveReasons"]={["ClientNetworkDisconnected"]=true,["ClientShutdown"]=true,["ImguiDebugLeave"]=true,["LuaInitiated"]=true,["PlayerLeft"]=true,["PublishFailed"]=true,["RejoinReceived"]=true,["Unknown"]=true,["VoiceReboot"]=true}
C.enums["VoiceControlPath"]={["Join"]=true,["Publish"]=true,["Subscribe"]=true}
C.enums["VoiceRccReconnectReason"]={["BlockListChanged"]=true,["CloseRoom"]=true,["FAEUpdate"]=true,["Migration"]=true,["Unknown"]=true}
C.enums["VolumetricAudio"]={["Automatic"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["WaterDirection"]={["NegX"]=true,["NegY"]=true,["NegZ"]=true,["X"]=true,["Y"]=true,["Z"]=true}
C.enums["WaterForce"]={["Max"]=true,["Medium"]=true,["None"]=true,["Small"]=true,["Strong"]=true}
C.enums["WebSocketState"]={["Closed"]=true,["Closing"]=true,["Connecting"]=true,["Open"]=true}
C.enums["WebStreamClientState"]={["Closed"]=true,["Connecting"]=true,["Error"]=true,["Open"]=true}
C.enums["WebStreamClientType"]={["RawStream"]=true,["SSE"]=true,["WebSocket"]=true}
C.enums["WeldConstraintPreserve"]={["All"]=true,["None"]=true,["Touching"]=true}
C.enums["WhenUserFirstPlayed"]={["Days0To30"]=true,["Days181To365"]=true,["Days31To90"]=true,["Days366Plus"]=true,["Days91To180"]=true,["Unknown"]=true}
C.enums["WhisperChatPrivacyMode"]={["AllUsers"]=true,["NoOne"]=true}
C.enums["WindSoundProfile"]={["Foliage"]=true,["Turbulence"]=true,["Whistle"]=true}
C.enums["WindowFullscreenMethod"]={["InGameMenu"]=true,["KeyboardShortcut"]=true,["OsWindowControl"]=true,["Programmatic"]=true,["TitleBar"]=true}
C.enums["WindowState"]={["Maximized"]=true,["Minimized"]=true,["Normal"]=true}
C.enums["WrapLayerAutoSkin"]={["Disabled"]=true,["EnabledOverride"]=true,["EnabledPreserve"]=true}
C.enums["WrapLayerDebugMode"]={["BoundCage"]=true,["BoundCageAndLinks"]=true,["HSRInner"]=true,["HSRInnerReverse"]=true,["HSROuter"]=true,["HSROuterDetail"]=true,["LayerCage"]=true,["LayerCageFittedToBase"]=true,["LayerCageFittedToPrev"]=true,["None"]=true,["OuterCage"]=true,["PreWrapDeformerOuterCage"]=true,["Rbf"]=true,["Reference"]=true,["ReferenceMeshAfterMorph"]=true,["SkinningTransfer"]=true}
C.enums["WrapTargetDebugMode"]={["None"]=true,["OuterCageDetail"]=true,["PreWrapDeformerCage"]=true,["Rbf"]=true,["TargetCageCompressed"]=true,["TargetCageInterface"]=true,["TargetCageOriginal"]=true,["TargetLayerCageCompressed"]=true,["TargetLayerCageOriginal"]=true,["TargetLayerInterface"]=true}
C.enums["ZIndexBehavior"]={["Global"]=true,["Sibling"]=true}
C.globals["DebuggerManager"]=true
C.globals["Delay"]=true
C.globals["ElapsedTime"]=true
C.globals["Enum"]=true
C.globals["PluginManager"]=true
C.globals["Stats"]=true
C.globals["UserSettings"]=true
C.globals["Version"]=true
C.globals["Wait"]=true
C.globals["collectgarbage"]=true
C.globals["delay"]=true
C.globals["elapsedTime"]=true
C.globals["game"]=true
C.globals["loadstring"]=true
C.globals["plugin"]=true
C.globals["script"]=true
C.globals["settings"]=true
C.globals["shared"]=true
C.globals["spawn"]=true
C.globals["stats"]=true
C.globals["tick"]=true
C.globals["time"]=true
C.globals["wait"]=true
C.globals["warn"]=true
C.globals["workspace"]=true
C.counts={types=1016,members=5295,libraries=51,libraryMembers=245,globals=25,enums=670,enumItems=3823}
return C

end)()
local ApiInference = (function()
-- Static metadata lookup only; no API calls or privileged runtime access.
local A={counts=ApiCatalog.counts}
function A.typeNames() local names={} for n in pairs(ApiCatalog.types) do names[#names+1]=n end; table.sort(names); return names end
function A.enumItem(enum,item) return ApiCatalog.enums[enum] and ApiCatalog.enums[enum][item] or false end
function A.member(class,name)
    for _=1,64 do
        local rec=ApiCatalog.types[class]; if not rec then return nil end
        local m=rec.members[name]; if m then return m end
        class=rec.parent
    end
end
local function literal(e) return e and e.kind=='literal' and Rules.literal(e.token) end
local function global(e) return e and e.kind=='ref' and not e.binding and e.name end
local function className(n) return n and ApiCatalog.types[n] and n or nil end
function A.new(model,step)
    local init,cache,active={},{},{}
    for i,a in ipairs(model.assignments) do
        if step then step('API context',i,#model.assignments) end
        local b=a.left.binding
        if b and b.writes==1 and a.right then init[b.id]=a.right end
    end
    local infer
    infer=function(e,depth)
        depth=depth or 0; if not e or depth>24 then return nil end
        if e.kind=='group' then return infer(e.arg,depth+1) end
        if e.kind=='ref' then
            if not e.binding then if e.name=='workspace' then return 'Workspace' elseif e.name=='game' then return 'DataModel' end; return nil end
            local id=e.binding.id; if e.binding.annotation and className(e.binding.annotation) then return e.binding.annotation end; if cache[id]~=nil then return cache[id] or nil end
            if active[id] then return nil end; active[id]=true
            local v=infer(init[id],depth+1); active[id]=nil; cache[id]=v or false; return v
        elseif e.kind=='call' then
            local b=e.base
            if e.method then
                if e.method=='GetService' and global(b)=='game' then return className(literal(e.args[1])) end
                if e.method=='FindFirstChildOfClass' or e.method=='FindFirstChildWhichIsA' then return className(literal(e.args[1])) end
                local c=infer(b,depth+1); if not c then return nil end
                local m=A.member(c,e.method); return m and m:sub(1,2)=='m:' and className(m:sub(3)) or nil
            elseif b.kind=='member' then
                local g=global(b.base)
                if g=='Instance' and b.name=='new' then return className(literal(e.args[1])) end
                if b.name=='new' and ApiCatalog.libraries[g] and ApiCatalog.libraries[g].new then return className(g) end
            end
        elseif e.kind=='member' then
            local c=infer(e.base,depth+1); if not c then return nil end
            local m=A.member(c,e.name); return m and m:sub(1,2)=='p:' and className(m:sub(3)) or nil
        end
    end
    return infer
end
return A

end)()
local EvidenceGraph = (function()
-- Scores are deterministic evidence weights, not calibrated probabilities.
local G={}
local function binding(e) return e and e.kind=='ref' and e.binding and e.binding.id>0 and e.binding or nil end
local function global(e) return e and e.kind=='ref' and not e.binding and e.name or nil end
local function path(e,depth)
    depth=depth or 0; if not e or depth>32 then return nil end
    if e.kind=='ref' then return global(e) end
    if e.kind=='member' then local b=path(e.base,depth+1); return b and b..'.'..e.name end
end
local function signature(e) return e and e.kind=='call' and (e.method or path(e.base)) or nil end
local function lit(e) return e and e.kind=='literal' and Rules.literal(e.token) or nil end
local function offer(b,name,weight,reason)
    if not b or not name or not Rules.generic(b.name) then return end
    name=Rules.clean(name); if not name or #name>64 or Rules.generic(name) then return end
    b.evidence=b.evidence or {}; local rec=b.evidence[name] or {weight=0,reasons={}}; b.evidence[name]=rec
    if not rec.reasons[reason] then rec.reasons[reason]=weight; rec.weight=rec.weight+weight end
end
local function rank(b)
    local a={}; for n,r in pairs(b.evidence or {}) do a[#a+1]={name=n,weight=r.weight,reasons=r.reasons} end
    table.sort(a,function(x,y) return x.weight==y.weight and x.name<y.name or x.weight>y.weight end); return a
end
local function guess(e,slot)
    if not e then return nil end
    if e.kind=='group' then if not slot or slot==1 then return guess(e.arg,1) end; return nil end
    if e.kind=='call' then
        local p=signature(e); local pack=Roles.resultPacks[p]; if pack and pack[slot or 1] then return pack[slot or 1],90,'return role '..p end
        if slot and slot>1 then return nil end
        if e.method then
            if e.method=='GetService' and global(e.base)=='game' then return lit(e.args[1]),98,'service literal' end
            if e.method=='WaitForChild' or e.method=='FindFirstChild' or e.method=='FindFirstChildOfClass' or e.method=='FindFirstChildWhichIsA' then return lit(e.args[1]),92,'child/class literal' end
            if e.method=='GetAttribute' then return lit(e.args[1]),87,'attribute literal' end
            if Knowledge.methods[e.method] then return Knowledge.methods[e.method],85,'method result '..e.method end
        elseif p=='Instance.new' then return lit(e.args[1]),98,'instance class'
        elseif p=='require' then local a=e.args[1]; if a and a.kind=='member' then return a.name..'Module',88,'module member' end
        elseif Roles.constructors[p] then return Roles.constructors[p],90,'constructor '..p
        elseif Knowledge.calls[p] then return Knowledge.calls[p],85,'call result '..p
        elseif e.base.kind=='member' then
            local lib=global(e.base.base); local m=e.base.name
            if lib and m=='new' and Knowledge.constructors[lib] then return Knowledge.constructors[lib],90,'constructor '..lib end
            if lib and Knowledge.libraries[lib] and Knowledge.libraries[lib][m] then return Knowledge.libraries[lib][m],85,'library result '..p end
        end
    elseif e.kind=='member' then
        if path(e)=='workspace.CurrentCamera' then return 'camera',98,'current camera' end
        if Roles.constructors[path(e)] then return Roles.constructors[path(e)],85,'known member' end
        return Roles.memberValues[e.name] or e.name,82,'member value '..e.name
    elseif e.kind=='unary' and e.op=='#' then return 'itemCount',65,'length result'
    elseif e.kind=='table' then return 'items',30,'table literal'
    elseif e.kind=='literal' then
        if e.token.kind=='number' then return 'numberValue',20,'numeric literal' end
        if e.token.kind=='string' then return 'textValue',25,'string literal' end
        if e.token.value=='true' or e.token.value=='false' then return 'enabled',25,'boolean literal' end
    elseif e.kind=='choice' then
        local name,weight
        for _,c in ipairs(e.choices) do local n,w=guess(c); if not n or (name and name~=n) then return nil end; name=n; weight=math.min(weight or w,w) end
        return name,weight,'conditional consensus'
    end
end
function G.collect(model,step,hints)
    for _,h in ipairs(hints or {}) do offer(model.bindings[h.id],h.name,65,h.reason) end
    local infer=ApiInference.new(model,step)
    local links,fnBindings={},{}
    for _,b in ipairs(model.bindings) do
        if b.annotation and ApiCatalog.types[b.annotation] then
            local n=Roles.typeRoles[b.annotation] or b.annotation
            -- A type is useful evidence, not a guarantee of semantic role.
            offer(b,n,45,'declared type '..b.annotation)
        end
    end
    for i,a in ipairs(model.assignments) do
        if step then step('Assignment evidence',i,#model.assignments) end
        local b,r=binding(a.left),a.right
        if b then
            local n,w,why=guess(r or (a.pack and a.first),a.pack and a.slot or 1); if not n and r then local class=infer(r); if class then n,w,why=class,82,'catalog result type '..class end end; offer(b,n,w,why)
            local other=binding(r)
            if other and other~=b then links[#links+1]={b,other}
            elseif r and r.kind=='ref' and not other and not Rules.generic(r.name) then offer(b,r.name,45,'alias of named value')
            elseif r and r.kind=='function' then fnBindings[b.id]=r end
        elseif a.left.kind=='member' and r then
            offer(binding(r),Roles.memberValues[a.left.name] or a.left.name,95,'assigned to property '..a.left.name)
            offer(binding(a.left.base),Knowledge.members[a.left.name],76,'property receiver '..a.left.name)
        end
    end
    -- A local function that writes one well-known property gets a reviewable role hint.
    local properties={}
    for _,a in ipairs(model.assignments) do
        if a.owner>0 and a.left.kind=='member' and Roles.memberValues[a.left.name] then
            local p=properties[a.owner] or {}; properties[a.owner]=p; p[a.left.name]=true
        end
    end
    for id,f in pairs(fnBindings) do
        local p=properties[f.id]; if p then local name,count=nil,0; for n in pairs(p) do name=n; count=count+1 end
            if count==1 then offer(model.bindings[id],'update'..name,65,'function writes property '..name) end
        end
    end
    for i,m in ipairs(model.members) do if step then step('Member evidence',i,#model.members) end; offer(binding(m.base),Knowledge.members[m.name],76,'member usage '..m.name) end
    for _,loop in ipairs(model.loops) do
        if loop.mode=='numeric' then offer(loop.bindings[1],'index',86,'numeric iterator')
        else
            local sig=signature(loop.values[1]); if sig=='pairs' or sig=='ipairs' then
                offer(loop.bindings[1],sig=='ipairs' and 'index' or 'key',88,'iterator key'); offer(loop.bindings[2],'item',88,'iterator value')
            end
        end
    end
    for i,c in ipairs(model.calls) do
        if step then step('Call evidence',i,#model.calls) end
        local sig=signature(c); local roles=c.method and Roles.methodArguments[c.method] or Roles.arguments[sig]
        if roles then for i,n in ipairs(roles) do offer(binding(c.args[i]),n,84,'argument '..sig..' #'..i) end end
        if c.method=='Connect' and c.base.kind=='member' then
            local f=c.args[1]; local names=Roles.events[c.base.name]; if f and f.kind=='function' and names then for i,n in ipairs(names) do offer(f.params[i],n,95,'event '..c.base.name..' #'..i) end end
        end
        local target=binding(c.base); local f=not c.method and target and fnBindings[target.id]
        if f and target.writes==1 then
            for i,p in ipairs(f.params) do local arg=c.args[i]; local other=binding(arg)
                if other then links[#links+1]={p,other} else local n,w=guess(arg); if n and w>=80 then offer(p,n,65,'call argument evidence') end end
            end
        end
    end
    -- Direct local-call return summaries; no assumptions about arbitrary dynamic dispatch.
    local byFunction={}
    for _,ret in ipairs(model.returns or {}) do
        local list=byFunction[ret.owner] or {}; byFunction[ret.owner]=list; list[#list+1]=ret.values
    end
    for i,a in ipairs(model.assignments) do
        if step then step('Local return evidence',i,#model.assignments) end
        local dest=binding(a.left); local call=a.right or (a.pack and a.first)
        if dest and call and call.kind=='call' and not call.method then
            local target=binding(call.base); local fn=target and target.writes==1 and fnBindings[target.id]
            local rets=fn and byFunction[fn.id]; local slot=a.pack and a.slot or 1
            if rets and #rets>0 then
                local consensus,valid=nil,true
                for _,values in ipairs(rets) do
                    local value=values[slot]; local n,w=guess(value)
                    if not n and value then local b=binding(value); local top=b and rank(b)[1]; if top then n,w=top.name,top.weight end end
                    if not n or not w or w<80 or (consensus and consensus~=n) then valid=false; break end
                    consensus=n
                end
                if valid then offer(dest,consensus,70,'local function return consensus') end
            end
        end
    end
    -- Bounded propagation across single-write aliases; never infer a runtime type.
    for pass=1,4 do
        local pending={}
        for i,pair in ipairs(links) do
            if step then step('Alias pass '..pass,i,#links) end
            local dest,src=pair[1],pair[2]
            if dest.writes<=1 and src.writes<=1 then
                local ranked=rank(src); local first=ranked[1]; if first and first.weight>=80 and (not ranked[2] or first.weight-ranked[2].weight>=20) then
                    pending[#pending+1]={dest,first.name,72,'alias evidence from binding '..src.id}
                elseif not Rules.generic(src.name) then pending[#pending+1]={dest,src.name,72,'named alias from binding '..src.id} end
            end
        end
        for _,p in ipairs(pending) do offer(p[1],p[2],p[3],p[4]) end
    end
    return rank
end
return G

end)()
local RewriteVerifier = (function()
local V={}
function V.render(source,model,items,step)
    local changes={}
    for i,item in ipairs(items) do if step then step('Plan edits',i,#items) end; if item.safe then
        local b=model.bindings[item.bindingId]; for _,tok in ipairs(b.refs) do changes[#changes+1]={first=tok.first,last=tok.last,text=item.new} end
    end end
    table.sort(changes,function(a,b) return a.first<b.first end)
    local out,last={},1
    for i,c in ipairs(changes) do if step then step('Merge edits',i,#changes) end; if c.first<last then error('Overlapping edits') end; out[#out+1]=source:sub(last,c.first-1); out[#out+1]=c.text; last=c.last+1 end
    out[#out+1]=source:sub(last); return table.concat(out),#changes
end
function V.verify(before,after,items,step)
    if #before.tokens~=#after.tokens or #before.bindings~=#after.bindings then return false,'Token or binding count changed' end
    local names={}; for _,item in ipairs(items) do if item.safe then names[item.bindingId]=item.new end end
    for i,x in ipairs(before.tokens) do
        if step then step('Verify references',i,#before.tokens) end
        local y=after.tokens[i]; local a,b=before.refs[x.first],after.refs[y.first]
        if a~=b or x.kind~=y.kind then return false,'Reference graph changed at token '..i end
        local expected=names[a] or x.value
        if y.value~=expected then return false,'Unexpected edit at token '..i end
    end
    return true
end
return V

end)()
local Feedback = (function()
-- Explicitly reviewed naming preferences. No source execution, network, or silent auto-training.
local F={}
function F.new() return {rules={},count=0} end
function F.restore(raw)
    local profile=F.new()
    if type(raw)~='table' or type(raw.rules)~='table' then return profile end
    local keys={}; for k in pairs(raw.rules) do if type(k)=='string' and #k<=4096 then keys[#keys+1]=k end end; table.sort(keys)
    for _,k in ipairs(keys) do
        local n=raw.rules[k]
        if type(n)=='string' and #n<=64 and n:match('^[%a_][%w_]*$') and not Tokenizer.keywords[n] and not Rules.generic(n) then
            profile.rules[k]=n; profile.count=profile.count+1
            if profile.count>=128 then break end
        end
    end
    return profile
end
local function key(role,name,reason) return role.."|"..name.."|"..reason end
function F.teach(profile,item,corrected)
    if type(profile)~='table' or type(profile.rules)~='table' or type(item)~='table' then return false,'Invalid profile or suggestion' end
    if type(corrected)~='string' or #corrected>64 or not corrected:match('^[%a_][%w_]*$') or Tokenizer.keywords[corrected] or Rules.generic(corrected) then return false,'Use a meaningful valid identifier' end
    local top=item.alternatives and item.alternatives[1]
    if not top or type(top.reasons)~='table' then return false,'No evidence to learn from' end
    local evidence={}; for r,w in pairs(top.reasons) do if w>=80 then evidence[#evidence+1]=r end end; table.sort(evidence)
    if #evidence==0 then return false,'No strong contextual evidence' end
    if type(item.role)~='string' or type(top.name)~='string' then return false,'Invalid evidence identity' end
    local k=key(item.role,top.name,table.concat(evidence,';'))
    if #k>4096 then return false,'Evidence key too large' end
    if profile.rules[k] and profile.rules[k]~=corrected then return false,'Conflicting preference; reset profile to change it' end
    if not profile.rules[k] then if profile.count>=128 then return false,'Profile full' end; profile.count=profile.count+1 end
    profile.rules[k]=corrected; return true,'Preference learned for matching evidence; review only'
end
function F.suggest(profile,b,best)
    if type(profile)~='table' or type(profile.rules)~='table' then return nil end
    local evidence={}; for r,w in pairs(best.reasons) do if w>=80 then evidence[#evidence+1]=r end end; table.sort(evidence)
    local n=profile.rules[key(b.role,best.name,table.concat(evidence,';'))]
    if type(n)=='string' and #n<=64 and n:match('^[%a_][%w_]*$') and not Tokenizer.keywords[n] and not Rules.generic(n) then return n end
end
return F

end)()
local ProjectGraph = (function()
-- Project-local static summaries. Only explicit source text and import maps; never executes require().
local P={}
local function path(e,depth)
    depth=depth or 0
    if not e or depth>64 then return nil end
    if e.kind=='ref' and not e.binding then return e.name end
    if e.kind=='member' then local p=path(e.base,depth+1); return p and p..'.'..e.name end
    if e.kind=='literal' and e.token.kind=='string' then return e.token.value:match('^"([%w_./%-]+)"$') or e.token.value:match("^'([%w_./%-]+)'$") end
end
local function isRequire(e) return e and e.kind=='call' and not e.method and e.base.kind=='ref' and not e.base.binding and e.base.name=='require' end
local function resultName(e)
    if not e then return nil end
    if e.kind=='member' then return Roles.memberValues[e.name] or Rules.clean(e.name) end
    if e.kind=='call' and e.base.kind=='member' and path(e.base.base)=='Instance' and e.base.name=='new' then return Rules.literal(e.args[1] and e.args[1].token) end
    if e.kind=='ref' and not Rules.generic(e.name) then return e.name end
end
function P.inspect(model,imports)
    local dependencies,aliases,exports={}, {},{}
    for _,a in ipairs(model.assignments) do
        local b=a.left.binding; local e=a.right
        if b and b.writes==1 and isRequire(e) then
            local p=path(e.args[1]); local target=p and imports[p]
            if target then aliases[b.id]=target; dependencies[target]=true end
        end
    end
    local returned,ambiguous=nil,false
    for _,r in ipairs(model.returns) do
        if r.owner==0 then
            local e=r.values[1]; local b=e and e.kind=='ref' and e.binding
            if not b or (returned and returned~=b) then ambiguous=true else returned=b end
        end
    end
    if returned and not ambiguous and returned.writes==1 then
        local byFn={}
        for _,r in ipairs(model.returns) do local l=byFn[r.owner] or {}; byFn[r.owner]=l; l[#l+1]=r.values end
        local seen={}
        for _,a in ipairs(model.assignments) do
            local l,r=a.left,a.right
            if l.kind=='member' and l.base.binding==returned then
                if seen[l.name] then exports[l.name]=nil
                elseif r and r.kind=='function' then
                    local names=byFn[r.id] or {}; local n,valid=nil,#names>0
                    for _,v in ipairs(names) do local name=resultName(v[1]); if not name or (n and n~=name) then valid=false; break end; n=name end
                    if valid then exports[l.name]=n end
                elseif r then exports[l.name]=resultName(r) end
                seen[l.name]=true
            end
        end
    end
    return {dependencies=dependencies,aliases=aliases,exports=exports}
end
function P.hints(model,info,summaries)
    local out={}
    for _,a in ipairs(model.assignments) do
        local dest=a.left.binding; local e=a.right
        if dest and e then
            local receiver,member
            if e.kind=='member' then receiver,member=e.base,e.name
            elseif e.kind=='call' then
                if e.method then receiver,member=e.base,e.method
                elseif e.base.kind=='member' then receiver,member=e.base.base,e.base.name end
            end
            local b=receiver and receiver.binding; local target=b and info.aliases[b.id]; local summary=target and summaries[target]
            local n=summary and summary.exports[member]
            if n then out[#out+1]={id=dest.id,name=n,reason='project export '..target..'.'..member} end
        end
    end
    return out
end
return P

end)()
local Analyzer = (function()
-- SIRE: Semantic Identifier Recovery Engine. Source-only, offline.
local A={lex=Tokenizer.lex,apiCounts=ApiInference.counts,apiMember=ApiInference.member,apiTypeNames=ApiInference.typeNames,apiEnumItem=ApiInference.enumItem}
local function failure(source,reason) return {items={},source=source,output=source,canApply=false,reason=reason,tokenCount=0,editCount=0,verified=false} end
local function analyze(source,profile,options)
    assert(type(source)=='string','Expected source text')
    local large=type(options)=='table' and options.large==true
    local giant=type(options)=='table' and options.giant==true
    local sourceLimit,tokenLimit=giant and 1000000 or (large and 160000 or 100000),giant and 250000 or (large and 48000 or 24000)
    local step=type(options)=='table' and options.step or nil
    if #source>sourceLimit then return failure(source,'Source budget exceeded: '..sourceLimit..' bytes') end
    local ok,model=pcall(ScopeParser.parse,source,tokenLimit,step)
    if not ok then return failure(source,'Unsupported or invalid syntax: '..tostring(model)) end
    local rank=EvidenceGraph.collect(model,step,options and options.projectHints)
    local items,occupied,suffix={},model.occupied,{}
    local function unique(name)
        if not occupied[name] then occupied[name]=true; return name end
        local k=suffix[name] or 2; while occupied[name..k] do k=k+1 end; suffix[name]=k+1; occupied[name..k]=true; return name..k
    end
    for i,b in ipairs(model.bindings) do
        if step then step('Rank names',i,#model.bindings) end
        if Rules.generic(b.name) then
            local ranked=rank(b); local best,second=ranked[1],ranked[2]
            if best then
                local reasons={}; for r in pairs(best.reasons) do reasons[#reasons+1]=r end; table.sort(reasons)
                local preferred=Feedback.suggest(profile,b,best)
                local safe=not preferred and best.weight>=80 and (not second or best.weight-second.weight>=20)
                -- Conflicting strong evidence is review-only regardless of accumulated points.
                if second and second.weight>=80 then safe=false end
                items[#items+1]={bindingId=b.id,old=b.name,new=unique(preferred or best.name),baseName=best.name,learned=preferred~=nil,line=b.token.line,score=math.min(99,best.weight),reason=table.concat(reasons,'; ')..(preferred and '; reviewed preference (manual only)' or ''),safe=safe,uses=#b.refs,captured=b.captured,role=b.role,alternatives=ranked}
            end
        end
    end
    local output,count=RewriteVerifier.render(source,model,items,step)
    if #output>sourceLimit then return failure(source,'Renamed output exceeds source budget; split source or use large mode') end
    local parsed,after=pcall(ScopeParser.parse,output,tokenLimit,step)
    local verified,why=false,'Reparse failed'; if parsed then verified,why=RewriteVerifier.verify(model,after,items,step) end
    if not verified then for _,item in ipairs(items) do item.safe=false end; output=source; count=0 end
    return {items=items,source=source,output=output,canApply=verified and count>0,reason=verified and ('Reference graph verified; '..count..' token edits. Review inferred meanings.') or tostring(why),tokenCount=#model.tokens,verified=verified,bindingCount=#model.bindings,scopeCount=#model.scopes,editCount=count}
end
function A.analyze(source,profile,options)
    assert(type(source)=='string','Expected source text')
    local ok,result=pcall(analyze,source,profile,options)
    if not ok then return failure(source,'Analysis aborted safely: '..tostring(result)) end
    return result
end
-- Exact input chunks, in order, no line trimming. Global graph protects cross-batch bindings.
function A.analyzeChunks(chunks,profile,options)
    assert(type(chunks)=='table','Expected ordered source chunks')
    local size=0
    for i,chunk in ipairs(chunks) do
        assert(type(chunk)=='string','Expected string chunk #'..i)
        size=size+#chunk
        if size>1000000 then return {items={},canApply=false,verified=false,reason='Chunk input budget exceeded; original chunks retained by caller'} end
    end
    local opts={giant=true,step=options and options.step}
    local r=A.analyze(table.concat(chunks),profile,opts); r.inputChunks=#chunks; return r
end
function A.start(source,profile,options)
    local budget=math.max(64,math.min(8192,options and options.batchSize or 512))
    local count,phase,last=0,nil,0
    local co=coroutine.create(function()
        local opts={large=options and options.large,giant=options and options.giant,step=function(p,i,total)
            count=count+1
            if p~=phase or i<last or count>=budget then
                phase,last,count=p,i,0; coroutine.yield({phase=p,processed=i,total=total})
            else last=i end
        end}
        return A.analyze(source,profile,opts)
    end)
    local job={done=false}
    function job:cancel() self.done=true; self.result=failure(source,'Analysis cancelled'); co=nil end
    function job:step()
        if self.done then return nil,self.result end
        local ok,value=coroutine.resume(co)
        if not ok then self.done=true; self.result=failure(source,tostring(value)); co=nil; return nil,self.result end
        if coroutine.status(co)=='dead' then self.done=true; self.result=value; co=nil; return nil,value end
        return value,nil
    end
    return job
end
-- Analyze supplied files independently with shared, review-only static export summaries.
function A.analyzeProject(files,profile)
    assert(type(files)=='table','Expected array of source files')
    local summaries,models,results,seen={}, {}, {},{}
    local bytes=0
    assert(#files<=128,'Project file budget exceeded')
    for i,file in ipairs(files) do
        assert(type(file.id)=='string' and #file.id<=256 and not seen[file.id],'Unique file id required')
        assert(type(file.source)=='string','Expected source text'); seen[file.id]=true; bytes=bytes+#file.source
        assert(bytes<=4000000,'Project byte budget exceeded')
        local ok,model=false,nil
        if #file.source<=1000000 then ok,model=pcall(ScopeParser.parse,file.source,250000) end
        if ok then
            models[i]=model; summaries[file.id]=ProjectGraph.inspect(model,file.imports or {})
        end
    end
    for i,file in ipairs(files) do
        local info=summaries[file.id]; local hints=info and ProjectGraph.hints(models[i],info,summaries) or {}
        results[i]={id=file.id,analysis=A.analyze(file.source,profile,{giant=true,projectHints=hints}),dependencies=info and info.dependencies or {},exports=info and info.exports or {}}
        models[i]=nil
    end
    return results
end
-- Explicit approval of a single suggestion; reparse and verify before exposing a preview.
function A.review(source,id,name,options)
    if type(name)~='string' or #name>64 or not name:match('^[%a_][%w_]*$') or Tokenizer.keywords[name] then return failure(source,'Invalid identifier') end
    local limit=options and options.giant and 250000 or (options and options.large and 48000 or 24000)
    local byteLimit=options and options.giant and 1000000 or (options and options.large and 160000 or 100000)
    if #source>byteLimit then return failure(source,'Source budget exceeded') end
    local ok,r=pcall(function()
        local model=ScopeParser.parse(source,limit); local b=model.bindings[id]
        if not b or not Rules.generic(b.name) or model.occupied[name] then return failure(source,'Unknown binding or identifier collision') end
        local items={{bindingId=id,new=name,safe=true}}
        local output,count=RewriteVerifier.render(source,model,items)
        if #output>byteLimit then return failure(source,'Output budget exceeded') end
        local after=ScopeParser.parse(output,limit); local verified,reason=RewriteVerifier.verify(model,after,items)
        if not verified then return failure(source,reason) end
        return {source=source,output=output,verified=true,canApply=true,editCount=count,items={},reason='Explicit reviewed rename verified'}
    end)
    return ok and r or failure(source,'Review failed safely: '..tostring(r))
end
A.newProfile=Feedback.new
A.teach=Feedback.teach
A.restoreProfile=Feedback.restore
function A.preview(result) return result.output or result.source end
return A

end)()
local Widgets = (function()
local function createWidgets()
    local palette={bg=Color3.fromRGB(20,24,32),panel=Color3.fromRGB(32,38,49),text=Color3.fromRGB(234,240,249),muted=Color3.fromRGB(163,181,201),accent=Color3.fromRGB(38,119,190)}
    local function new(class,host,props)
        local obj=Instance.new(class)
        for k,v in pairs(props or {}) do obj[k]=v end
        obj.Parent=host; return obj
    end
    local function corner(obj) new('UICorner',obj,{CornerRadius=UDim.new(0,7)}) end
    local function label(host,text,size)
        return new('TextLabel',host,{BackgroundTransparency=1,Text=text,TextColor3=palette.text,Font=Enum.Font.Gotham,TextSize=size or 14,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
    end
    local function button(host,text,callback)
        local b=new('TextButton',host,{BackgroundColor3=palette.panel,TextColor3=palette.text,Font=Enum.Font.GothamMedium,TextSize=13,Text=text,AutoButtonColor=true}); corner(b); b.Activated:Connect(callback); return b
    end
    return {palette=palette,new=new,corner=corner,label=label,button=button}
end
return createWidgets

end)()
local Inspection = (function()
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

end)()
local ModelPreview = (function()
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

end)()
local mount = (function()
-- Responsive panel shared by Studio and developer-installed mobile UI.
local function mount(parent, Analyzer, options)
    local W=Widgets()
    local palette,new,corner,label,button=W.palette,W.new,W.corner,W.label,W.button
    local root=new('Frame',parent,{Name='DeXStudioLab',Size=UDim2.fromScale(1,1),BackgroundColor3=palette.bg,BorderSizePixel=0})
    local connections={}; local alive=true
    local function connect(signal,cb) local c=signal:Connect(cb); connections[#connections+1]=c; return c end
    local title=label(root,'DeX / Studio Lab  •  Local tools',16); title.Position=UDim2.fromOffset(10,0); title.Size=UDim2.new(1,-110,0,40)
    local close=button(root,'Close',function() options.close() end); close.AnchorPoint=Vector2.new(1,0); close.Position=UDim2.new(1,-8,0,5); close.Size=UDim2.fromOffset(86,32)
    local tabs=new('ScrollingFrame',root,{Position=UDim2.fromOffset(8,42),Size=UDim2.new(1,-16,0,46),BackgroundTransparency=1,BorderSizePixel=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),ScrollBarThickness=3})
    new('UIListLayout',tabs,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
    local body=new('Frame',root,{Position=UDim2.fromOffset(8,93),Size=UDim2.new(1,-16,1,-125),BackgroundTransparency=1})
    local status=label(root,'Ready • offline',12); status.TextColor3=palette.muted; status.Position=UDim2.new(0,10,1,-28); status.Size=UDim2.new(1,-20,0,26)
    local pages,buttons={},{}; local current='Source'; local report=nil; local selected=nil; local expanded=setmetatable({}, {__mode="k"}); local generation=0
    local function show(name)
        current=name; for k,p in pairs(pages) do p.Visible=k==name; buttons[k].BackgroundColor3=k==name and palette.accent or palette.panel end
    end
    for i,name in ipairs({'Explorer','Properties','Source','Suggestions','Learning','Batches','Preview','Model','Settings','Log'}) do
        local page=new('Frame',body,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false}); pages[name]=page
        local b=button(tabs,name,function() show(name) end); b.Size=UDim2.fromOffset(110,44); b.LayoutOrder=i; buttons[name]=b
    end
    local function list(host,top)
        local sc=new('ScrollingFrame',host,{Position=UDim2.fromOffset(0,top),Size=UDim2.new(1,0,1,-top),BackgroundColor3=palette.panel,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=5}); corner(sc)
        new('UIListLayout',sc,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,3)}); new('UIPadding',sc,{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingTop=UDim.new(0,5),PaddingBottom=UDim.new(0,5)}); return sc
    end
    local function clear(sc) for _,c in ipairs(sc:GetChildren()) do if c:IsA('GuiObject') then c:Destroy() end end end
    local function line(sc,text,height)
        local l=label(sc,text,13); l.Size=UDim2.new(1,-5,0,height or 34); return l
    end
    local function editor(host,top,editable)
        local sc=new('ScrollingFrame',host,{Position=UDim2.fromOffset(0,top),Size=UDim2.new(1,0,1,-top),BackgroundColor3=palette.panel,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=6}); corner(sc)
        local box=new('TextBox',sc,{Position=UDim2.fromOffset(8,7),Size=UDim2.new(1,-20,0,200),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,TextColor3=palette.text,Font=Enum.Font.Code,TextSize=15,Text='',PlaceholderText=editable and 'Paste your own Luau source here...' or 'Analyze source first.',ClearTextOnFocus=false,MultiLine=true,TextEditable=editable,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top}); return box
    end
    local logs=list(pages.Log,0); local logCount=0
    local function log(msg) status.Text=msg; logCount=logCount+1; if logCount>100 then clear(logs); logCount=1 end; line(logs,msg,42) end
    local source=editor(pages.Source,98,true); local preview=editor(pages.Preview,48,false)
    local profile=Analyzer.newProfile()
    if options.loadProfile then local ok,data=pcall(options.loadProfile); if ok then profile=Analyzer.restoreProfile(data) end end
    local function saveProfile()
        if options.saveProfile then local ok=pcall(options.saveProfile,profile); if not ok then log('Preference storage failed; session remains active') end end
    end
    local history={}; local largeMode=false; local giantMode=false; local activeJob=nil; local giantButton
    local function limit() return giantMode and 1000000 or (largeMode and 160000 or 100000) end
    local function checkpoint()
        if #source.Text>limit() then table.clear(history); return end
        if #history>=8 then table.remove(history,1) end
        history[#history+1]=source.Text
    end
    local undo=button(pages.Source,"Undo preview",function()
        if #history==0 then log("No preview history"); return end
        source.Text=table.remove(history); report=nil; log("Restored previous source")
    end); undo.Position=UDim2.fromOffset(0,49); undo.Size=UDim2.new(0.5,-3,0,43)
    local clearSource=button(pages.Source,"Clear editor",function() checkpoint(); source.Text=""; report=nil; log("Editor cleared") end); clearSource.Position=UDim2.new(0.5,3,0,49); clearSource.Size=UDim2.new(0.5,-3,0,43)
    local batchChunks,batchBytes={},0
    local chunkInput=editor(pages.Batches,145,true)
    chunkInput.PlaceholderText='Paste the next exact source chunk (include its original line breaks).'
    local batchStatus=label(pages.Batches,'0 chunks • 0 bytes',13); batchStatus.Size=UDim2.new(1,0,0,42)
    local function updateBatchStatus() batchStatus.Text=string.format('%d chunks • %d / 1,000,000 bytes',#batchChunks,batchBytes) end
    local addChunk=button(pages.Batches,'Append chunk',function()
        local t=chunkInput.Text; if #t==0 then log('Empty chunk'); return end
        if batchBytes+#t>1000000 or #batchChunks>=4096 then log('Chunk budget exceeded'); return end
        batchChunks[#batchChunks+1]=t; batchBytes=batchBytes+#t; chunkInput.Text=''; updateBatchStatus()
    end); addChunk.Position=UDim2.fromOffset(0,45); addChunk.Size=UDim2.new(.5,-3,0,44)
    local popChunk=button(pages.Batches,'Remove last',function() local t=table.remove(batchChunks); if t then batchBytes=batchBytes-#t end; updateBatchStatus() end); popChunk.Position=UDim2.new(.5,3,0,45); popChunk.Size=UDim2.new(.5,-3,0,44)
    local joinChunks=button(pages.Batches,'Join into Source',function()
        if #batchChunks==0 then log('No chunks queued'); return end
        if activeJob then activeJob:cancel() end
        checkpoint(); giantMode=true; if giantButton then giantButton.Text="Giant batch mode: ON" end; source.Text=table.concat(batchChunks); report=nil; preview.Text=''; show('Source'); log('Joined exact chunks; click Analyze local source')
    end); joinChunks.Position=UDim2.fromOffset(0,94); joinChunks.Size=UDim2.new(.5,-3,0,44)
    local resetChunks=button(pages.Batches,'Clear queue',function() table.clear(batchChunks); batchBytes=0; updateBatchStatus() end); resetChunks.Position=UDim2.new(.5,3,0,94); resetChunks.Size=UDim2.new(.5,-3,0,44)
    local suggestions=list(pages.Suggestions,48)
    local suggestionFilter=new('TextBox',pages.Suggestions,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,43),BackgroundColor3=palette.panel,TextColor3=palette.text,PlaceholderText='Filter suggestions by name / evidence',Text='',TextSize=14,ClearTextOnFocus=false}); corner(suggestionFilter)
    local function renderSuggestions()
        clear(suggestions); if not report then return end
        line(suggestions,report.reason,58)
        local query=suggestionFilter.Text:lower(); local shown=0
        for _,item in ipairs(report.items) do
            if query=='' or (item.old..' '..item.new..' '..item.reason):lower():find(query,1,true) then
                if shown>=200 then line(suggestions,'More matches; narrow the filter.',42); break end
                shown=shown+1
                line(suggestions,string.format('#%d • Line %d: %s → %s\nEvidence %d/99 • %s • %d refs\n%s',item.bindingId,item.line,item.old,item.new,item.score,item.safe and 'Preview eligible' or 'Review only',item.uses,item.reason),110)
            end
        end
    end
    connect(suggestionFilter.FocusLost,renderSuggestions)
    local learning=list(pages.Learning,0)
    line(learning,'Teach a preference using a binding ID shown in Suggestions. Only strong matching evidence is remembered. Learned names are review-only.',92)
    local function field(hint)
        local f=new('TextBox',learning,{Size=UDim2.new(1,-5,0,44),BackgroundColor3=palette.bg,TextColor3=palette.text,TextSize=14,Text='',PlaceholderText=hint,ClearTextOnFocus=false}); corner(f); return f
    end
    local bindingField=field('Binding ID (e.g. 3)'); local nameField=field('Preferred identifier (e.g. worldPosition)')
    local learningStatus=line(learning,'Stored preferences: '..profile.count,45)
    local teachButton=button(learning,'Teach reviewed name',function()
        if not report or report.source~=source.Text or not report.verified then log('Analyze current source first'); return end
        local id=tonumber(bindingField.Text); local item
        for _,candidate in ipairs(report.items) do if candidate.bindingId==id then item=candidate; break end end
        if not item then log('Unknown binding ID'); return end
        local ok,msg=Analyzer.teach(profile,item,nameField.Text)
        if ok then saveProfile(); learningStatus.Text='Stored preferences: '..profile.count; report=nil; preview.Text='' end
        log(msg)
    end); teachButton.Size=UDim2.new(1,-5,0,44)
    local reviewButton=button(learning,'Preview explicitly reviewed name',function()
        if not report or report.source~=source.Text or not report.verified then log('Analyze current source first'); return end
        local id=tonumber(bindingField.Text); local r=Analyzer.review(source.Text,id,nameField.Text,{large=largeMode,giant=giantMode})
        if r.canApply then report=r; preview.Text=r.output; show('Preview'); log(r.reason) else log(r.reason) end
    end); reviewButton.Size=UDim2.new(1,-5,0,44)
    local resetButton=button(learning,'Reset learned preferences',function()
        profile=Analyzer.newProfile(); saveProfile(); learningStatus.Text='Stored preferences: 0'; report=nil; preview.Text=''; log('Naming preferences reset')
    end); resetButton.Size=UDim2.new(1,-5,0,44)
    line(learning,options.saveProfile and 'Stored locally in Studio plugin settings.' or 'Session-only memory in this environment.',52)
    local properties=list(pages.Properties,0)
    local settings=list(pages.Settings,0)
    local fontSize=15
    local function setting(text,cb) local b=button(settings,text,cb); b.Size=UDim2.new(1,-5,0,44); return b end
    setting('Editor font +',function() fontSize=math.min(25,fontSize+1); source.TextSize=fontSize; preview.TextSize=fontSize end)
    setting('Editor font −',function() fontSize=math.max(11,fontSize-1); source.TextSize=fontSize; preview.TextSize=fontSize end)
    line(settings,'Offline mode • no HTTP, no source execution',50)
    line(settings,'SIRE V6 • normal: 100 KB. Large: 160 KB. Giant: 1 MB / 250k tokens; global graph uses more memory.',76)
    local largeButton
    largeButton=setting('Large source mode: OFF',function() if activeJob then activeJob:cancel() end; largeMode=not largeMode; largeButton.Text=largeMode and 'Large source mode: ON' or 'Large source mode: OFF'; report=nil; preview.Text=''; log('Source budget changed; analyze again') end)
    giantButton=setting('Giant batch mode: OFF',function() giantMode=not giantMode; giantButton.Text=giantMode and 'Giant batch mode: ON' or 'Giant batch mode: OFF'; report=nil; preview.Text=''; if activeJob then activeJob:cancel() end end)
    setting('Cancel analysis',function() if activeJob then activeJob:cancel(); log('Analysis cancelled') end end)
    line(settings,'Static API catalog: '..Analyzer.apiCounts.types..' type definitions / '..Analyzer.apiCounts.members..' member entries.',66)
    local viewport=new('ViewportFrame',pages.Model,{Position=UDim2.fromOffset(0,48),Size=UDim2.new(1,0,1,-48),BackgroundColor3=palette.panel,Ambient=Color3.fromRGB(170,170,170),LightColor=Color3.fromRGB(255,255,255)})
    local modelButton=button(pages.Model,'Preview selected bounds',function() local ok,msg=ModelPreview.render(viewport,selected); log(msg) end); modelButton.Size=UDim2.new(1,0,0,44)
    local tree=list(pages.Explorer,94)
    local filter=new('TextBox',pages.Explorer,{Position=UDim2.fromOffset(0,47),Size=UDim2.new(1,0,0,42),BackgroundColor3=palette.panel,TextColor3=palette.text,PlaceholderText='Filter visible names / classes',Text='',TextSize=14,ClearTextOnFocus=false}); corner(filter)
    local function inspect(obj)
        selected=obj; clear(properties)
        for _,row in ipairs(Inspection.read(obj)) do line(properties,row.name..'  |  '..row.value,40) end
        line(properties,'Attributes',30)
        local attrs=obj:GetAttributes(); local keys={}; for k in pairs(attrs) do keys[#keys+1]=k end; table.sort(keys)
        for i,k in ipairs(keys) do if i>100 then break end; line(properties,k..'  |  '..tostring(attrs[k]),40) end
        show('Properties')
    end
    local function refresh()
        generation=generation+1; local ticket=generation; clear(tree)
        local roots=options.roots(); local queue={}; local count,scanned=0,0; local query=filter.Text:lower()
        for i=math.min(#roots,350),1,-1 do queue[#queue+1]={obj=roots[i],depth=0} end
        task.spawn(function()
            while alive and ticket==generation and #queue>0 and count<350 and scanned<2000 do
                local item=table.remove(queue); local obj=item.obj; scanned=scanned+1
                if query=='' or (obj.Name..' '..obj.ClassName):lower():find(query,1,true) then
                count=count+1
                local row=new('Frame',tree,{Size=UDim2.new(1,-5,0,42),BackgroundTransparency=1,LayoutOrder=count})
                local toggle=button(row,expanded[obj] and '−' or '+',function() expanded[obj]=not expanded[obj]; refresh() end); toggle.Position=UDim2.fromOffset(math.min(item.depth,6)*9,0); toggle.Size=UDim2.fromOffset(38,40)
                local b=button(row,obj.Name..'  ['..obj.ClassName..']',function() inspect(obj) end); b.Position=UDim2.fromOffset(44+math.min(item.depth,6)*9,0); b.Size=UDim2.new(1,-44-math.min(item.depth,6)*9,0,40); b.TextTruncate=Enum.TextTruncate.AtEnd
                end
                if (expanded[obj] or query~="") and item.depth<20 then
                    local children=obj:GetChildren(); if #children<=2000 then table.sort(children,function(a,b) return a.Name<b.Name end) end
                    for i=math.min(#children,350,math.max(0,2000-#queue)),1,-1 do queue[#queue+1]={obj=children[i],depth=item.depth+1} end
                end
                if scanned%25==0 then task.wait() end
            end
            if alive and ticket==generation then log('Explorer: '..count..' rows (maximum 350)') end
        end)
    end
    local reload=button(pages.Explorer,'Refresh tree',refresh); reload.Size=UDim2.new(1,0,0,44)
    connect(filter.FocusLost,function() refresh() end)
    local analyze=button(pages.Source,'Analyze local source',function()
        report=nil; preview.Text=''; local snapshot=source.Text; if #snapshot>limit() then log('Source exceeds selected budget'); return end
        if activeJob then activeJob:cancel() end
        local job=Analyzer.start(snapshot,Analyzer.restoreProfile(profile),{large=largeMode,giant=giantMode,batchSize=512}); activeJob=job
        task.spawn(function()
            local start=os.clock()
            while not job.done do
                if not alive or activeJob~=job or source.Text~=snapshot then job:cancel(); break end
                local progress=job:step()
                if progress then status.Text=string.format('%s • %d/%d',progress.phase,progress.processed,progress.total); task.wait() end
            end
            if not alive or activeJob~=job then return end; activeJob=nil
            if source.Text~=snapshot then log('Source changed; analysis discarded'); return end
            local result=job.result; if not result.verified then log(result.reason); return end
            report=result; renderSuggestions(); preview.Text=Analyzer.preview(result)
            log(string.format('%d suggestions • %.1f ms',#result.items,(os.clock()-start)*1000)); show('Suggestions')
        end)
    end); analyze.Size=UDim2.new(options.readSource and .57 or 1,-3,0,42)
    if options.readSource then
        local read=button(pages.Source,'Read selection',function()
            local ok,text=pcall(options.readSource,selected); if ok and type(text)=='string' then checkpoint(); source.Text=text; report=nil; log('Studio source loaded') else log('Select a script in Studio first') end
        end); read.Position=UDim2.new(.57,3,0,0); read.Size=UDim2.new(.43,-3,0,42)
    end
    local use=button(pages.Preview,'Use preview in editor (not in game)',function()
        if not report or not report.canApply or report.source~=source.Text then log('No verified edits, or source changed: analyze again'); return end
        checkpoint(); source.Text=preview.Text; report=nil; log('Preview copied into local editor only'); show('Source')
    end); use.Size=UDim2.new(1,0,0,42)
    connect(source:GetPropertyChangedSignal('Text'),function() if report and report.source~=source.Text then status.Text='Source changed • reanalyze before using preview' end end)
    show('Source'); log('Offline analyzer ready')
    local function resize()
        local compact=root.AbsoluteSize.Y<400
        local h=compact and 34 or 40
        title.Size=UDim2.new(1,-110,0,h)
        tabs.Position=UDim2.fromOffset(8,h+2)
        body.Position=UDim2.fromOffset(8,h+53)
        body.Size=UDim2.new(1,-16,1,-h-85)
    end
    connect(root:GetPropertyChangedSignal('AbsoluteSize'),resize); resize()
    refresh()
    root.Destroying:Connect(function() alive=false; generation=generation+1; for _,c in ipairs(connections) do c:Disconnect() end end)
    return root
end
return mount

end)()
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
