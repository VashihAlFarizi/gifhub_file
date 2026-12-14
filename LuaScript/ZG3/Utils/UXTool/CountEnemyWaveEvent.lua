local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils

CountEnemyWaveEvent = {

}

local this = CountEnemyWaveEvent

function CountEnemyWaveEvent.Awake(sceneEvent)
	LogUtils.Debug("CountEnemyWaveEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CountEnemyWaveEvent
end

function CountEnemyWaveEvent.DoTrigger(sceneEvent, pid, fromClient)
	if not sceneEvent.enable or (fromClient and not RoomMgr.uxtool:IsMe(pid)) then
		return
	end

	if this.table.delayTime > 0 then
		sceneEvent:Invoke("ShowWave", this.table.delayTime)
	else
		this.ShowWave(sceneEvent)
	end
end

function CountEnemyWaveEvent.ShowWave(sceneEvent)
	RoomMgr.uxtool:ShowEnemyWave(this.table.currentWave, this.table.totalWave, not this.table.isHide)
end

return CountEnemyWaveEvent