local LogUtils = LTClient.Utils.LogUtils
local Coroutine = require("ZG3/Engine/Coroutine/Coroutine")

local CoroutineManager = 
{
}
local this = CoroutineManager

function CoroutineManager.Init()
    this.coroutineList = {}
end

function CoroutineManager.OnUpdate()
    local list = this.coroutineList
    this.coroutineList = {}
    
    for i = 1, #list do
        local coInternal = list[i]
        if not coInternal.isCanceled then
            local hasNext = coInternal:MoveNext()
            if hasNext then
                table.insert(this.coroutineList, coInternal)
            end
        end
    end
end

local resume = coroutine.resume
local create = coroutine.create
function CoroutineManager.StartCoroutine(coFunc, ...)
    local co = create(coFunc)
    local arg = {...}
    local status, wait = resume(co, unpack(arg))
    local coInternal = Coroutine:New(co, wait, nil, nil)
    
    -- not finished yet
    if status == true and coInternal:HasNext() then
        table.insert(this.coroutineList, coInternal)
    else
        if not status then
            local msg = debug.traceback(co, wait)
            LogUtils.Error(msg)
        end
        coInternal:Finish()
    end
    
    return coInternal
end

-- params: coroutine function, coroutine function params, callback function, callback params
function CoroutineManager.StartCoroutineWithCallback(coFunc, ...)
    -- last two params should be onReadyCallback, callbackParams
    local arg = {...}
    local length = #arg
    if length < 2 then
        LogUtils.Error("Length of arguments should not be less than 3. Failed to call StartCoroutineWithCallback")
        return nil
    end
    
    -- copy coroutine function params
    local coFuncParams = {}
    for i = 1, length - 2 do
        table.insert(coFuncParams, arg[i])
    end
    local co = create(coFunc)
    local status, wait = resume(co, unpack(coFuncParams))
    local coInternal = Coroutine:New(co, wait, arg[length - 1], arg[length])
    
    -- not finished yet
    if status == true and coInternal:HasNext() then
        table.insert(this.coroutineList, coInternal)
    else
        coInternal:Finish()
    end
    
    return coInternal
end

function CoroutineManager.CancelCoroutine(coInternal)
    local num = table.getn(this.coroutineList)
    for i = 0, num do
        if this.coroutineList[i] == coInternal then
            this.coroutineList[i].isCanceled = true
            break
        end
    end
end

function CoroutineManager.OnDestroy()
    this.coroutineList = nil
    this.instance = nil
end

this.Init()
return CoroutineManager