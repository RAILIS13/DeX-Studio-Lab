local function lowerFirst(s) return s:sub(1,1):lower()..s:sub(2) end
local function clean(s)
    s=s:gsub('[^%w_ ]',' '):gsub('%s+(%w)',function(c) return c:upper() end):gsub('%s','')
    if s=='' or not s:match('^[%a_]') then return nil end
    s=lowerFirst(s); if Tokenizer.keywords[s] then s=s..'Value' end
    return s
end
local function generic(v)
    return v:match('^[vualp]%d+$') or v:match('^[vualp]_[ualp]_%d+$') or v:match('^[vualp]_%d+$') or v:match('^var_?%d+$') or v:match('^arg_?%d+$') or v:match('^tmp_?%d+$') or v:match('^local_?%d+$')
end
local function literal(t)
    if t and t.kind=='string' then return t.value:match('^["\']([%w_ ]+)["\']$') end
end

return {clean=clean,generic=generic,literal=literal}
