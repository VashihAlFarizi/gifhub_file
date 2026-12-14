local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local GuiUtils = ZG3.Utils.GuiUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

TeleportEvent = {

}

local this = TeleportEvent

function TeleportEvent.Awake(sceneEvent)
	LogUtils.Debug("TeleportEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).TeleportEvent
	this.Position = GameObject.Find(this.table.Position).transform
	this.facing = Vector3.New(this.table.facing.x, this.table.facing.y, this.table.facing.z)
	this.Position.gameObject:SetActive(false)
end

function TeleportEvent.DoTrigger(sceneEvent, pid, fromClient)
	if nil == this.Position then
		LogUtils.Error ("TeleportEvent 目标未指定", sceneEvent.gameObject.name)
		return
	end
	if "0" == this.table.cameraAni then
		LogUtils.Warn ("TeleportEvent的cameraani为0", sceneEvent.gameObject.name)
	end
	RoomMgr.uxtool.StartTeleport(sceneEvent, this.Position, this.table.PlayerSkillState, this.table.isHideUI, this.table.isResetUI
		, this.table.startFacing, this.facing, this.table.cameraAni, this.table.resetCameraTweenTime, this.table.cameraMoveTime, this.table.playerDelayTime)
end

function TeleportEvent.OnEnter(sceneEvent)
	if this.table.isHideUIOnEnter then
		--GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
	end
end

function TeleportEvent.OnDrawGizmos(sceneEvent)

end

return TeleportEvent