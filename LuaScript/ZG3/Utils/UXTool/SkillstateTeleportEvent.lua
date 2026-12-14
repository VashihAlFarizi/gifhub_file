local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

SkillstateTeleportEvent = {

}

local this = SkillstateTeleportEvent

function SkillstateTeleportEvent.Awake(sceneEvent)
	LogUtils.Debug("SkillstateTeleportEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).SkillstateTeleportEvent
	this.target = GameObject.Find(this.table.target).transform
end

function SkillstateTeleportEvent.OnEnter(sceneEvent)
	RoomMgr.uxtool:CastSkillAndTeleport(this.target.position, this.table.skillState)
end

return SkillstateTeleportEvent