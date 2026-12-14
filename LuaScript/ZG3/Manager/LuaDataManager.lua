local GameDataMgr = ZG3.Engine.GameDataMgr
local LuaUtils = ZG3.Utils.LuaUtils
-- local clientToLoginDelegate = require("ZG3/Service/AutoGen/ClientToLoginDelegate")
-- local clientToGameDelegate = require("ZG3/Service/AutoGen/ClientToGameDelegate")
-- local clientToGameSceneDelegate = require("ZG3/Service/AutoGen/ClientToGameSceneDelegate")
-- local clientToImDelegate = require("ZG3/Service/AutoGen/ClientToImDelegate")
-- local clientToMasterDelegate = require("ZG3/Service/AutoGen/ClientToMasterDelegate")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local RaidConfig = LTConfig.RaidConfig
local RaidType = LT.Game.RaidType
local FixedUpdateBeat = FixedUpdateBeat
local GameConfig = LTConfig.GameConfig
local DisplayMessageMgr = require("ZG3/GUI/Message/DisplayMessageMgr")
local Utils = require("ZG3/Utils/Utils")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local MessageConfig = LTConfig.MessageConfig
local LingConfig = LTConfig.LingConfig
local GeneralItemConfig = LTConfig.GeneralItemConfig
local ResourceMgr = ZG3.Engine.ResourceMgr

local M =
{
    planetIp = "",
    planetPort = 0,
    accountIp = "",
    accountPort = 0,
    OpenAutoGetEnemy = false,
    quickLoginPlayer = "111",
    quickLoginRaid = 0,
    useBundle = false,
    InSimpleChatMode = false, --是否处于极简聊天模式
    cacheCullingMask = 0, --缓存的主摄像机cullingMask
    inHangupMode = false, --是否处于挂机状态
    -- dropManager = nil, --掉落管理
    unitList = {} --lua的unit管理
}

local LuaDataMgr = M
local this = LuaDataMgr

local mt = {}
    mt.__index = function(obj, name)
	-- if name == "sceneDelegate" then
 --        if LuaDataMgr.isLocalScene then
 --            return LuaDataMgr.localSceneDelegate
 --        else
 --            return LuaDataMgr.realSceneDelegate
 --        end
 --    end
    return nil
end

function M.Init()
    this.gameDataMgr = ZG3.Engine.GameDataMgr.Instance
    this.guiMgr = ZG3.GUI.GuiMgr.Instance
    this.isOnPhone = LuaUtils.IsOnPhone()
    
    this.useBundle = ZG3.Engine.ResourceMgr.Instance.UseBundle
    this.cost = GameConfig.InitCostValue
    this.costBonus = 0.003	--费用和服务端同步后的平滑处理，每帧最多附加这么多值
	this.costSub = 0	--需要每帧附加的剩余平滑值
    setmetatable(this, mt)
    FixedUpdateBeat:Add(this.ChangeCost, this)
    PanelManager.Init()
end

function M.StartChangeCost()
    this.startChangeCost = true
    --关宁比较特殊 cost为0
    if GameDataMgr.Instance.myPlayerInfo.InfoLogin.RaidId == RaidConfig.PVPBattle then
        this.cost = 0
    end
    --print('StartChangeCost', this.startChangeCost, this.cost)
end

