local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance

local PvpWarningPanel =
{
    
}

local M = PvpWarningPanel
local this = PvpWarningPanel

function M.Awake(go)
    this.obj = go

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PVP_WARNING_YES, this.OnYesButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PVP_WARNING_NO, this.OnNoButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PVP_WARNING_CLOSE, this.OnCloseButtonClick)
end

function M.OnShow(msg)
    this.cityName = msg.data[0]
    this.goToType = msg.data[1] -- 1:run 2:walk 3:motor
end

function M.Start()

end

function M.OnDestroy()

end

function M.OnYesButtonClick(msg)
    PanelManager.Close(PanelId.PVP_RAID_TIP, nil)
    WorldMapMgr:BeginGoToRaid(this.cityName, this.goToType)
end

function M.OnNoButtonClick(msg)
    PanelManager.Close(PanelId.PVP_RAID_TIP, nil)
end

function M.OnCloseButtonClick(msg)
    PanelManager.Close(PanelId.PVP_RAID_TIP, nil)
end

return PvpWarningPanel