local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

EnemyIntroductionEvent = {

}

local this = EnemyIntroductionEvent

function EnemyIntroductionEvent.Awake(sceneEvent)
	LogUtils.Debug("EnemyIntroductionEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EnemyIntroductionEvent
end

function EnemyIntroductionEvent.OnEnter(sceneEvent)
	if not sceneEvent.enabled then
		return
	end

	sceneEvent.enabled = false
	if this.table.delayTime > 0 then
		sceneEvent:Invoke("ShowIntroduction", this.table.delayTime)
	else
		this.ShowIntroduction(sceneEvent)
	end
end

function EnemyIntroductionEvent.ShowIntroduction(sceneEvent)
	RoomMgr.uxtool.ShowEnemyIntroduction (
					this.table.enemyName, tostring(this.table.bounty), this.table.weakness, GameObject.Find(this.table.pos).transform, this.table.duration, this.table.height)
end

function EnemyIntroductionEvent.OnDrawGizmos(sceneEvent)

end

return EnemyIntroductionEvent