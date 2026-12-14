local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

DynamicCameraLockEvent = {

}

local this = DynamicCameraLockEvent

function DynamicCameraLockEvent.DoTrigger(sceneEvent, pid, fromClient)
	LogUtils.Debug ("DynamicCameraLockEvent", pid, fromClient, RoomMgr.uxtool:IsMe(pid))
	if not sceneEvent.enable then
		return
	end
	if this.table.delayTime > 0 then
		sceneEvent:Invoke("DynamicLock", this.table.delayTime)
	else
		this.DynamicLock(sceneEvent)
	end
end

function DynamicCameraLockEvent.Awake(sceneEvent)
	LogUtils.Debug ("DynamicCameraLockEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).DynamicCameraLockEvent
	local obj = GameObject.Find(this.table.scenePoint)
	--print(this.table.scenePoint, obj, getmetatable(obj))
	--print(obj.transform)
	this.scenePoint = obj.transform
	if nil ~= this.scenePoint then
		this.scenePoint.gameObject:SetActive(false)
	end
end

function DynamicCameraLockEvent.DynamicLock(sceneEvent)
	RoomMgr.uxtool:DynamicCameraLock(this.table.fixedCameraDistance, this.table.maxOnScreenDistance, this.table.minOnScreenDistence
		, this.table.dynamicCameraLockIndex, this.table.dynamicCameraLockConstant, this.table.enemyId, this.table.cameraSmoothingSpeed, this.scenePoint)
end

function DynamicCameraLockEvent.OnDrawGizmos(sceneEvent)

end

return DynamicCameraLockEvent