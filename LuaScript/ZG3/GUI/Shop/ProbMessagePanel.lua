local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local ProbMessagePanel = 
{
}
local M = ProbMessagePanel
local this = ProbMessagePanel

function M.Awake(go)

    this.obj = go

    this.ElementTemplate = UIUtils.FindChildGo(go, "Root/MessageLabelTemplate")
    this.ElementParent = UIUtils.FindChildComponent(go, "Root/UpdateBG/LabelPanel/table", UITable)

    this.luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_CLOSE_PROB_PANEL, this.OnConfirmButtonClick)
end

function M.OnShow(msg)
    this.showContent = msg.Body
    local tempLocalizationIDs = UnityClassUtils.StrSplit(this.showContent, ";")
    for i = 1, #tempLocalizationIDs do
        this.CreateMessageLine(UnityClassUtils.LanguageString.GetLang(tempLocalizationIDs[i]))
    end
    this.ElementParent:Reposition()
end

function M.OnConfirmButtonClick()
    PanelManager.Close(PanelId.SHOP_PROP_PANEL)
end

function M.CreateMessageLine(content)
    local obj = NGUITools.AddChild(this.ElementParent.gameObject, this.ElementTemplate)
    if not obj.activeSelf then
        obj:SetActive(true)
    end
    local label = obj:GetComponent(typeof(UILabel))
    label.text = content
    local labelWidth = label.width
    local labelHeight = label.height
    local bc = obj:GetComponent(typeof(UnityEngine.BoxCollider))
    bc.center = Vector3.New(labelWidth / 2, -labelHeight / 2, 0)
    bc.size = Vector3.New(labelWidth, labelHeight + this.ElementParent.padding.y * 2, 0)
end
function M.OnClose()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_CLOSE_PROB_PANEL, this.OnConfirmButtonClick)
end
return ProbMessagePanel