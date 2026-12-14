local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local PanelId = require("ZG3/GUI/Engine/PanelId")
local GuiUtils = ZG3.Utils.GuiUtils
local EventConstants = require("ZG3/Constants/EventConstants")
local EasyTouchMgr = ZG3.GUI.EasyTouchMgr.GetInstance()
local GameDataMgr = ZG3.Engine.GameDataMgr
local GeneralModelConfig = LTConfig.GeneralModelConfig
local GmUtils = ZG3.Utils.GmUtils
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local MessageManager = require("ZG3/Manager/MessageManager")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local QuickMenuPanel = require("ZG3/GUI/Menu/QuickMenuPanel")
local RaidType = LT.Game.RaidType
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local GuiMgr = ZG3.GUI.GuiMgr
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local BaseUIOrientation = ZG3.GUI.Orientation.BaseUIOrientation
local FightManager = ZG3.Engine.FightManager
local Utils = require("ZG3/Utils/Utils")
local TAB_TYPE =
{
    Battle = 1,
    DisplayAndControl = 2,
    Other = 3,
}

local M = {
    selectTab = TAB_TYPE.Battle,
    tabs = {},
}

local this = M

--多选一
local function AddSelectGroup(selectStart, labelList, selectFunc)
    local selectGoList = {}
    local count = #labelList
    for i = 1,count do
        local go = NGUITools.AddChild(this.uiTable.gameObject, this.selectTemplate)
        go:SetActive(true)
        local uiLabel = go.transform:Find("Label").gameObject:GetComponent(typeof(UILabel))
        uiLabel.text = labelList[i]
        local selectGo = go.transform:Find("Select").gameObject
        selectGo:SetActive(i == selectStart)
        selectGoList[i] = selectGo
        local clickFunc = function(go)
            for j = 1,count do
                selectGoList[j]:SetActive(j == i)
            end
            selectFunc(i)
        end
        go:GetComponent(typeof(UIEventListener)).onClick = clickFunc
    end
end

--打钩
local function AddTick(isSelect, label, doFunc)
    local go = NGUITools.AddChild(this.uiTable.gameObject, this.checkTemplate)
    go:SetActive(true)
    local checkGo = go.transform:Find("Check").gameObject
    checkGo:SetActive(isSelect)
    local uiLabel = go.transform:Find("Label"):GetComponent(typeof(UILabel))
    uiLabel.text = label
    local clickFunc = function(go)
        local isActive = not checkGo.activeSelf
        checkGo:SetActive(isActive)
        doFunc(isActive)
    end
    go:GetComponent(typeof(UIEventListener)).onClick = clickFunc
end

--滑条
local function AddSlide(defaultValue, min, max, label, valueChangeFun)
    local go = NGUITools.AddChild(this.uiTable.gameObject, this.slideTemplate)
    go:SetActive(true)
    local slider = go:GetComponent(typeof(UISlider))
    local uiLabel = go.transform:Find("Label"):GetComponent(typeof(UILabel))
    uiLabel.text = label
    local uiLabelValue = go.transform:Find("Value").gameObject:GetComponent(typeof(UILabel))
    slider.value = (defaultValue - min) / (max - min)
    uiLabelValue.text = defaultValue
    local dragEndFunc = function()
        local value = slider.value * (max - min) + min
        valueChangeFun(value)
    end
    slider.onDragFinished = dragEndFunc
    EventDelegate.Add(slider.onChange, EventDelegate.Callback(function() 
        uiLabelValue.text = string.format("%.2f",slider.value * (max - min) + min)
    end, M))
end
--整数滑条
local function AddIntSlide(defaultValue, min, max, label, valueChangeFun)
    local go = NGUITools.AddChild(this.uiTable.gameObject, this.slideTemplate)
    go:SetActive(true)
    local slider = go:GetComponent(typeof(UISlider))
    local uiLabel = go.transform:Find("Label"):GetComponent(typeof(UILabel))
    uiLabel.text = label
    local uiLabelValue = go.transform:Find("Value").gameObject:GetComponent(typeof(UILabel))
    slider.value = (defaultValue - min) / (max - min)
    uiLabelValue.text = defaultValue
    local dragEndFunc = function()
        local value = Utils.Round(slider.value * (max - min) + min)
        valueChangeFun(value)
    end
    slider.onDragFinished = dragEndFunc
    EventDelegate.Add(slider.onChange, EventDelegate.Callback(function() 
        uiLabelValue.text = Utils.Round(slider.value * (max - min) + min)
    end, M))
end
--加一条线
local function AddLine()
    local go = NGUITools.AddChild(this.uiTable.gameObject, this.lineTemplate)
    go:SetActive(true)
end

--加一行文字
local function AddLabel(text)
    local go = NGUITools.AddChild(this.uiTable.gameObject, this.labelTemplate)
    go:SetActive(true)
    go:GetComponent(typeof(UILabel)).text = text
end

