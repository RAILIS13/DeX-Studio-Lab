-- Exact ranges into the existing Notepad text, never a second source buffer.
local Batches = {}
Batches.MAX_BYTES = 12000
Batches.MAX_LINES = 200
local function continuation(byte)
    return byte and byte >= 128 and byte < 192
end
function Batches.plan(source, byteLimit, lineLimit)
    assert(type(source) == 'string', 'Expected source text')
    byteLimit = math.max(4, math.floor(byteLimit or Batches.MAX_BYTES))
    lineLimit = math.max(1, math.floor(lineLimit or Batches.MAX_LINES))
    local ranges, start, line = {}, 1, 1
    while start <= #source do
        local ceiling = math.min(#source, start + byteLimit - 1)
        local segment = string.sub(source,start,ceiling)
        local lastNewline, count, cursor = nil, 0, 1
        while cursor <= #segment do
            local n = string.find(segment, '\n', cursor, true)
            if not n then break end
            lastNewline, count, cursor = start+n-1, count + 1, n + 1
            if count >= lineLimit then break end
        end
        local finish = ceiling
        if count >= lineLimit or (ceiling < #source and lastNewline) then
            finish = lastNewline
        elseif ceiling < #source then
            while finish >= start and continuation(string.byte(source, finish + 1)) do finish -= 1 end
            if finish>start and string.byte(source,finish)==13 and string.byte(source,finish+1)==10 then finish-=1 end
            if finish < start then finish = ceiling end -- malformed input fallback
        end
        local endsWithNewline = string.byte(source, finish) == 10
        local endLine = line + count - (endsWithNewline and 1 or 0)
        ranges[#ranges+1] = {first=start, last=finish, firstLine=line, lastLine=endLine,
            continued=start > 1 and string.byte(source,start-1) ~= 10,
            splitLine=finish < #source and not endsWithNewline}
        start, line = finish + 1, line + count
    end
    return ranges
end
function Batches.part(source, range)
    return string.sub(source, range.first, range.last)
end
return Batches
