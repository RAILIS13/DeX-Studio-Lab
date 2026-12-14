-- Pure text post-processing. No script handles, bytecode, execution or network.
local AutomaticNames = {}
function AutomaticNames.run(source, analyzer, pause, current)
    if type(source) ~= 'string' or #source == 0 then return source, 'Empty source', 0 end
    if #source > 1000000 then return source, 'Source exceeds analysis budget', 0 end
    local job = analyzer.start(source, nil, {large=true,giant=#source>160000,batchSize=2048})
    while not job.done do
        if current and not current() then job:cancel(); return source,'Cancelled',0 end
        local _, result = job:step()
        if result then
            if result.verified and result.canApply and type(result.output)=='string' then
                return result.output, 'Verified names', result.editCount or 0
            end
            return source, result.reason or 'No verified changes', 0
        end
        if pause then pause() end
    end
    return source, 'No verified changes', 0
end
return AutomaticNames
