local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local GuiUtils = ZG3.Utils.GuiUtils

local BlueprinttipsPanel =
{
    
}

local M = BlueprinttipsPanel
local this = BlueprinttipsPanel

function M.Awake(go)
    this.MessageLabel = UIUtils.FindChildComponent(go, "MessageBG/MessageLabel", UILabel)
    
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_PRINT_TIPS_PANEL_CLOSE, this.OnCloseClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_BLUE_PRINT_TIPS_PANEL_TRANSFORM, this.GoToBluePrintPanel)
end

function M.OnShow(msg)
    this.itemId = tonumber(msg.Body)

    if this.itemId ~= nil and this.itemId > 0 then
        local itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.itemId)
        if itemConfig ~= nil then
            local itemName = UnityClassUtils.LanguageString.GetLang(itemConfig.Name)
            this.MessageLabel.text = UnityClassUtils.LanguageString.GetLang("1001790", itemName)
        end
    end
end

function M.Destroy()
    
end

function M.GoToBluePrintPanel(msg)
    PanelManager.Close(PanelId.BLUE_PRINT_TIPS_PANEL)

    if this.itemId ~= nil and this.itemId > 0 then
        local itemConfig = UnityClassUtils.ItemConfig.GetConfig(this.itemId)
        if itemConfig ~= nil then
            local bluePrintConfig = UnityClassUtils.BlueprintConfig.GetConfig(itemConfig.BluePrintId)
            if bluePrintConfig ~= nil then
                GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
                PanelManager.CheckShow(PanelId.BLUEPRINT, itemConfig.BluePrintId)
            end
        end
    end
end

function M.OnCloseClick(msg)
    PanelManager.Close(PanelId.BLUE_PRINT_TIPS_PANEL)
end

return BlueprinttipsPanel