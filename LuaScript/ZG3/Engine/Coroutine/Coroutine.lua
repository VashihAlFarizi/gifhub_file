local LogUtils = LTClient.Utils.LogUtils
local resume = coroutine.resume
local status = coroutine.status
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")

local Coroutine = 
{
}

function Coroutine:New(co, wait, onReadyCallback, callbackParams)
    local instance = {}
    setmetatable(instance, self)
    self.__index = self
    instance:Construct(co, wait, onReadyCallback, callbackParams)
    return instance
end

function Coroutine:Construct(co, wait, onReadyCallback, callbackParams)
    self.isDone = false
    self.isCanceled = false
    self.co = co
    self.wait = wait
    self.onReadyCallback = onReadyCallback
    self.callbackParams = callbackParams
end

function Coroutine:Finish()
    self.isDone = true
    if self.onReadyCallback ~= nil then
        self.onReadyCallback(self.callbackParams)
    end
end

function Coroutine:HasNext()
    -- wait status
    if self.wait ~= nil and not WaitableUtils.IsWaitDone(self.wait) then
        return true
    end
    
    -- co status
    local coStatus = status(self.co) ~= "dead"
    return coStatus
end

function Coroutine:MoveNext()
    -- wait has not finished yet
    if self.wait ~= nil and not WaitableUtils.IsWaitDone(self.wait) then
        return true
    end
    
    -- move forward
    local callStatus = nil
    callStatus, self.wait = resume(self.co)
    -- error or done
    if not callStatus or status(self.co) == "dead" then
        -- resume is called in protected mode, so error msg is return to self.wait
        if not callStatus then
            local msg = debug.traceback(self.co, self.wait)
            LogUtils.Error(msg)
        end
        self:Finish()
        return false
    end
    
    return true
end

return Coroutine

