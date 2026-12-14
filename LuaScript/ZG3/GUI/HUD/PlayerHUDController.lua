local HUDControllerBase = require("ZG3/GUI/HUD/HUDControllerBase")
local ColorUtils = ZG3.Utils.ColorUtils
local ColorConfig = LTConfig.ColorConfig
local RaidConfig = LTConfig.RaidConfig
local Utils = require("ZG3/Utils/Utils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local RaidType = LT.Game.RaidType
local LuaFightConstants = require("ZG3/Constants/LuaFightConstants")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local UIUtils = require("ZG3/Utils/UIUtils")
local GameDataMgr = ZG3.Engine.GameDataMgr

local PlayerHUDController = 
{
    isInPvpTeam = false,
    isInTeam = false,
    ep = nil, --绝技条
    epObj = nil,
}

PlayerHUDController.__index = PlayerHUDController
setmetatable(PlayerHUDController, HUDControllerBase)

function PlayerHUDController.New(unit)
    local table = {}
    setmetatable(table, PlayerHUDController)
    table.unit = unit
    return table
end

function PlayerHUDController:OnCampChange()
    local raidCfg = RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.CurrentRaidId)
    if self.unit ~= LuaDataMgr.gameDataMgr.myPlayerUnit then
        if raidCfg.Type == RaidType.Pvp then
--            self:ShowName(true)
            self:ShowHp(true)
        end
    end
--    if raidCfg.Type == RaidType.Pvp then
--        if self.unit.ClientData.Camp == LuaDataMgr.gameDataMgr.myPlayerUnit.ClientData.Camp then
--            if self.unit.Pid == LuaDataMgr.gameDataMgr.myId or self.unit.ClientData.OwnerId == LuaDataMgr.gameDataMgr.myId then
--                self:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyColor))
--                self.nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.PVPMyOutline)
--                self:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyHPColor))
--            else
--                self:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyTeamColor))
--                self.nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.PVPMyTeamOutline)
--                self:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyTeamHPColor))
--            end
--            self.isInPvpTeam = true
--        else
--            self:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.PVPOtherColor))
--            self.nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.PVPOtherOutline)
--            self:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.PVPOtherHPColor))
--            self.isInPvpTeam = false
--        end
--        self:RefreshEpShow()
--    end
    if raidCfg.Id == RaidConfig.PVPBattle then
        local enemy = self.unit.ClientData.Camp ~= LuaDataMgr.gameDataMgr.myPlayerUnit.ClientData.Camp
        if self.unit.ClientData.Camp == LuaFightConstants.PVP_CAMP_Longyin then
            self.guanningIcon.spriteName =  enemy and LuaFightConstants.PVPBattle_longyin_enemy_Icon or
                LuaFightConstants.PVPBattle_longyin_Icon
        else
            self.guanningIcon.spriteName = enemy and LuaFightConstants.PVPBattle_huxiao_enemy_Icon or
                LuaFightConstants.PVPBattle_huxiao_Icon
        end
    end
end

function PlayerHUDController:OnUnitLeaveDead()
    local raidId = LuaDataMgr.gameDataMgr.CurrentRaidId
    local raidCfg = RaidConfig.GetConfig(raidId)
    if Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
        self:ShowHp(true)
    end
end

function PlayerHUDController:RefreshTeamState()
    local teams = LuaDataMgr.gameDataMgr.teamMenberData
    local leaderId = LuaDataMgr.gameDataMgr.leaderId
    if teams ~= nil and LuaDataMgr.gameDataMgr.teamPids:Contains(self.unit.Pid) then
        for i = 0,teams.Length - 1 do
            if self.unit.Pid == leaderId then
                self:ShowTopIcon(true, true)
            else
                self:ShowTopIcon(true, false)
            end
        end
        self:OnTeamChange(true)
    else
        self:OnTeamChange(false)
    end
end

function PlayerHUDController:OnTeamChange(isInTeam)
    self.isInTeam = isInTeam
    self:OnTeamChangeHpNameColor(isInTeam)
    self:OnInPeaceStateChange()
end

function PlayerHUDController:OnUnitEpChange()
    if self.ep ~= nil and self.ep.gameObject.activeSelf then
        local rpValue = self.unit.ClientData.Ep
        self.ep.spriteName = rpValue < 100 and "sign_blood_01" or "sign_blood_02"
        self.ep.fillAmount = rpValue < 100 and rpValue / 100 or 1
        self.ep:MakePixelPerfect()
    end
end

--两个条件，在自己队伍里，血条是显示的
function PlayerHUDController:RefreshEpShow()
    local isEpShow = not (self.unit.Pid == LuaDataMgr.gameDataMgr.myId) and (self.isInTeam or self.isInPvpTeam or GameDataMgr.Instance.isObserve) and self.hp.gameObject.activeSelf
    if isEpShow then
        if self.epObj == nil then
            self.epObj = LuaUIMgr.hudPanel.AddSimpleHudTemplate(self.hud,LuaUIMgr.hudPanel.ITEM_TEMPLATE_INDEX.EP, 0)
            self.ep = UIUtils.FindChildComponent(self.epObj, "EP", UISprite)
        end
        self.epObj:SetActive(true)
        self:OnUnitEpChange()
    elseif self.epObj ~= nil then
        self.epObj:SetActive(false)
    end
end

function PlayerHUDController:ShowHp(visible, norecord)
    HUDControllerBase.ShowHp(self, visible, norecord)
    self:RefreshEpShow()
end

--自己进出安全区时，通知所有Player
function PlayerHUDController:OnInPeaceStateChange()
    self:ShowHp(not LuaDataMgr.isInPeaceArea and (self.isInTeam or self.unit.Pid == LuaDataMgr.gameDataMgr.myId))
    self.hud.layout:AutoLayout()
end

return PlayerHUDController