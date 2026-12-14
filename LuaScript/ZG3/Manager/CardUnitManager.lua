local LingConfig = LTConfig.LingConfig
local EnemyConfig = LTConfig.EnemyConfig
local CardUnitInfo = require('ZG3/Card/CardUnitInfo')
local BaseUnit = ZG3.Units.BaseUnit
local ClientUnitData = ZG3.Units.ClientUnitData
local FightManager = ZG3.Engine.FightManager
local GameDataMgr = ZG3.Engine.GameDataMgr

local CardUnitManager = {
    units = {},
    defaultAlpha = 0.3,
    currentVisible = false, --当前是否显示模型
}

local this = CardUnitManager

--幽魂小鬼召唤出的位置和计算出的不同，应该是召唤出时被排挤了，即小怪的半径比设定的lineupPos大
function CardUnitManager.CreateCardUnits(cardId)
    this.RemoveCardUnits()
    local lingCfg = LingConfig.GetConfig(cardId)
    if lingCfg and #lingCfg.EnemyID>0 then
        local fakeId = 111
        local defaultFacingY = 90
        for i=1,#lingCfg.EnemyID do
            local enemyId = lingCfg.EnemyID[i]
            local enemyCfg = EnemyConfig.GetConfig(enemyId)
            if enemyCfg then
                local data = ClientUnitData.New(fakeId, lingCfg.Name)
                data.ModelId = enemyCfg.GeneralModelId
                data.isVirtualUnit = true

                local battleUnit = BaseUnit.New(data)
                if #lingCfg.EnemyAngle>0 and #lingCfg.EnemyAngle>=i then
                    battleUnit:SetFacing(lingCfg.EnemyAngle[i])
                else
                    battleUnit:SetFacing(defaultFacingY)
                end
                local pos = Vector3.New(lingCfg.lineupPos[i].X, lingCfg.lineupPos[i].Y, lingCfg.lineupPos[i].Z)
                local info = CardUnitInfo.New(battleUnit, pos, lingCfg.EnemySpawnLocation, lingCfg.EnemyRotate)
                info:OnUpdate()
                table.insert(this.units, info)
                --GameDataMgr.Instance.AddCardUnitHandler(battleUnit)
                battleUnit.OnLoadCompleteHandler = battleUnit.OnLoadCompleteHandler + CardUnitManager.LoadCompleteHandler
                if FightManager.CardProjectors.Count>=i then
                    local projector = FightManager.CardProjectors:get_Item(i-1)
                    projector:InitCardProjector(battleUnit)
                end
                battleUnit.HideOnLoad = true
                battleUnit:LoadModel(data.ModelId, true)
            end
        end
        this.currentVisible = true
    end
end

function CardUnitManager.LoadCompleteHandler(battleUnit)
    --print('LoadCompleteHandler')
    battleUnit:HideOrShowAllRender(true, true, false)
    battleUnit:SwitchToAlphaShader(true)
    battleUnit:SetModelAlpha(this.defaultAlpha)
end

function CardUnitManager.RemoveCardUnits()
    for i=1,#this.units do
        this.units[i]:Destroy()
    end
    this.units = {}
end

-- 在Update时调用，更新所有unit的位置
function CardUnitManager.OnUpdate()
    local i = 1
    repeat
        if i > #this.units then break end
        local info = this.units[i]
        --如果该unit已经被删除
        if info.unit.IsDestroy or info.unit.PlayerObj == nil then
            table.remove(this.units, i)
        else
            info:OnUpdate()
            i = i + 1
        end
    until i>#this.units
end

function CardUnitManager.SetVisible(vi)
    if this.currentVisible==vi then return end

    this.currentVisible = vi
    for i=1,#this.units do
        this.units[i].unit.PlayerObj.gameObject:SetActive(vi)
    end
end

return CardUnitManager