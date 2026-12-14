local PanelId = require("ZG3/GUI/Engine/PanelId")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local CoroutineManager = require("ZG3/Engine/Coroutine/CoroutineManager")
local GuiMgr = ZG3.GUI.GuiMgr
local GuiUtils = ZG3.Utils.GuiUtils
local UIVisibleMode = ZG3.Utils.GuiUtils.UIVisibleMode
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelMgrCsharp = ZG3.Manager.PanelManager
local MessageManager = require("ZG3/Manager/MessageManager")
local UIVisibleModeState = require("ZG3/GUI/Engine/UIVisibleModeState")
local LuaDataMgr = nil --没法相互引用.....

local yield = coroutine.yield
local M = 
{
    abandonLoad = false, --是否禁止UI动态加载
    isScreenPanelShow = false, --是否大面板显示(规定不能同时显示两个大面板)
    screenPanelId = 0, --显示的大面板ID
}

local this = M

-- LuaDataManager.lua的Init调用了
function M.Init()
    PanelMgrCsharp.Instance.luaPanelMgr = this
    LuaDataMgr = require("ZG3/Manager/LuaDataManager")
end

--加载面板
function M.Load(panelId, notShowAfterLoad)
    if GuiMgr.panelCache:get_Item(panelId) == nil then
        local wait = ResourceMgr.LoadResource( GuiMgr.panelCache:GetUICacheEntry(panelId).path, typeof(UnityEngine.GameObject), false)
        yield(wait)
        GuiMgr.panelCache:UILoadComplete(panelId, wait.Resource, notShowAfterLoad)
    else
        GuiMgr.panelCache:UILoadComplete(panelId, nil, notShowAfterLoad)
    end
end

--面板是否可以显示
local function CheckCanPanelShow(id)
    if id == PanelId.CARD_GROUP_PANEL or
    id == PanelId.PVP_MATCH_PANEL or
    id == PanelId.TEMP_TELEPORT or
    id == PanelId.TEAM_CENTER_PANEL or
    id == PanelId.TEAM_MATCH_PANEL then
        return not this.isScreenPanelShow or this.screenPanelId == id
    end
    if id == PanelId.FENG_LING then
        return (not this.isScreenPanelShow or this.screenPanelId == id) and not LuaDataMgr.InSimpleChatMode
    end
    return true
end

--动态显示或隐藏UI前会调用这个
local function OnPanelVisibleChange(id, isShow)
    -- if id == PanelId.CARD_GROUP_PANEL or
    -- id == PanelId.PVP_MATCH_PANEL or
    -- id == PanelId.TEMP_TELEPORT or
    -- id == PanelId.TEAM_CENTER_PANEL or
    -- id == PanelId.TEAM_MATCH_PANEL or
    -- id == PanelId.PACK_EQUIP_NEW or
    -- id == PanelId.FENG_LING then
    --     this.screenPanelId = id
    --     this.isScreenPanelShow = isShow
    -- end
    -- if id == PanelId.DIALOG or
    -- id == PanelId.ARENA_END then
    --     if isShow and this.screenPanelId ~= id then
    --         if this.isScreenPanelShow then
    --             this.Close(this.screenPanelId)
    --         end
    --         GuiUtils.SetUIVisibleMode(UIVisibleMode.FRONT, UIVisibleModeState.ScreenPanelDisplay)
    --         MessageManager.SendButtonMessage(EventConstants.BC_QUICK_MENU_DISPLAYMORE_CLOSE)
    --     end
    --     this.screenPanelId = id
    --     this.isScreenPanelShow = isShow
    -- end

    --有些小框会在大面板中显示
    --下面是所有通过checkShow来显示但是又不隐藏之前的面板的情况
    if id == PanelId.HUD
        or id == PanelId.GATHER_HUD
        or id == PanelId.PVP_NOTICE
        or id == PanelId.WorldHUD
        or id == PanelId.TIPS
        or id == PanelId.SPLITDIALOG
        or id == PanelId.GATHER_PROGRESS
        or id == PanelId.BUILDING_MENU  --hud
        or id == PanelId.CHANGE_NAME
        or id == PanelId.BUY_VITALITY
        or id == PanelId.MESSAGE
        or id == PanelId.CONNECTING
        or id == PanelId.RESET_POINT
        or id == PanelId.FURNITURE_UPDATE_ADD
        or id == PanelId.TUTORIAL_MAIN
        or id == PanelId.CHANGE_PET_NAME
        or id == PanelId.CHAT_MESSAGE
        or id == PanelId.SHOWER_PROMPT_PANEL
        or id == PanelId.SHOP_MORE
        or id == PanelId.SHARE_PANEL
        or id == PanelId.INSTAGRAM_PANEL
        or id == PanelId.SHOP_PROP_PANEL
        or id == PanelId.LEVEL_UP_PANEL
		or id == PanelId.NPC_CHATDIALOG
        then
        return
    end

    if isShow and this.screenPanelId ~= id then
        if this.isScreenPanelShow then
            this.Close(this.screenPanelId)
        end
    end
    this.screenPanelId = id
    this.isScreenPanelShow = isShow
    
end

--动态加载入口，会触发OnShow
function M.CheckShow(panelId, data)
    if this.abandonLoad then return end
    if not CheckCanPanelShow(panelId, true) then return end
	MessageManager.SendButtonMessage(EventConstants.MESSAGE_ON_OPEN_PANEL,nil)
    OnPanelVisibleChange(panelId, true)
    PanelMgrCsharp.Instance:CheckShowFromLua(panelId, data)
	
end

--动态关闭面板入口
function M.Close(panelId, data)
    local go = GuiMgr.panelCache:get_Item(panelId)
    if go ~= nil and go.activeSelf then
        OnPanelVisibleChange(panelId, false)
    end
    PanelMgrCsharp.Instance:CloseFromLua(panelId, data)
end

function M.ClearAll()
    this.isScreenPanelShow = false
    this.screenPanelId = 0
    PanelMgrCsharp.Instance:ClearAll()
end

function M.SetActiveById(id, visible)
    local panel = GuiMgr.Instance.panelCache:GetUICacheObject(id)
    if panel then
        panel:SetActive(visible)
    end
end

-- 关闭当前大面板，并且显示ui层
function M.CloseScreenPanel()
    if (this.screenPanelId > 0 and this.isScreenPanelShow) then
        this.Close(this.screenPanelId, nil)
        GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.ALL)
    end
end

-- 是否有大面板显示
function M.HasScreenPanel()
    return (this.screenPanelId > 0 and this.isScreenPanelShow)
end

return M


