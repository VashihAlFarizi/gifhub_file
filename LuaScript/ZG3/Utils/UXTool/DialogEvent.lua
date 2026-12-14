local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

DialogEvent = {

}

local this = DialogEvent

function DialogEvent.Awake(sceneEvent)
	LogUtils.Debug("DialogEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).DialogEvent
end

function DialogEvent.DoTrigger(sceneEvent, pid, fromClient)
	if this.table.jobId ~= 0 and not RoomMgr.uxtool:IsMyJob(this.table.jobId) then
		return
	end
	LogUtils.Debug ("DialogEvent", this.table.dialogId)
	if this.table.delayTime > 0 then
		sceneEvent:Invoke("Play", this.table.delayTime)
	else
		this.Play(sceneEvent)
	end
end

function DialogEvent.Play(sceneEvent)
	RoomMgr.uxtool:ShowDialog(this.table.dialogId)
end

function DialogEvent.OnDrawGizmos(sceneEvent)

end

return DialogEvent