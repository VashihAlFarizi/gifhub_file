local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance

AnnouncementEvent = {

}

local this = AnnouncementEvent

function AnnouncementEvent.Awake(sceneEvent)
	LogUtils.Debug("AnnouncementEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).AnnouncementEvent
end

function AnnouncementEvent.DoTrigger(sceneEvent, pid, fromClient)
	if not sceneEvent.enable or (fromClient and not RoomMgr.uxtool:IsMe(pid)) then
		return
	end
	if this.table.delayTime > 0 then
		sceneEvent:Invoke("Play", this.table.delayTime)
	else
		this.Play()
	end
end

function AnnouncementEvent.Play(sceneEvent)
	local id = this.table.id
	if id < 0 then
		id = 0
	end
	RoomMgr.uxtool:ShowAnnouncement(id);
end

function AnnouncementEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-AnnouncementEvent") then
	-- 	sceneEvent.name.."-AnnouncementEvent"
	-- end
end

return AnnouncementEvent