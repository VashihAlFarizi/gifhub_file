local LogUtils = LTClient.Utils.LogUtils
local Input = UnityEngine.Input
local Time = UnityEngine.Time

local WaitableUtils = 
{
}

function WaitableUtils.IsWaitDone(wait)
    local checkFlagProperty = function()
        if wait.isDone == false then
            return false
        else
            return true
        end
    end

    -- some userdata may not contain flag property, so call check function in protected mode here
    local status, result = pcall(checkFlagProperty)
    if status and not result then
        return false
    end
    
    return true
end


local yield = coroutine.yield
----------------------------------------------------------------
-- 等待屏幕点击
----------------------------------------------------------------
function WaitableUtils.WaitClick(msg)
    LogUtils.Debug('点击继续:' .. msg)
    while not (Input.GetMouseButtonUp(0)) do
        yield(1)
    end
    LogUtils.Debug(msg)
    yield(WaitableUtils.WaitTime(0.1))
end

----------------------------------------------------------------
-- 等待一段时间
----------------------------------------------------------------
function WaitableUtils.WaitTime(d)
    local t1 = Time.time + d
    yield(1)
    while Time.time < t1 do
        yield(2)
    end
end

return WaitableUtils

