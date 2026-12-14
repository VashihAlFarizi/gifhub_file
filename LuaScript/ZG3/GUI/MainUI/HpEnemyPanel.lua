local UIUtils = require("ZG3/Utils/UIUtils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local EntityType = LT.Game.EntityType
local EnemyConfig = LTConfig.EnemyConfig
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local MessageManager = require("ZG3/Manager/MessageManager")

local HpEnemyPanel = {
	currentPid = 0,
}

local M = HpEnemyPanel
local this = HpEnemyPanel


function M.Awake(go)

	this.gameObject = go

	this.ProgressBar = UIUtils.FindChildComponent(go, "HpEnemyProgressBar", UIProgressBar)
	this.Lab_hp = UIUtils.FindChildComponent(go, "HpEnemyProgressBar/Lab_hp", UILabel)
	this.Lab_name = UIUtils.FindChildComponent(go, "HpEnemyProgressBar/Lab_name", UILabel)
    this.Lab_Level = UIUtils.FindChildComponent(go, "HpEnemyProgressBar/LevelBG/LevelLabel", UILabel)
    
    this.ProgressBar_Neu = UIUtils.FindChildComponent(go, "HpNeutralProgressBar", UIProgressBar)
	this.Lab_hp_Neu = UIUtils.FindChildComponent(go, "HpNeutralProgressBar/Lab_hp", UILabel)
	this.Lab_name_Neu = UIUtils.FindChildComponent(go, "HpNeutralProgressBar/Lab_name", UILabel)
    this.Lab_Level_Neu = UIUtils.FindChildComponent(go, "HpNeutralProgressBar/LevelBG/LevelLabel", UILabel)

    this.monstIcon = UIUtils.FindChildComponent(go, "MonsterIcon", UISprite)
	 
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterHandler(luaComp,EventConstants.ENEMY_HP_CHANGE, this.OnHpUpdate)
    -- PanelMsgManager.RegisterHandler(luaComp,EventConstants.PLAYER_DEAD, this.OnPlayerDead)
	
end

function M.Start()
	this.InitHp()
    -- MessageManager.SendMessage(EventConstants.ENEMY_HP_CHANGE, 1)
end

function M.Initialize()
    this.InitHp()
end

function M.InitHp()
    local lockUnitId = LuaDataMgr.gameDataMgr.AutoCheckLockUnitId
    this.OnHpUpdateByUnitId(lockUnitId)
end

function M.Destroy()

end

function M.HideHp(pid)
	if this.currentPid == pid.Body then
		this.gameObject:SetActive(false)
	end
end

function M.OnHpUpdate(pid) 
	this.OnHpUpdateByUnitId(pid.Body)
end

function M.OnHpUpdateByUnitId(pid)
    local unit = LuaDataMgr.gameDataMgr.playerUnits:GetUnit(pid) 
	if unit == nil then
		this.gameObject:SetActive(false)
		return
	end

	this.currentPid = unit.Pid
	
	local currentHp = unit.baseClientData.Hp
    if tonumber(currentHp) < 0 then
        currentHp = 0
    end
	local maxHp = unit.baseClientData.MaxHp

    if unit.ClientData.Type == EntityType.Enemy then
        if this.gameObject.activeSelf == false then 
		    this.gameObject:SetActive(true)
	    end

        local enemyCfg = EnemyConfig.GetConfig(unit.ClientData.SubType)

        if enemyCfg ~= nil then
            this.Lab_Level.text = string.format("Lv.%s", tostring(enemyCfg.Level))
            this.Lab_Level_Neu.text = string.format("Lv.%s", tostring(enemyCfg.Level))
        end

        if enemyCfg ~= nil and (enemyCfg.EnemyClassType == 2 or enemyCfg.EnemyClassType == 6) then
            if this.monstIcon.gameObject.activeSelf == false then
                this.monstIcon.gameObject:SetActive(true)
            end
        else
            if this.monstIcon.gameObject.activeSelf == true then
                this.monstIcon.gameObject:SetActive(false)
            end
        end

        if enemyCfg ~= nil and enemyCfg.Camp == 0 then
            if this.ProgressBar.gameObject.activeSelf == false then
                this.ProgressBar.gameObject:SetActive(true)
            end
            if this.ProgressBar_Neu.gameObject.activeSelf == true then
                this.ProgressBar_Neu.gameObject:SetActive(false)
            end

            this.Lab_name.text = unit.baseClientData.Name;
	        this.Lab_hp.text = string.format("%d/%d", currentHp, maxHp)
	        this.ProgressBar:Set(currentHp/maxHp, false)
        else
            if this.ProgressBar.gameObject.activeSelf == true then
                this.ProgressBar.gameObject:SetActive(false)
            end
            if this.ProgressBar_Neu.gameObject.activeSelf == false then
                this.ProgressBar_Neu.gameObject:SetActive(true)
            end

            this.Lab_name_Neu.text = unit.baseClientData.Name;
	        this.Lab_hp_Neu.text = string.format("%d/%d", currentHp, maxHp)
	        this.ProgressBar_Neu:Set(currentHp/maxHp, false)
        end
    elseif unit.ClientData.Type == EntityType.Player then
        if this.gameObject.activeSelf == true then 
		    this.gameObject:SetActive(false)
	    end
    else
        if this.gameObject.activeSelf == false then 
		    this.gameObject:SetActive(true)
	    end

        if this.monstIcon.gameObject.activeSelf == true then
            this.monstIcon.gameObject:SetActive(false)
        end
        if this.ProgressBar.gameObject.activeSelf == true then
            this.ProgressBar.gameObject:SetActive(false)
        end
        if this.ProgressBar_Neu.gameObject.activeSelf == false then
            this.ProgressBar_Neu.gameObject:SetActive(true)
        end

        this.Lab_name_Neu.text = unit.baseClientData.Name;
	    this.Lab_hp_Neu.text = string.format("%d/%d", currentHp, maxHp)
	    this.ProgressBar_Neu:Set(currentHp/maxHp, false)

        local userHero = UnityClassUtils.HeroMgr.Instance:GetOtherHero(tostring(unit.Pid))
        if userHero ~= nil then
            this.Lab_Level.text = string.format("Lv.%s", tostring(userHero.level))
            this.Lab_Level_Neu.text = string.format("Lv.%s", tostring(userHero.level))
        end
    end
end

function M.OnPlayerDead(pid)
	this.gameObject:SetActive(false)
	return
end

return HpEnemyPanel