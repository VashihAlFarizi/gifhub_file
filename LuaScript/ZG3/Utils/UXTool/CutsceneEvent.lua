local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

CutsceneEvent = {

}

local this = CutsceneEvent

function CutsceneEvent.Awake(sceneEvent)
	LogUtils.Debug("CutsceneEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).CutsceneEvent
end

function CutsceneEvent.OnEnter(sceneEvent)
	if this.table.isHide then
		Cutscene.Destroy(this.table.cutsceneName)
	else
		Cutscene.Play(this.table.cutsceneName)
	end
end

function CutsceneEvent.DoTrigger(sceneEvent, pid, fromClient)
	
	if not sceneEvent.enable or not RoomMgr.uxtool:IsMe(pid) then
	
		return
	end
	
	this.OnEnter(sceneEvent)
end

function CutsceneEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-CutSceneEvent") then
	-- 	sceneEvent.name.."-CutSceneEvent"
	-- end
end

return CutsceneEvent

