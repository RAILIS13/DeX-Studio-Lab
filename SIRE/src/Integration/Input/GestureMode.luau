-- Decide once when the movement crosses the threshold; never convert scrolling to drag.
local Mode={}
function Mode.choose(previous,elapsed,canDrag)
    return previous or (canDrag and elapsed>=0.45 and 'drag' or 'scroll')
end
return Mode
