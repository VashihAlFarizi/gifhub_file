local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local GameDataMgr = ZG3.Engine.GameDataMgr
local PlayerPrefs = UnityEngine.PlayerPrefs
local MessageManager = require("ZG3/Manager/MessageManager")

local NoviceOperationPanel =
{
    TOTAL_BG_COUNT = 2,
    bgTexMap = {},
    curBgCount = 0,
}

local M = NoviceOperationPanel
local this = NoviceOperationPanel

function M.Awake(go)
    this.obj = go

    for i = 1, this.TOTAL_BG_COUNT do
        this.bgTexMap[i] = UIUtils.FindChildGo(go, "BG" .. i)
    end

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_GUIDE_OPERATE_PANEL_CLICK, this.OnCloseButtonClick)
end

function M.OnShow(msg)
    
end

function M.Start()
    this.curBgCount = PlayerPrefs.GetInt("NewerGuideOperationPanelTip_" .. tostring(GameDataMgr.Instance.myId)) + 1
    
    this.ShowBgById(this.curBgCount)
    PlayerPrefs.SetInt("NewerGuideOperationPanelTip_" .. tostring(GameDataMgr.Instance.myId), this.TOTAL_BG_COUNT)
end

function M.OnClose()
    
end

function M.OnDestroy()
    
end

function M.ShowBgById(id)
    for i = 1, this.TOTAL_BG_COUNT do
        if i == id then
            if this.bgTexMap[i].activeSelf == false then
                this.bgTexMap[i]:SetActive(true)
            end
        else
            if this.bgTexMap[i].activeSelf == true then
                this.bgTexMap[i]:SetActive(false)
            end
        end
    end
end

function M.OnCloseButtonClick(msg)
    if this.curBgCount < this.TOTAL_BG_COUNT then
        this.curBgCount = this.curBgCount + 1
        this.ShowBgById(this.curBgCount)
    else
        PanelManager.Close(PanelId.NOVICE_OPERATION_PANEL, nil)
        MessageManager.SendMessage(EventConstants.MESSAGE_LOGIN_END_OPEN_NEXT_PANEL, nil)
    end
end

return NoviceOperationPanel
