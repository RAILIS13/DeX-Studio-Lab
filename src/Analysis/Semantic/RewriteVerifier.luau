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