--分页设定
function M.AddTabs(labelList)
    local count = #labelList
    for i = 1,count do
        local go = NGUITools.AddChild(this.tabTable.gameObject, this.tabTemplate)
        go:SetActive(true)
        go.name = "tab"..i
        local label = go.transform:Find("Label"):GetComponent(typeof(UILabel))
        label.text = labelList[i]
        this.tabs[i] = go
        go:GetComponent(typeof(UIEventListener)).onClick = function ()
            this.selectTab = i
            this.RefreshTab()
            this.panelSv:ResetPosition()
        end
    end
    this.tabTable:Reposition()
end

function M.RefreshTab()
    NGUITools.DestroyChildren(this.uiTable.transform)
    for i = 1,#this.tabs do
        this.tabs[i]:GetComponent(typeof(UIButton)).isEnabled = (this.selectTab ~= i)
    end
    local devProfile = GameDataMgr.Instance.devProfile
    if this.selectTab == TAB_TYPE.Battle then
        AddTick(devProfile.allowClickCard, "点击直接使用卡牌", 
        function (isSelect)
            devProfile.allowClickCard = isSelect
        end)
        AddLine()
        AddTick(devProfile.modelHidingEnable, "开启随从显示超限隐藏模式", 
        function (isSelect)
            devProfile.modelHidingEnable = isSelect
            GameDataMgr.Instance.modelHidingEnable = isSelect
        end)
        AddLine()
        AddIntSlide(GameDataMgr.Instance.modelHidingMax, 0, 50, "随从超限不显示总数", function (value)
            GameDataMgr.Instance.modelHidingMax = value
            devProfile.modelHidingMax = value
        end)
        AddLine()
        AddSelectGroup(devProfile.selectTargetModel,{"优先距离最近","优先血量最低"},
        function (index)
            devProfile.selectTargetModel = index
            GameDataMgr.selectTargetModel = index
        end)
    elseif this.selectTab == TAB_TYPE.DisplayAndControl then
        AddLabel("切换UI排版位置方案（竖版）")
        AddSelectGroup(devProfile.extendUIStyleVer + 1, {"默认","方案1","方案2","方案3","方案4"},
        function (index)
            devProfile.extendUIStyleVer = index - 1
            if GuiMgr.Instance.IsScreenVertical then
                local uiOrientations = LuaUIMgr.uiRoot:GetComponentsInChildren(typeof(BaseUIOrientation), true)
                for i = 0,uiOrientations.Length - 1 do
                    uiOrientations[i]:OnSwitchOrientation(true, devProfile.extendUIStyleVer)
                end
                MessageManager.SendMessage(EventConstants.EXTEND_UI_STYLE_CHANGE, 0)
            end
        end)
        AddLabel("切换UI排版位置方案（横版）")
        AddSelectGroup(devProfile.extendUIStyleHor + 1, {"默认","方案1","方案2","方案3","方案4"},
        function (index)
            devProfile.extendUIStyleHor = index - 1
            if not GuiMgr.Instance.IsScreenVertical then
                local uiOrientations = LuaUIMgr.uiRoot:GetComponentsInChildren(typeof(BaseUIOrientation), true)
                for i = 0,uiOrientations.Length - 1 do
                    uiOrientations[i]:OnSwitchOrientation(false, devProfile.extendUIStyleHor)
                end
                MessageManager.SendMessage(EventConstants.EXTEND_UI_STYLE_CHANGE, 0)
            end
        end)
        AddLine()
        AddSelectGroup(devProfile.joystickMode + 1, {"不使用摇杆","摇杆出现在左下角","摇杆出现在右下角","摇杆出现在点击位置"},
        function (index)   
            devProfile.joystickMode = index - 1
            MessageManager.SendMessage(EventConstants.JOYSTICK_SETTING_REFRESH,
            {devProfile.joystickMode, devProfile.isJoystickTouchMove})
        end)
        AddLine()
        AddTick(devProfile.isJoystickTouchMove, "摇杆中心随手指移动", 
        function (isSelect)
            devProfile.isJoystickTouchMove = isSelect
            MessageManager.SendMessage(EventConstants.JOYSTICK_SETTING_REFRESH,
            {devProfile.joystickMode, devProfile.isJoystickTouchMove})
        end)
        AddTick(EasyTouchMgr.allowClickCastSkill, "允许点击操作释放技能", 
        function (isSelect)
            EasyTouchMgr.allowClickCastSkill = isSelect
            MessageManager.SendMessage(EventConstants.ALLOW_CLICK_SKILL,{isSelect})
        end)
        AddTick(devProfile.isShowTreat, "显示仇恨值", 
        function (isSelect)
            devProfile.isShowTreat = isSelect
        end)
        AddTick(devProfile.isShowBubble, "显示飘字", 
        function (isSelect)
            devProfile.isShowBubble = isSelect
        end)
        AddTick(devProfile.showViewUnitCollider, "显示模型交互collider", 
        function (isSelect)
            devProfile.showViewUnitCollider = isSelect
            GmUtils.ViewUnitCollider(isSelect)
        end)
        AddTick(devProfile.isAllowShowDescription, "显示卡牌描述", 
        function (isSelect)
            devProfile.isAllowShowDescription = isSelect
        end)
        AddTick(devProfile.isPvpShowMsgUseText, "关宁击杀消息卡牌显示文字", 
        function (isSelect)
            devProfile.isPvpShowMsgUseText = isSelect
        end)
        -- AddTick(devProfile.isTestAttribute, "使用测试人物随从属性", 
        -- function (isSelect)
        --     devProfile.isTestAttribute = isSelect
        --     --TODO 给服务端发送rpc
        -- end)
        AddSelectGroup(devProfile.hpType2, {"使用默认血条","使用三角血条","使用环型血条"},
        function (index)
            devProfile.hpType2 = index
        end)
    elseif this.selectTab == TAB_TYPE.Other then
        AddSlide(GameDataMgr.Instance.cameraManager.cameraDistance, 10, 50, "摄像机距离", function (value)
            GameDataMgr.Instance.cameraManager.cameraDistance = value
            devProfile.cameraDistance = value
        end)
        AddSlide(GameDataMgr.Instance.modelExtraScale, 0, 3, "模型额外缩放", function (value)
            GameDataMgr.Instance.modelExtraScale = value
            local units = GameDataMgr.Instance.playerUnits:GetUnits()
            local count = units.Count
            for i = 0,count - 1 do
                if units[i].PlayerObj ~= nil then
                    local cfg = GeneralModelConfig.GetConfig(units[i].GeneralModelId)
                    units[i].ModelSlot.body.transform.localScale = Vector3.one * cfg.ZoomRate * value
                end
            end
        end)
        AddSlide(GameDataMgr.Instance.myPlayerUnit.ClientData.Speed, 0, 5, "玩家速度", function (value)
            GmUtils.SetSpeed(value)
        end)
        AddTick(devProfile.showClickHint, "显示屏幕点击位置", 
        function (isSelect)
            devProfile.showClickHint = isSelect
        end)
        AddSlide(GameDataMgr.Instance.cameraManager.DelayResetSmoothingTime, 0, 5, "镜头缓动时间", function (value)
            --GameDataMgr.Instance.cameraManager:DelaySetSmoothing(value, GameDataMgr.Instance.cameraManager.DelayResetSmoothingSpeed)
        end)
        AddSlide(GameDataMgr.Instance.cameraManager.DelayResetSmoothingSpeed, 0, 10, "镜头缓动速度", function (value)
            GameDataMgr.Instance.cameraManager:DelaySetSmoothing(value)
        end)
        AddTick(devProfile.shouldChangeVAngle, "划屏调整镜头竖直角度",
        function(isSelect)
            devProfile.shouldChangeVAngle = isSelect
        end)
        AddTick(devProfile.changeTargetFixedInBattle, "战斗镜头移动",
        function(isSelect)
            devProfile.changeTargetFixedInBattle = isSelect
            GameDataMgr.Instance.cameraManager.changeTargetFixedInBattle = isSelect
        end)
        AddSlide(devProfile.inBattleFocusFactor, 0, 1, "战斗镜头移动参数", function (value)
            devProfile.inBattleFocusFactor = value
            GameDataMgr.Instance.cameraManager.inBattleFocusFactor = value
        end)
    end
    this.uiTable:Reposition()
