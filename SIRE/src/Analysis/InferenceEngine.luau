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
