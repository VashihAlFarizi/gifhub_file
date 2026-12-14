local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

CameraFixTargetEvent = {

}

local this = CameraFixTargetEvent

function CameraFixTargetEvent.Awake(sceneEvent)
    LogUtils.Debug("CameraFixTargetEvent Awake")
    this.table = json.decode(sceneEvent.luaData, 1).CameraFixTargetEvent
    local position = GameObject.Find(this.table.target).transform
    if nil ~= position then
        position.gameObject:SetActive(false)
    end
end

function CameraFixTargetEvent.OnEnter(sceneEvent)
    if not sceneEvent.enabled then
        return
    end
    sceneEvent.enabled = false
    if this.table.delayTime > 0 then
        coroutine.start(
            function ()
                coroutine.wait(this.table.delayTime)
                RoomMgr.uxtool:CameraFixTargetChange(GameObject.Find(this.table.target).transform, this.table.focusInSpeed, this.table.moveBackToMe)
            end)
    else
	    RoomMgr.uxtool:CameraFixTargetChange(GameObject.Find(this.table.target).transform, this.table.focusInSpeed, this.table.moveBackToMe)
	end
end

function CameraFixTargetEvent.DoTrigger(sceneEvent, pid, fromClient)
    if not sceneEvent.enable or not RoomMgr.uxtool:IsMe(pid) then
        return
    end
    this.OnEnter(sceneEvent)
end

return CameraFixTargetEvent