function M.ChangeCost()
    if not this.myPlayerUnit then
        this.myPlayerUnit = this.gameDataMgr.myPlayerUnit
        if this.myPlayerUnit then
            this.playerState = this.myPlayerUnit.State
        end
    end
    if not this.myPlayerUnit then
        --this.LogBattleError('no myPlayerUnit')
        return 
    end
    local deadCheck = GameConfig.IsDeadCostRegen or not this.myPlayerUnit.IsDead
    if this.startChangeCost and deadCheck then
        local deltaCost = GameConfig.CostPerSecond*Time.deltaTime

		if this.playerState and this.playerState.IsMove then
			deltaCost = deltaCost * GameConfig.CostMovingFactor
		end
        --平滑处理cost
		if this.costSub<0 then
			if this.costSub<this.costBonus then
				deltaCost = deltaCost - this.costBonus
				this.costSub = this.costSub + this.costBonus
			else
				deltaCost = deltaCost + this.costSub
				this.costSub = 0
			end
			--不允许回退费用，而是暂停增长
			if deltaCost < 0 then
				this.costSub = this.costSub - deltaCost
				deltaCost = 0
			end
		elseif this.costSub>0 then
			if this.costSub>this.costBonus then
				deltaCost = deltaCost + this.costBonus
				this.costSub = this.costSub - this.costBonus
			else
				deltaCost = deltaCost + this.costSub
				this.costSub = 0
			end
		end

		this.cost = this.cost + deltaCost
        --UnityEngine.Debug.Log('ChangeCost', this.cost, UnityEngine.Time.time)
        if LuaUIMgr.battleCardPanel then
            LuaUIMgr.battleCardPanel.RefreshCost()
        else
            -- this.LogBattleError('no battleCardPanel')
        end
    end
end

function M.LogBattleError(str)
    if not this.gameDataMgr or not this.gameDataMgr.myPlayerInfo then
        return
    end
    local raidId = this.gameDataMgr.myPlayerInfo.InfoLogin.RaidId
    local raidCfg = RaidConfig.GetConfig(raidId)
    if not raidCfg then return end
    if Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
        -- UnityEngine.Debug.Log(str)
    end
end

function M.PlayerInfoChange(id, info)
    this.myId = id
    this.info = info
end

-- When switch scene
function M.ClearGameData(raidId)
    this.raidId = raidId
    this.isLocalScene = false
    this.protectColorData = nil
    this.myPlayerUnit = nil
    this.playerState = nil
    this.isInPeaceArea = false
    this.unitList = {}
    DisplayMessageMgr.SetState(true)
end

function M.EnterClientScene()
    this.isLocalScene = true
    if this.localSceneDelegate == nil then
        -- this.localSceneDelegate = clientToGameSceneDelegate
    end
end

function M.RefreshDelegates()
	-- this.masterDelegate = clientToMasterDelegate
	--sceneDelegate 客户端副本和服务端副本有所不同
	-- this.realSceneDelegate = clientToGameSceneDelegate
	-- this.gameDelegate = clientToGameDelegate
    -- this.imDelegate = clientToImDelegate
    -- this.loginDelegate = clientToLoginDelegate
end

--When Log Out
function M.LogOut()
    this.cacheDelegate = false
    this.inHangupMode = false --登出时重置挂机状态
end

-- 切换极简聊天模式
function M.ChangeSimpleChatMode()
    if not this.InSimpleChatMode then --打开极简聊天
        this.InSimpleChatMode = true
        PanelManager.CheckShow(PanelId.MAP_VIEW, nil)
        this.cacheCullingMask = this.gameDataMgr.MainCamera.cullingMask
        this.gameDataMgr.MainCamera.cullingMask = 0
        --this.gameDataMgr.MainCamera.gameObject:SetActive(false)
        PanelManager.SetActiveById(PanelId.MINI_MAP_VIEW, false)
        PanelManager.SetActiveById(PanelId.HUD, false)
        PanelManager.SetActiveById(PanelId.DROP, false)
        PanelManager.SetActiveById(PanelId.DEPLOY_CLOCK, false)
        this.gameDataMgr:ChangeSimpleChatState(true)
        local raidId = GameDataMgr.Instance.myPlayerInfo.InfoLogin.RaidId
        local raidCfg = RaidConfig.GetConfig(raidId)
        if Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
            PanelManager.SetActiveById(PanelId.BATTLE_CARD_PANEL, false)
            if this.gameDataMgr:IsPlayerSheShou() or (LuaDataMgr.gameDataMgr:IsPlayerYiShi() and this.gameDataMgr.openAutoGetEnemyModel>0) then
                PanelManager.SetActiveById(PanelId.NORMAL_SKILL_CHANGE, false)
            end
        end
        LuaUIMgr.channelChatPanel.input.reopenAfterChangeScene = true
    else --关闭极简聊天
        this.gameDataMgr.MainCamera.cullingMask = this.cacheCullingMask
        --this.gameDataMgr.MainCamera.gameObject:SetActive(true)
        PanelManager.Close(PanelId.MAP_VIEW, nil)
        PanelManager.SetActiveById(PanelId.MINI_MAP_VIEW, true)
        PanelManager.SetActiveById(PanelId.HUD, true)
        PanelManager.SetActiveById(PanelId.DROP, true)
        PanelManager.SetActiveById(PanelId.DEPLOY_CLOCK, true)
        this.gameDataMgr:ChangeSimpleChatState(false)
        local raidId = GameDataMgr.Instance.myPlayerInfo.InfoLogin.RaidId
        local raidCfg = RaidConfig.GetConfig(raidId)
        if Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
            PanelManager.SetActiveById(PanelId.BATTLE_CARD_PANEL, true)
            if this.gameDataMgr:IsPlayerSheShou() or (LuaDataMgr.gameDataMgr:IsPlayerYiShi() and this.gameDataMgr.openAutoGetEnemyModel>0) then
                PanelManager.SetActiveById(PanelId.NORMAL_SKILL_CHANGE, true)
            end
        end
        --在操作都执行完之后再置回标记变量
        this.InSimpleChatMode = false
        LuaUIMgr.channelChatPanel.input.reopenAfterChangeScene = false
    end