end

function M.Awake(go)
    this.go = go
    this.uiTable = go.transform:Find("Panel/Content"):GetComponent(typeof(UITable))
    this.tabTable = go.transform:Find("Tabs"):GetComponent(typeof(UITable))
    this.panelSv = go.transform:Find("Panel"):GetComponent(typeof(UIScrollView))
    this.selectTemplate = go.transform:Find("SelectTemplate").gameObject
    this.checkTemplate = go.transform:Find("CheckTemplate").gameObject
    this.slideTemplate = go.transform:Find("SlideTemplate").gameObject
    this.tabTemplate = go.transform:Find("TabTemplate").gameObject
    this.lineTemplate = go.transform:Find("LineTemplate").gameObject
    this.labelTemplate = go.transform:Find("LabelTemplate").gameObject
    this.layoutTemplate = go.transform:Find("LayoutTemplate").gameObject

    this.AddTabs({"战斗","显示与操作","其他"})
    this.RefreshTab()

    local luaComponent = go:GetComponent(typeof(LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComponent,EventConstants.BC_DEVELOP_SETTING_CLOSE, this.DevelopSettingHandler)
end

function M.OnShow(msg)
    this.RefreshTab()
end

local btnEventHandler = 
{
    [EventConstants.BC_DEVELOP_SETTING_CLOSE] = function(msg)
        GameDataMgr.Instance:SaveDevProperty()
        LuaUtils.Close(PanelId.DELEVELOP_SETTING, nil)
    end,
}

function M.DevelopSettingHandler(msg)
    btnEventHandler[msg.eventId](msg)
end

return this