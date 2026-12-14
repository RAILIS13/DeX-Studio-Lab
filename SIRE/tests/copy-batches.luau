local B=require('../src/Integration/Viewer/CopyBatches')
local cases=0
local function check(s, bytes, lines)
    local plan=B.plan(s,bytes,lines)
    local reconstructed={}; local previous=0; local line=1
    for _,r in ipairs(plan) do
        local chunk=B.part(s,r)
        assert(r.first==previous+1 and r.last>=r.first)
        assert(#chunk<=bytes and #chunk>0)
        assert(r.firstLine==line)
        local _,newlines=chunk:gsub('\n','')
        assert(newlines<=lines)
        assert(r.lastLine==line+newlines-(chunk:sub(-1)=='\n' and 1 or 0))
        assert(r.splitLine==(r.last<#s and chunk:sub(-1)~='\n'))
        assert(utf8.len(chunk)~=nil,'split UTF8 character')
        line+=newlines; previous=r.last
        reconstructed[#reconstructed+1]=chunk
    end
    assert(table.concat(reconstructed)==s)
    cases+=1
end
for _,s in ipairs({'','a','\n','\n\n','a\r\nb\r\n','a\nb\nc','áéíóú😀漢字','-- comment\nlocal x = [=[hello\nworld]=]\n',string.rep('😀',200),string.rep('x',100000),string.rep('abc\n',300000)}) do
    for _,b in ipairs({4,7,20,12000}) do check(s,b,200) end
end
local seed=71
local function rnd(n) seed=(seed*48271)%2147483647; return seed%n+1 end
local parts={'abc','\n','\r\n','😀','á','汉',' ', '\t','[=[',']=]','local v1=1\n'}
for i=1,2000 do
    local t={}
    for j=1,rnd(180) do t[j]=parts[rnd(#parts)] end
    check(table.concat(t),rnd(120)+3,rnd(40))
end
print('PASS '..cases..' exact copy batch tests')
