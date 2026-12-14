local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance
local RecieverType = ZG3.Share.RecieverType

CameraEvent = {

}

local this = CameraEvent

function CameraEvent.Awake(sceneEvent)
	LogUtils.Debug("CameraEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CameraEvent
	this.deltaFixed = Vector3.New(this.table.deltaFixed.x, this.table.deltaFixed.y, this.table.deltaFixed.z)
end

function CameraEvent.DoTrigger(sceneEvent, pid, fromClient)
	LogUtils.Debug("CameraEvent DoTrigger")
	if this.table.type == RecieverType.Self then
		if not sceneEvent.enable or (fromClient and not RoomMgr.uxtool:IsMe(pid)) or this.table.isInProcessing or not this.NeedTween(sceneEvent) then
			LogUtils.Debug("CameraEvent DoTrigger return 1")
			return
		end
	elseif this.table.type == RecieverType.Team then
		if not sceneEvent.enable or this.table.isInProcessing or not this.NeedTween() then
			LogUtils.Debug("CameraEvent DoTrigger return 2")
			return
		end
	elseif this.table.type == RecieverType.All then

	end
	LogUtils.Debug("CameraEvent DoTrigger set isInProcessing")
	sceneEvent.enable = false
	this.table.isInProcessing = true
	--print(0)
	if this.table.delayTime and this.table.delayTime > 0 then
		--print(1)
		sceneEvent:Invoke("TweenCamera", this.table.delayTime)
	else
		--print(2)
		this.TweenCamera(sceneEvent)
	end
	--print(3)
end

function CameraEvent.TweenCamera(sceneEvent)
	RoomMgr.uxtool:TweenCamera(sceneEvent, this.table.TargetHorizonAngle, this.table.TargetVerticalAngle, this.table.RemainHorizonAngle,
		this.table.RemainVerticalAngle, this.table.RemainDistance, this.table.ChangeDuration, this.deltaFixed,
		this.table.easeType, this.table.TargetDistance)
end

function CameraEvent.SetVal(se, newVal)
	RoomMgr.uxtool:SetVal(newVal)
end

function CameraEvent.SetFixed(se, newVal)
	RoomMgr.uxtool:SetFixed(newVal)
end

function CameraEvent.CameraTweenComplete(sceneEvent)
	RoomMgr.uxtool:CameraTweenComplete(sceneEvent)
end

function CameraEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-CameraEvent") then
	-- 	sceneEvent.name.."-CameraEvent"
	-- end
end

function CameraEvent.NeedTween(sceneEvent)
	return RoomMgr.uxtool:NeedTweenCamera(this.table.RemainDistance, this.table.TargetDistance, this.deltaFixed
		, this.table.TargetHorizonAngle, this.table.TargetVerticalAngle, this.table.RemainHorizonAngle, this.table.RemainVerticalAngle)
end

function CameraEvent.SetTargetDistance(se, TargetDistance)
	this.table.TargetDistance = TargetDistance
end

function CameraEvent.SetIsInProcessing(se, isInProcessing)
	this.table.isInProcessing = isInProcessing
end

return CameraEvent

