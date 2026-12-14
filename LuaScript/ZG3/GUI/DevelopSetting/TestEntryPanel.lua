local PanelId = require("ZG3/GUI/Engine/PanelId")
local EventConstants = require("ZG3/Constants/EventConstants")
local GameDataMgr = ZG3.Engine.GameDataMgr
local RaidConfig = LTConfig.RaidConfig
local LogUtils = LTClient.Utils.LogUtils
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local GuiMgr = ZG3.GUI.GuiMgr
local MessageManager = require("ZG3/Manager/MessageManager")
local LuaUtils = ZG3.Utils.LuaUtils
local GmUtils = ZG3.Utils.GmUtils
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")

TestEntryPanel =
{
    CREATE_CHAR_SCENE_ID = 20000062
}

local this = TestEntryPanel

function TestEntryPanel.Awake(go)
    this.gameObject = go
    this.childRootObj = go.transform:Find("ChildRoot").gameObject
    
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_CLOSE, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_CREATE_CHAR, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_SHOW_GLASS_MASK, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_GLASS_MASK_BREAK, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_CAMERA_INTRO, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_GYRO, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_CAMERA_ANIMATION, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_TYPE_NAME, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_CHOOSE_SEX, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_FINGER_TOUCH_MOVE, this.EntryBtnHandler)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_DEV_TEST_ENTRY_PRE_GUIDE, this.EntryBtnHandler)
end

function TestEntryPanel.OnShow(msg)
    this.childRootObj:SetActive(true)
end

function TestEntryPanel.OnDestroy()
    TestEntryPanel = nil
end

local btnHandler =
{
    [EventConstants.BC_DEV_TEST_ENTRY_CLOSE] = function(msg)
        this.childRootObj:SetActive(false)
    end,
    
    [EventConstants.BC_DEV_TEST_ENTRY_CREATE_CHAR] = function(msg)
        -- 检查一下当前场景是不是兰若寺
        local currentRaidCfg = RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId)
        if currentRaidCfg ~= nil then
            if currentRaidCfg.SceneId ~= this.CREATE_CHAR_SCENE_ID then
                PanelManager.CheckShow(PanelId.TEMP_SYS_MESSAGE, "请切换到兰若寺场景")
                return
            end
        else
            LogUtils.Error("RaidConfig not found, ID =", LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId)
            return
        end
        
        GuiMgr.Instance:HideAllPanels()
        PanelManager.CheckShow(PanelId.RAID_EXIT_BTN, nil)
        PanelManager.CheckShow(PanelId.QUICK_MENU, nil)
        PanelManager.CheckShow(PanelId.CREATE_CHAR, nil)
		this.childRootObj:SetActive(false)
    end,
    
    [EventConstants.BC_DEV_TEST_ENTRY_SHOW_GLASS_MASK] = function(msg)
        PanelManager.CheckShow(PanelId.GLASS_MASK, nil)
        this.childRootObj:SetActive(false)
    end,
    
    [EventConstants.BC_DEV_TEST_ENTRY_GLASS_MASK_BREAK] = function(msg)
        MessageManager.SendMessage(EventConstants.BREAK_GLASS_MASK, nil)
        this.childRootObj:SetActive(false)
    end,
    
    [EventConstants.BC_DEV_TEST_ENTRY_CAMERA_INTRO] = function(msg)
        PanelManager.CheckShow(PanelId.CAMERA_INTRO_PANEL, nil)
        this.childRootObj:SetActive(false)
    end,
    [EventConstants.BC_DEV_TEST_GYRO] = function(msg)
        if not GameDataMgr.Instance.cameraManager.IsGyroActive then
            GameDataMgr.Instance.cameraManager.gyroEulerLimitMax = Vector2.New(10, 20)
            GameDataMgr.Instance.cameraManager.gyroEulerLimitMin = Vector2.New(-10, -20)
            GameDataMgr.Instance.cameraManager.gyroEulerScale = Vector2.New(0.4, 0.4)
            GameDataMgr.Instance.cameraManager:ActiveGyro()
        else
            GameDataMgr.Instance.cameraManager:UnActiveGyro()
        end
        this.childRootObj:SetActive(false)
    end,
    [EventConstants.BC_DEV_TEST_CAMERA_ANIMATION] = function(msg)
        LuaUtils.PlayEffect(53100546, Vector3.zero)
        this.childRootObj:SetActive(false)
    end,
    
    [EventConstants.BC_DEV_TEST_ENTRY_TYPE_NAME] = function(msg)
        PanelManager.CheckShow(PanelId.TYPE_NAME_PANEL, nil)
        this.childRootObj:SetActive(false)
    end,
    
    [EventConstants.BC_DEV_TEST_ENTRY_CHOOSE_SEX] = function(msg)
        PanelManager.CheckShow(PanelId.CHOOSE_SEX_PANEL, nil)
        this.childRootObj:SetActive(false)
    end,
    
    [EventConstants.BC_DEV_TEST_ENTRY_FINGER_TOUCH_MOVE] = function(msg)
        PanelManager.CheckShow(PanelId.FINGER_TOUCH_MOVE_PANEL, nil)
        this.childRootObj:SetActive(false)
    end,
    [EventConstants.BC_DEV_TEST_ENTRY_PRE_GUIDE] = function(msg)
        this.childRootObj:SetActive(false)
        if LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId == RaidConfig.xinshoustart then
            PanelManager.CheckShow(PanelId.CAMERA_INTRO_PANEL, nil)
        else
            GmUtils.EnterRaid(RaidConfig.xinshoustart)
        end
        -- GameDataMgr.Instance.gmDelegate:GmAskEnterRaid(RaidConfig.xinshoustart);
        -- PanelManager.CheckShow(PanelId.CAMERA_INTRO_PANEL, nil)
    end,
}

function TestEntryPanel.EntryBtnHandler(msg)
    btnHandler[msg.eventId](msg)
end

return TestEntryPanel