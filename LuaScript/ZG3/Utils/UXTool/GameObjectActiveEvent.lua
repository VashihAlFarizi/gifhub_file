local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

GameObjectActiveEvent = {

}

local this = GameObjectActiveEvent

function GameObjectActiveEvent.Awake(sceneEvent)
	LogUtils.Debug("GameObjectActiveEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).GameObjectActiveEvent
	this.target = GameObject.Find(this.table.target)
end

function GameObjectActiveEvent.DoTrigger(sceneEvent, pid, fromClient)
	if nil == this.target then
		LogUtils.Error("GameObjectActiveEvent 目标没有指定", sceneEvent.gameObject.name)
		return
	end

	if this.table.delayTime > 0 then
		sceneEvent:Invoke("ActiveGameObject", this.table.delayTime)
	else
		this.ActiveGameObject(sceneEvent)
	end
end

function GameObjectActiveEvent.ActiveGameObject(sceneEvent)
	this.target:SetActive(this.table.isEnable)
end

function GameObjectActiveEvent.OnDrawGizmos(sceneEvent)

end

return GameObjectActiveEvent