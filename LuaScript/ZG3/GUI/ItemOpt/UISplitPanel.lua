local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local MessageManager = require("ZG3/Manager/MessageManager")


local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")



local UISplitPanel = 
{


}
local M = UISplitPanel
local this = UISplitPanel


local delayTime = 0.5
local stepTime = 0.1

function M.Awake(go)
--Button
    this.obj = go
    this.CloseButton = UIUtils.FindChildComponent(go, "SplitBG/CloseButton", UIButton)
    this.ConfirmButton = UIUtils.FindChildComponent(go, "SplitBG/DetermineBG", UIButton)
    this.MinusNumButton = UIUtils.FindChildComponent(go, "SplitBG/ReduceBG", UIButton)
    this.AddNumButton = UIUtils.FindChildComponent(go, "SplitBG/IncreaseBG", UIButton)

--Info
    this.ItemIcon = UIUtils.FindChildComponent(go, "SplitBG/DemandGrid/Prop", UISprite)
    this.ItemAboveIcon = UIUtils.FindChildComponent(go, "SplitBG/DemandGrid/Prop/PropAbove", UISprite)
    this.ItemCount = UIUtils.FindChildComponent(go, "SplitBG/DemandGrid/DemandQuantityBG/Number", UILabel)
    this.TitleLabel = UIUtils.FindChildComponent(go, "SplitBG/EjectTopBG/PropLabel", UILabel)


--
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SPLIT_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SPLIT_CONFIRM, this.OnConfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SPLIT_MINUS_DOWN, this.OnMinusButtonDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SPLIT_MINUS_UP, this.OnMinusButtonUp)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SPLIT_ADD_DOWN, this.OnAddButtonDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SPLIT_ADD_UP, this.OnAddButtonUp)
end

function M.Initialize()
    this.isMinusButtonDown = false
    this.isAddButtonDown = false
    this.isStartQuickModify = false
    this.deltaTime = 0
end

--msg.data[1]   iconID    [2] minNum  [3] maxNum  [4] currentNum  [5]EventConstants.ID for callback   [6] split/delete == true/false
function M.OnShow(msg)
    this.minNum = msg.data[2]
    this.maxNum = msg.data[3]
    this.currentNum = msg.data[4]
    this.callbackID = msg.data[5]

    UnityClassUtils.SetSprite(this.ItemIcon, msg.data[1])
    local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(msg.data[1])
    this.ItemIcon.width = UIItemOperationUtils.COMMON_ICON_SIZE
    this.ItemIcon.height = UIItemOperationUtils.COMMON_ICON_SIZE
    this.ItemAboveIcon.spriteName = ""
    if nil ~= tempItemConfig and tempItemConfig.Categry == 6 then
        this.ItemIcon.width = UIItemOperationUtils.DRAWING_ICON_SIZE
        this.ItemIcon.height = UIItemOperationUtils.DRAWING_ICON_SIZE
        UnityClassUtils.SetSprite(this.ItemAboveIcon, tempItemConfig.RelatedId)
    end

    this.ItemCount.text = this.currentNum

    if msg.data[6] == nil or msg.data[6] == false then
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang("1000186") --Localization
    else
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang("1000074")
    end
end

function M.Start()

end

function M.Update()
    if this.isAddButtonDown or this.isMinusButtonDown then
        this.deltaTime = this.deltaTime + Time.deltaTime
    end
    if this.deltaTime >= delayTime then
        if not this.isStartQuickModify then
            this.deltaTime = this.deltaTime - delayTime
            this.isStartQuickModify = true
        end
    end
    if this.isStartQuickModify then
        if this.isAddButtonDown then
            this.AddNum()
        else
            if this.isMinusButtonDown then
                this.MinusNum()
            end
        end
    end
end

function M.OnDestroy()

end


function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.SPLITDIALOG, nil)
end

function M.OnConfirmButtonClick()
    MessageManager.SendMessage(this.callbackID, this.currentNum)
    PanelManager.Close(PanelId.SPLITDIALOG, nil)
end

function M.OnMinusButtonDown()
    if this.isAddButtonDown then
        return
    end
    this.isMinusButtonDown = true
    this.isStartQuickModify = false
    this.deltaTime = 0
end

function M.OnMinusButtonUp()
    if not this.isMinusButtonDown then
        return 
    end
    if not this.isStartQuickModify then
        this.MinusNum()
    end
    this.isMinusButtonDown = false
    this.isStartQuickModify = false
end

function M.OnAddButtonDown()
    if this.isMinusButtonDown then
        return
    end
    this.isAddButtonDown = true
    this.isStartQuickModify = false
    this.deltaTime = 0

end

function M.OnAddButtonUp()
    if not this.isAddButtonDown then
        return 
    end
    if not this.isStartQuickModify then
        this.AddNum()
    end
    this.isAddButtonDown = false
    this.isStartQuickModify = false
end


function M.MinusNum()
    if this.currentNum <= this.minNum then
        this.currentNum = this.minNum
    else
        this.currentNum = this.currentNum - 1
    end
    this.ItemCount.text = this.currentNum
end

function M.AddNum()
    if this.currentNum >= this.maxNum then
        this.currentNum = this.maxNum
    else
        this.currentNum = this.currentNum + 1
    end
    this.ItemCount.text = this.currentNum
end

return UISplitPanel