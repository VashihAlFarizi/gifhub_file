local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

local CameraAnimationEvent = {

}

local this = CameraAnimationEvent

function CameraAnimationEvent.Awake(sceneEvent)
	LogUtils.Debug("CameraAnimationEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CameraAnimationEvent
end

function CameraAnimationEvent.DoTrigger(sceneEvent, pid, fromClient)
	if not sceneEvent.enable or not RoomMgr.uxtool:IsMe(pid) then
		return
	end
	if this.table.delayTime > 0 then
		sceneEvent:Invoke("PlayAni", this.table.delayTime)
	else
		this.PlayAni()
	end
end

function CameraAnimationEvent.PlayAni(sceneEvent)
	local pos = Vector3.New(0, 0, 0)
	local go = GameObject.Find(this.table.position)
	if go then
		local position = go.transform
		if nil ~= position then
			pos = position.position
		end
	end
	RoomMgr.uxtool:PlayCameraAni(this.table.cameraAni, this.table.isHideUI, this.table.isResetUI, this.table.isResetCamera, pos)
end

function CameraAnimationEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-CameraAnimationEvent") then
	-- 	sceneEvent.name.."-CameraAnimationEvent"
	-- end
end

return CameraAnimationEvent

