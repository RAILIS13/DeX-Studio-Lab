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
