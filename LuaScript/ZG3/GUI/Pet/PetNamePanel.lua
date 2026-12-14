--base require
local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
--slc base
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
--end

local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PetMgr = ZG3.Manager.PetMgr
local GuiUtils = ZG3.Utils.GuiUtils

--usege: 不需要操作ui等显示
-- PanelManager.CheckShow(PanelId.CHANGE_PET_NAME, {12345})

local PetNamePanel = {
}

local M = PetNamePanel
local this = PetNamePanel

function M.Awake(go)
    this.obj = go

    this.NewNameLabel = UIUtils.FindChildComponent(go, "PETHINTSBG/ChatTypeBG/ChatLabel", UILabel)

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHANGENAME_CONFIRM, this.OnConfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CHANGENAME_CLOSE, this.OnCloseButtonClick)

end

function M.OnShow(msg)
    this.petId = 0
    if nil ~= msg.data then
        this.petId = msg.data[1]
        UnityClassUtils.LogUtils.Debug("this.petId:"..this.petId)
    end
end

function M.Start()

end

function M.OnDestroy()

end

function M.OnConfirmButtonClick(msg)
	local newName = this.NewNameLabel.text
	if UnityClassUtils.HeroMgr.Instance:CheckNameLengthLegal(newName) then
        PetMgr.Instance:SendChangeNameMessage(this.petId, newName)
        this.OnCloseButtonClick(msg)
    end
end

function M.OnCloseButtonClick(msg)
    PanelManager.Close(PanelId.CHANGE_PET_NAME, nil)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.ALL)

    -- if (PanelManager.isScreenPanelShow and PanelManager.screenPanelId > 0) then

    -- else
    --     GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.ALL)
    -- end
    
end

return PetNamePanel