end

function M.ShowAddItemsMessage(items)
    if items then
        --print('ShowAddItemsMessage 111111111', items.Count)
        for i=1,items.Count do
            local item = items:get_Item(i-1)
            --print('ShowAddItemsMessage 2222222222', item.ItemTemplateId)
            local cfg = GeneralItemConfig.GetConfig(item.ItemTemplateId)
            if cfg then
                --print('show GetItem', cfg.Name)
                local quality = cfg.Quality
                -- local color = this.dropManager.GetLabelColorStrByQuality(quality)
                -- DisplayMessageMgr.ShowMessage(MessageConfig.GetItem, nil, nil, color, cfg.Name)
            end
        end
    end
end

function M.ShowAddLingMessage(item)
    local cfg = LingConfig.GetConfig(item.SpiritTemplateId)
    if cfg then
        local quality = item.Quality
        -- local color = this.dropManager.GetLabelColorStrByQuality(quality)
        -- DisplayMessageMgr.ShowMessage(MessageConfig.GetItem, nil, nil, color, cfg.Name)
    end
end

-- 根据是否在安全区控制战斗相关UI显示
function M.ChangeBattleUIs(inPeaceArea, raidId)
    -- print('ChangeBattleUIs', inPeaceArea, tostring(raidId))
    local raidCfg = RaidConfig.GetConfig(raidId)
    if Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
        this.isInPeaceArea = inPeaceArea
        local vi = true
        if inPeaceArea then vi = false end
        if not this.InSimpleChatMode then
            if LuaUIMgr.battleCardPanel then
                if not vi then
                    LuaUIMgr.battleCardPanel.ResetAllCardsAndUIs()
                end
                LuaUIMgr.battleCardPanel.gameObject:SetActive(vi)
            end
            if LuaUIMgr.normalSkillChange then
                LuaUIMgr.normalSkillChange.gameObject:SetActive(vi)
            end
        end
        if LuaUIMgr.quickMenuPanel then
            LuaUIMgr.quickMenuPanel.blood.gameObject:SetActive(vi)
        end
        local units = GameDataMgr.Instance.playerUnits:GetUnits()
        local count = units.Count
        for i = 0,count - 1 do
            if units[i].hudController ~= nil then
                units[i].hudController:OnInPeaceStateChange()
            end
        end
    end
end

function M.BeforeSwitchScene()
    -- this.dropManager.RemoveAll()
end
function M.RemoveUnit(pid)
    this.unitList[pid] = nil
end
function M.AddUnit(pid,unit)
    this.unitList[pid] = unit
end

function M.UnitOnUpdate()
    for i,v in pairs(this.unitList) do
        v:OnUpdate()
    end
end
return LuaDataMgr

