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
