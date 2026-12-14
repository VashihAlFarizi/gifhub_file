local HUDControllerBase = require("ZG3/GUI/HUD/HUDControllerBase")
local EnemyConfig = LTConfig.EnemyConfig
local GameConfig = LTConfig.GameConfig
local ColorUtils = ZG3.Utils.ColorUtils
local ColorConfig = LTConfig.ColorConfig
local RaidConfig = LTConfig.RaidConfig
local GuiUtils = ZG3.Utils.GuiUtils
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local RaidType = LT.Game.RaidType
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")

local EnemyHUDController = 
{
    zhuZhaText = nil,
}

EnemyHUDController.__index = EnemyHUDController
setmetatable(EnemyHUDController, HUDControllerBase)

function EnemyHUDController.New(unit)
    local table = {}
    setmetatable(table, EnemyHUDController)
    table.unit = unit
    return table
end

function EnemyHUDController:OnBeAttacked()
    HUDControllerBase.OnBeAttacked(self)
    local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(self.hud.pid)
    local cfg = EnemyConfig.GetConfig(self.unit.ClientData.SubType);
    if cfg.ShowHPBarUnderAttack then
        self:ShowHp(true)
        self.hud.layout:AutoLayout()
        if self.hp ~= nil then
            self.hp:DelayHide(GameConfig.HPBarShowTime)
        end
    end
end


function EnemyHUDController:OnAutoAim(aimed)
    if self.aim ~= nil then
        self.aim.gameObject:SetActive(aimed and EnemyConfig.GetConfig(unit.ClientData.SubType).CanChoose)
    end
    self.hud.layout:AutoLayout()
end

function EnemyHUDController:OnModelLoadComplete()
    local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(self.hud.pid)
    local cfg = EnemyConfig.GetConfig(unit.ClientData.SubType)
    if cfg.ShowHPBar then
        self:ShowHp(true)
        self.hud.layout:AutoLayout()
    end
end

function EnemyHUDController:OnOwnerChange()
    self:RefreshHpNameColor()
end

function EnemyHUDController:OnCampChange()
    self:RefreshHpNameColor()
end

function EnemyHUDController:OnShowZhuZha(isShow)
    if self.zhuZhaText == nil then
        self.zhuZhaText = LuaUIMgr.hudPanel.AddText(self.hud, "驻扎中...", 1)
    end
    self.zhuZhaText:SetActive(isShow)
    self.hud.layout:AutoLayout()
end

function EnemyHUDController:RefreshHpNameColor()

    if (LuaDataMgr.gameDataMgr.myPlayerUnit == nil) then
        return
    end

    local raidCfg = RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.CurrentRaidId)
    if raidCfg.Type == RaidType.Pvp then
        if self.unit.ClientData.Camp == LuaDataMgr.gameDataMgr.myPlayerUnit.ClientData.Camp then
            if GuiUtils.IsEnemyOwnerMe(self.unit) then
                self:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyColor))
                if self.nb then self.nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.PVPMyOutline) end
                self:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyHPColor))
            else
                self:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyTeamColor))
                if self.nb then nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.PVPMyTeamOutline) end
                self:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyTeamHPColor))
            end
        else
            self:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.PVPOtherColor))
            if self.nb then 
                self.nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.PVPOtherOutline)
            end
            self:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.PVPOtherHPColor))
        end
        self:RefreshHudDepth()
    else
        if self.unit.ClientData.Camp == LuaDataMgr.gameDataMgr.myPlayerUnit.ClientData.Camp then
            local hpSelect = GuiUtils.IsEnemyOwnerMe(self.unit) and ColorConfig.PVPMyHPColor or ColorConfig.PVPMyTeamHPColor
            local nameSelect = GuiUtils.IsEnemyOwnerMe(self.unit) and ColorConfig.PVPMyColor or ColorConfig.PVPMyTeamColor
            --友方怪，血条显示为绿色
            self.hud.controller:SetHpColor(ColorUtils.GetConfigColor(hpSelect))
            self.hud.controller:SetNameColor(ColorUtils.GetConfigColor(nameSelect))
        else
            self.hud.controller:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.EnemyHpColor))
            self.hud.controller:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.EnemyNameColor))
        end
    end
end

return EnemyHUDController