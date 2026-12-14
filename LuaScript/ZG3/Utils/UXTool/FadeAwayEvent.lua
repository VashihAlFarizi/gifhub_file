local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local FadeAwayTarget = ZG3.Share.FadeAwayTarget

FadeAwayEvent = {

}

local this = FadeAwayEvent

function FadeAwayEvent.Awake(sceneEvent)
	LogUtils.Debug("FadeAwayEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).FadeAwayEvent
	this.target = GameObject.Find(this.table.target).GetComponent(typeof(FadeAwayTarget))
end

function FadeAwayEvent.OnEnter(sceneEvent)
	this.target:Toggle(this.table.duration)
end

return FadeAwayEvent