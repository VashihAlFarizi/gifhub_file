local LogUtils = LTClient.Utils.LogUtils
local ResourceMgr = ZG3.Engine.ResourceMgr
local CoroutineManager = require("ZG3/Engine/Coroutine/CoroutineManager")

local ResourceManager = 
{
}
local this = ResourceManager

function ResourceManager.Init()
    this.mgr = ResourceMgr.Instance
end

-- return: WaitForResourceLoad
-- call yield(waitRes) to wait for resource to be loaded
function ResourceManager.LoadResource(path, resType, needCache)
    return this.mgr:Load(path, resType, needCache, 0)
end

-- resource will be passed as the first parameter to callbackFunc
-- variable arguments will be passed as rest parameters to callbackFunc
function ResourceManager.LoadResourceWithCallback(path, resType, needCache, callbackFunc, ...)
    local args = {...}
    local func = function()
        local waitRes = this.mgr:Load(path, resType, needCache, 0)
        local yield = coroutine.yield
        yield(waitRes)
        
        callbackFunc(waitRes.Resource, unpack(args))
    end
    
    CoroutineManager.StartCoroutine(func)
end

-- return: WaitForSceneLoad 
function ResourceManager.LoadScene(sceneName)
    return this.mgr:LoadScene(sceneName)
end

function ResourceManager.ClearCache()
    this.mgr:ClearCache()
end

function ResourceManager.Instantiate(waitRes)
    -- params: wait resource, active, batch
    return this.mgr:Instantiate(waitRes, true, 1)
end

function ResourceManager.Destroy(gameObject)
    this.mgr:Destroy(gameObject)
end

function ResourceManager.UnloadUnusedResource(force)
    this.mgr:UnloadUnusedResource(force)
end

function ResourceManager.UnloadUnusedAtlas()
    this.mgr:UnloadUnusedAtlas()
end

this.Init()
return ResourceManager
