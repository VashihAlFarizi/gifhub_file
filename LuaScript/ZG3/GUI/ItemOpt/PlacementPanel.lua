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



local PlacementPanel = 
{


}
local M = PlacementPanel
local this = PlacementPanel


local delayTime = 0.5
local stepTime = 0.1

function M.Awake(go)
--Button
    this.obj = go

--Title
    this.TitleLabel = UIUtils.FindChildComponent(go, "PlacementBG/PlacementTopBG/PropLabel", UILabel)

--LeftInfo
    this.LItemIcon = UIUtils.FindChildComponent(go, "PlacementBG/DemandGrid/Prop", UISprite)
    this.LNeedCount = UIUtils.FindChildComponent(go, "PlacementBG/NeedPropNumberBG/NeedLabel", UILabel)
    this.LHaveCount = UIUtils.FindChildComponent(go, "PlacementBG/NeedPropNumberBG/HaveLabel", UILabel)
--RightInfo
    this.RItemIcon = UIUtils.FindChildComponent(go, "PlacementBG/ProduceGrid/Prop", UISprite)
    this.RNeedCount = UIUtils.FindChildComponent(go, "PlacementBG/ProduceGrid/NumberBG/NeedLabel", UILabel)
    this.RHaveCount = UIUtils.FindChildComponent(go, "PlacementBG/ProduceGrid/NumberBG/HaveLabel", UILabel)

--
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PLACEMENT_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PLACEMENT_CONFIRM, this.OnConfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PLACEMENT_MINUS_DOWN, this.OnMinusButtonDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PLACEMENT_MINUS_UP, this.OnMinusButtonUp)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PLACEMENT_ADD_DOWN, this.OnAddButtonDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PLACEMENT_ADD_UP, this.OnAddButtonUp)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PLACEMENT_DISP_TIPS, this.OnDispTipsClick)
end

function M.Initialize()
    this.isMinusButtonDown = false
    this.isAddButtonDown = false
    this.isStartQuickModify = false
    this.deltaTime = 0
end

--[[
msg.data[1]     iconName
msg.data[2]     left have
msg.data[3]     left need   虽然2,3的意义完全不一样
msg.data[4]     right have
msg.data[5]     right need
msg.data[6]     callback
]]
function M.OnShow(msg)
    this.cellItemData = UnityClassUtils.ItemConfig.GetConfig(msg.data[1])

    --this.TitleLabel.text = ""
    this.LItemIcon.spriteName = this.cellItemData.Icon
    this.RItemIcon.spriteName = this.cellItemData.Icon

    this.LHaveCount.text = msg.data[2]
    this.LNeedCount.text = "/"..msg.data[3]
    this.RHaveCount.text = msg.data[4]
    this.RNeedCount.text = "/"..msg.data[5]

    if msg.data[3] == 0 then
        this.LHaveCount.color = UnityClassUtils.ColorRed
        this.LNeedCount.color = UnityClassUtils.ColorRed
    else
        this.LHaveCount.color = UnityClassUtils.ColorWhite
        this.LNeedCount.color = UnityClassUtils.ColorWhite
    end
    --理论上不可能
    if msg.data[4] == msg.data[5] then
        this.RHaveCount.color = UnityClassUtils.ColorWhite
    else
        this.RHaveCount.color = UnityClassUtils.ColorRed
    end
    
    this.minNum = msg.data[4]
    if msg.data[5] > msg.data[3] + msg.data[4] then
        this.maxNum = msg.data[3] + msg.data[4]
    else
        this.maxNum = msg.data[5]
    end
    this.currentNum = msg.data[4]
    this.RBaseCount = msg.data[4]
    this.RMaxCount = msg.data[5]

    this.callbackID = msg.data[6]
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
    PanelManager.Close(PanelId.FURNITURE_UPDATE_ADD, nil)
end

function M.OnConfirmButtonClick()
    MessageManager.SendMessage(this.callbackID, this.currentNum - this.RBaseCount)
    this.OnCloseButtonClick()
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
        --为了效率喽
        if this.currentNum == this.RMaxCount then
            this.RHaveCount.color = UnityClassUtils.ColorRed
        end
        this.currentNum = this.currentNum - 1
    end
    this.LHaveCount.text = this.currentNum - this.RBaseCount
    this.RHaveCount.text = this.currentNum

end

function M.AddNum()
    if this.currentNum >= this.maxNum then
        this.currentNum = this.maxNum
    else
        this.currentNum = this.currentNum + 1
        --为了效率喽
        if this.currentNum == this.RMaxCount then
            this.RHaveCount.color = UnityClassUtils.ColorWhite
        end
    end
    this.LHaveCount.text = this.currentNum - this.RBaseCount
    this.RHaveCount.text = this.currentNum

end

function M.OnDispTipsClick(msg)
    local tempTipsCell = msg.target.gameObject:GetComponent(typeof(UISprite))
    PanelManager.CheckShow(PanelId.TIPS, {this.cellItemData.Id, tempTipsCell.transform.position,
    tempTipsCell.width, tempTipsCell.height})
end

return PlacementPanel