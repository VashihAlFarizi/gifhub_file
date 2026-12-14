local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local LuaUIMgr = require('ZG3/GUI/Engine/LuaUIMgr')
local EnemyConfig = LTConfig.EnemyConfig
local GameConfig = LTConfig.GameConfig

local BossViewManager = {
    bossId = 0,
    cost = 0,
    level = 0,
    bossConfig = nil,
    cardIds = nil
}

local this = BossViewManager

function BossViewManager.SetBoss(enemyId)
    local bossUnit = LuaDataMgr.gameDataMgr:GetPlayerUnit(enemyId)
    if nil == bossUnit then
        return
    end
    this.bossId = enemyId
    this.bossConfig = EnemyConfig.GetConfig(bossUnit.ClientData.SubType)
    this.level = bossUnit.ClientData.Level
    this.cost = GameConfig.InitCostValue
    FixedUpdateBeat:Add(this.UpdateCost, this)

    if LuaUIMgr.bossViewPanel then
        LuaUIMgr.bossViewPanel.RefreshBasicInfo()
    end
end

function BossViewManager.BossDie(enemyId)
    if(this.bossId ~= enemyId) then
        return 
    end
    FixedUpdateBeat:Remove(this.UpdateCost, this)
end

function BossViewManager.SetCards(enemyId, cards)
    if(this.bossId ~= enemyId) then
        return 
    end
    this.cardIds = cards

    if LuaUIMgr.bossViewPanel then
        LuaUIMgr.bossViewPanel.RefreshCards()
    end
end

function BossViewManager.ReplaceCard(enemyId, cardSlot, cardId)
    if(this.bossId ~= enemyId) then
        return 
    end
    this.cardIds[cardSlot-1] = cardId

    if LuaUIMgr.bossViewPanel then
        LuaUIMgr.bossViewPanel.RefreshCard(cardSlot)
    end
end

function BossViewManager.SetCost(enemyId, currentCost)
    if(this.bossId ~= enemyId) then
        return 
    end
    this.cost = currentCost
end

function BossViewManager.UpdateCost()
    if(this.cost < this.bossConfig.CostMax) then
        this.cost = math.min( this.bossConfig.CostMax, this.cost + this.bossConfig.CostRecovery * Time.deltaTime)
    end
end

return BossViewManager