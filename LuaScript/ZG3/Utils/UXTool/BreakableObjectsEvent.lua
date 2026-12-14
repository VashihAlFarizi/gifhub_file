local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local TimerMgr = LTClient.Engine.TimerMgr

BreakableObjectsEvent = {

}

local this = BreakableObjectsEvent

function BreakableObjectsEvent.Awake(sceneEvent)
	LogUtils.Debug("BreakableObjectsEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).BreakableObjectsEvent
	sceneEvent.gameObject:SetActive(false)
end

function BreakableObjectsEvent.OnEnter(sceneEvent)
	local breakableObjects = GameObject.Find(this.table.breakableObjects)
	if nil ~= breakableObjects then
		if this.table.delayTime > 0 then
			TimerMgr:Delay(this.table.delayTime, this.table.delaybreak, nil)
		else
			breakableObjects:BrokenObj()
		end
	end
end

function BreakableObjectsEvent.delaybreak(obj, sceneEvent)
	local breakableObjects = GameObject.Find(this.table.breakableObjects)
	breakableObjects:BrokenObj()
end

function BreakableObjectsEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-BreakableObjectsEvent") then
	-- 	sceneEvent.name.."-BreakableObjectsEvent"
	-- end
end

return BreakableObjectsEvent