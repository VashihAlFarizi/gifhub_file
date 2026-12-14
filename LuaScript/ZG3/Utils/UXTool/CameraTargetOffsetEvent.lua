local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

CameraTargetOffsetEvent = {

}

local this = CameraTargetOffsetEvent

function CameraTargetOffsetEvent.Awake(sceneEvent)
	LogUtils.Debug("CameraTargetOffsetEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CameraTargetOffsetEvent
end

function CameraTargetOffsetEvent.DoTrigger(sceneEvent, pid, fromClient)
	if not sceneEvent.enable or not RoomMgr.uxtool:IsMe(pid) then
		return
	end
	if this.table.delayTime > 0 then
		sceneEvent:Invoke("SetTargetOffset", this.table.delayTime)
	else
		this.SetTargetOffset(sceneEvent)
	end
end

function CameraTargetOffsetEvent.SetTargetOffset(sceneEvent)
	RoomMgr.uxtool:CameraTargetOffset(this.table.cameraSmoothingTime, this.table.cameraSmoothingSpeed, this.table.cameraTargetOffset)
end

function CameraTargetOffsetEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-CameraTargetOffsetEvent") then
	-- 	sceneEvent.name.."-CameraTargetOffsetEvent"
	-- end
end

return CameraTargetOffsetEvent