local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

CommonTeleportEvent = {

}

local this = CommonTeleportEvent

function CommonTeleportEvent.Awake(sceneEvent)
	LogUtils.Debug("CommonTeleportEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CommonTeleportEvent
	local position = GameObject.Find(this.table.position).transform
	if position then
		position.gameObject:SetActive(false)
	end
end

function CommonTeleportEvent.OnEnter(sceneEvent)
	if not sceneEvent.enabled then
		return
	end
	if table.getn(this.table.startEffectId) <= 0 or this.table.endEffectId <= 0 then
		LogUtils.Error("Effect ID错误，请检查Event:", sceneEvent.eventId)
	end
	local startEffectTime = 0
	for i = 1, table.getn(this.table.startEffectId) do
		local tmp = RoomMgr.uxtool:PlayEffect(this.table.startEffectId[i])
		if tmp > this.table.startEffectTime then
			startEffectTime = tmp
		end
	end
	sceneEvent:Invoke("Teleport", startEffectTime) -- 播放结束后传送
	sceneEvent.enable = false
end

function CommonTeleportEvent.Teleport(sceneEvent)
	local position = GameObject.Find(this.table.position).transform
	RoomMgr.uxtool.CommonTeleportCameraMove (this.table.time, position.position)
	sceneEvent:Invoke("TeleportEnd", this.table.time)
end

function CommonTeleportEvent.TeleportEnd(sceneEvent)
	RoomMgr.uxtool:PlayEffect(this.table.endEffectId)
end

function CommonTeleportEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-CommonTeleportEvent") then
	-- 	sceneEvent.name.."-CommonTeleportEvent"
	-- end
end

return CommonTeleportEvent