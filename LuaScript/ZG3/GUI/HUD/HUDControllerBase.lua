local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local ColorUtils = ZG3.Utils.ColorUtils
local ColorConfig = LTConfig.ColorConfig
local RaidConfig = LTConfig.RaidConfig
local GuiUtils = ZG3.Utils.GuiUtils
local TargetPosition = ZG3.GUI.HUD.TargetPosition
local GeneralModelConfig = LTConfig.GeneralModelConfig
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local EntityType = LT.Game.EntityType
local RaidType = LT.Game.RaidType
local GameDataMgr = ZG3.Engine.GameDataMgr
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local yield = coroutine.yield
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local UIUtils = require("ZG3/Utils/UIUtils")

local HUDControllerBase = 
{
    --ui
    nb = nil, --名字
    hp = nil, --血条
    id = nil, --id显示，调试用
    threat = nil, --仇恨值显示, 这个是调试工具
    playerTopIcon = nil,  --组队提示
    playerHungry1 = nil,
    playerThirsty1 = nil,
    playerHungry2 = nil,
    playerThirsty2 = nil,
    dirty1 = nil,
    Nooil1 = nil,   -- 载具油量不足提示
    hpNum = nil,
    guYongBingIcon = nil, --雇佣兵标志
    guanningIcon = nil,
    meihuoIcon = nil, --可被魅惑图标
    lingSpecies = nil, -- 灵种类
    aim = nil,
    --data
    isShowName = true,
    isShowHp = false,
    isShowTopIcon = false,
    --depth相关
    HUD_DEPTH_MAX = 1000,
    HUD_DEPTH_OFFSET = 20,
    EACH_HUD_DEPTH_EXTEND_OFFSET = {100, 1100, 2100, 3100, 4100},
    depthOffset = 0,
    playerHero = nil,
    hpOwnObj = nil,
    hpOwn = nil,
    HideHpCoroutine = nil,
    EnemyHP = nil,
}

--当静态变量使用
local eachTypeHudNextDepth = { 0, 0, 0, 0, 0 }

HUDControllerBase.__index = function(t, key)
	return rawget(HUDControllerBase, key)
end

function HUDControllerBase.New(unit)
    local table = {}
    setmetatable(table, HUDControllerBase)
    table.unit = unit
    return table
end

function HUDControllerBase:ShowName(visible)
    self.isShowName = visible

    if self.nb ~= nil then
        self.nb.gameObject:SetActive(visible)
    end
end

function HUDControllerBase:ResetNameVisiable()
--    self:ShowName(self.isShowName)
end

function HUDControllerBase:OnShowId(visible, value)
    if self.id == nil then
        local idObj = LuaUIMgr.hudPanel.AddText(self.hud, value, 4)
        self.id = idObj:GetComponent(typeof(UILabel))
    end
    self.id.text = visible and value or ""
    self.id.gameObject:SetActive(true)
    self.hud.layout:AutoLayout()
end

function HUDControllerBase:OnShowThreat(visible, value)
    if self.threat == nil then
        local threatObj = LuaUIMgr.hudPanel.AddText(self.hud, "none", 10)
        self.threat = threatObj:GetComponent(typeof(UILabel))
    end
    self.threat.text = visible and value or ""
    self.threat.gameObject:SetActive(true)
    self.hud.layout:AutoLayout()
end

function HUDControllerBase:OnShowGuYongBingIcon(visible)
    if self.guYongBingIcon == nil then
        self.guYongBingIcon = LuaUIMgr.hudPanel.AddSimpleHudTemplate(self.hud,LuaUIMgr.hudPanel.ITEM_TEMPLATE_INDEX.GuYongBingIcon, 3)
    end
    self.guYongBingIcon:SetActive(visible)
    self.hud.layout:AutoLayout()
end


function HUDControllerBase:OnShowhpNum(visible)
    if self.hpNum == nil then
        local hpNumObj = LuaUIMgr.hudPanel.AddText(self.hud, "", 4)
        self.hpNum = hpNumObj:GetComponent(typeof(UILabel))
        self.hpNum.fontSize = 36
    end
    self.hpNum.gameObject:SetActive(visible)
    if self.unit ~= nil then 
        self.hpNum.text = string.format("%s/%s", self.unit.ClientData.Hp, self.unit.ClientData.MaxHp)
    end
    self.hud.layout:AutoLayout()
end

function HUDControllerBase:OnUnitDead()

end

function HUDControllerBase:OnUnitLeaveDead()

end

function HUDControllerBase:OnBeAttacked()
    --血条闪白
    if self.hp then
        self.hp:PlayFlash()
    end
end

function HUDControllerBase:OnAutoAim(aim)

end

function HUDControllerBase:OnTeamChange(isInTeam)
    
end

function HUDControllerBase:OnTeamChangeHpNameColor(inMyTeam)
    if self.unit.Pid ~= GameDataMgr.Instance.myId and RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.CurrentRaidId).Type ~= RaidType.Pvp then
        self.hud.controller:SetNameColor(ColorUtils.GetConfigColor(inMyTeam and ColorConfig.TeammateNameColor or ColorConfig.OthersNameColor))
        self.hud.controller.nb.effectColor = ColorUtils.GetConfigColor(inMyTeam and ColorConfig.TeammateNameOutline or ColorConfig.OthersNameOutline)
        self.hud.controller:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.TeammateHpColor))
    end
end

function HUDControllerBase:OnExpChange()

end

function HUDControllerBase:OnHpChange()
    if self.hp ~= nil then
        self.hp:UpdateHp(self.unit.ClientData.Hp, self.unit.ClientData.MaxHp)
    end
    if self.hpNum ~= nil then
        self.hpNum.text = string.Format("{0}/{1}", self.unit.ClientData.Hp, self.unit.ClientData.MaxHp)
    end
end

function HUDControllerBase:OnShieldChange()
    if self.hp ~= nil then
        self.hp:UpdateShield(self.unit.ClientData.Shield)
    end
end

function HUDControllerBase:OnModelLoadComplete()
    UnityClassUtils.LogUtils.Debug("OnModelLoadComplete")
end

function HUDControllerBase:OnCampChange()

end

function HUDControllerBase:OnOwnerChange()

end

function HUDControllerBase:ShowHp(visible, norecord)
    if not norecord then
        self.isShowHp = visible
    end
    if self.hp then
        self.hp.gameObject:SetActive(visible)
    end
    --等级和血条显示规则一致
    if level then
        self:ShowLevel(visible)
    end
end

function HUDControllerBase:ResetHpVisiable()
    self:ShowHp(self.isShowHp)
end

function HUDControllerBase:ResetTopIconVisiable()
    if self.playerTopIcon then
        --LogUtils.Warn("ResetTopIconVisiable isShowTopIcon", isShowTopIcon);
        self.playerTopIcon.gameObject:SetActive(self.isShowTopIcon)
        --关宁内角色头顶的组队标志不显示
        if RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId).Id == RaidConfig.PVPBattle then
            self.playerTopIcon.gameObject:SetActive(false)
        end
        self.hud.layout:AutoLayout()
    end
end

function HUDControllerBase:ShowTopIcon(show, isLeader, norecord)
    if not norecord then
        self.isShowTopIcon = show
    end
    if self.playerTopIcon then
        self.playerTopIcon.spriteName = isLeader and "duizhang" or "duiyou"
        self.playerTopIcon.gameObject:SetActive(show)

        --关宁内角色头顶的组队标志不显示
        if RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId).Id == RaidConfig.PVPBattle then
            self.playerTopIcon.gameObject:SetActive(false)
        end
        self.hud.layout:AutoLayout()
    end
end

function HUDControllerBase:RefreshHAndTHUD()
    if self.playerTopIcon ~= nil and self.playerHero ~= nil then
        if self.playerTopIcon.gameObject.activeSelf == false then
            self.playerTopIcon.gameObject:SetActive(true);
        end
        if self.playerHungry1 ~= nil and self.playerHungry2 ~= nil then
            if self.playerHero.hunger <= 0 then
                if self.playerHungry1.gameObject.activeSelf == true then
                    self.playerHungry1.gameObject:SetActive(false);
                end
                if self.playerHungry2.gameObject.activeSelf == false then
                    self.playerHungry2.gameObject:SetActive(true);
                end
            elseif self.playerHero.hunger < UIItemOperationUtils.playerStateThresholdHUD then
                if self.playerHungry1.gameObject.activeSelf == false then
                    self.playerHungry1.gameObject:SetActive(true);
                end
                if self.playerHungry2.gameObject.activeSelf == true then
                    self.playerHungry2.gameObject:SetActive(false);
                end
            else
                if self.playerHungry1.gameObject.activeSelf == true then
                    self.playerHungry1.gameObject:SetActive(false);
                end
                if self.playerHungry2.gameObject.activeSelf == true then
                    self.playerHungry2.gameObject:SetActive(false);
                end
            end
        end
        if self.playerThirsty1 ~= nil and self.playerThirsty2 ~= nil then
            if self.playerHero.thirst <= 0 then
                if self.playerThirsty1.gameObject.activeSelf == true then
                    self.playerThirsty1.gameObject:SetActive(false);
                end
                if self.playerThirsty2.gameObject.activeSelf == false then
                    self.playerThirsty2.gameObject:SetActive(true);
                end
            elseif self.playerHero.thirst < UIItemOperationUtils.playerStateThresholdHUD then
                if self.playerThirsty1.gameObject.activeSelf == false then
                    self.playerThirsty1.gameObject:SetActive(true);
                end
                if self.playerThirsty2.gameObject.activeSelf == true then
                    self.playerThirsty2.gameObject:SetActive(false);
                end
            else
                if self.playerThirsty1.gameObject.activeSelf == true then
                    self.playerThirsty1.gameObject:SetActive(false);
                end
                if self.playerThirsty2.gameObject.activeSelf == true then
                    self.playerThirsty2.gameObject:SetActive(false);
                end
            end
        end

        if (self.dirty1 ~= nil) then
            -- UnityClassUtils.LogUtils.Debug("dirty:"..self.playerHero.dirty)
            local show = self.playerHero.dirty >= 100
            if (self.dirty1.gameObject.activeSelf ~= show) then
                self.dirty1.gameObject:SetActive(show)
            end
        end

        if self.Nooil1 ~= nil then
            local oilShow = false
            if self.playerHero ~= nil and self.playerHero:CheckShowOilLackTip() == true then
                oilShow = true
            end
            if self.Nooil1.gameObject.activeSelf ~= oilShow then
                self.Nooil1.gameObject:SetActive(oilShow)
            end
        end

        local grid = UIUtils.FindChildComponent(self.playerTopIcon.gameObject, "", UIGrid)
        grid:Reposition()
    end
end

function HUDControllerBase:RefreshPetHud()

    if self.playerTopIcon == nil then
        return
    end

    if self.unit == nil then
        return
    end

    if self.playerTopIcon.gameObject.activeSelf == false then
        self.playerTopIcon.gameObject:SetActive(true);
    end

    if self.unit.hunger <= 0 then
        if self.playerHungry1.gameObject.activeSelf == true then
            self.playerHungry1.gameObject:SetActive(false);
        end
        if self.playerHungry2.gameObject.activeSelf == false then
            self.playerHungry2.gameObject:SetActive(true);
        end
    elseif self.unit.hunger < UIItemOperationUtils.playerStateThresholdHUD then
        if self.playerHungry1.gameObject.activeSelf == false then
            self.playerHungry1.gameObject:SetActive(true);
        end
        if self.playerHungry2.gameObject.activeSelf == true then
            self.playerHungry2.gameObject:SetActive(false);
        end
    else
        if self.playerHungry1.gameObject.activeSelf == true then
            self.playerHungry1.gameObject:SetActive(false);
        end
        if self.playerHungry2.gameObject.activeSelf == true then
            self.playerHungry2.gameObject:SetActive(false);
        end
    end


end

function HUDControllerBase:GetHPColor()
    if self.hp then
        return self.hp.hp.color
    else
        return Color.red
    end
end
function HUDControllerBase:SetHpColor(color)
    if self.hp then
        self.hp.hp.color = color;
    end
end

function HUDControllerBase:SetNameColor(color)
    if self.nb then
        self.nb.color = color
    end
end

-- 根据模型大小和缩放计算hud在高度上的位置
function HUDControllerBase:OnRefreshHeight()
    --hud即HUDTemplate，和TargetPosition都作为脚本挂在TargetTemplate这个GameObject下
    local tp = self.hud.gameObject:GetComponent(typeof(TargetPosition))
    local realUnit = self.unit.IsRideOn and self.unit.MountUnit or self.unit
    local playerHeight = realUnit.modelHeight
    if (realUnit.ModelSlot ~= nil and realUnit.ModelSlot.headSlot ~= nil and realUnit.PlayerObj ~= nil) then
        playerHeight = realUnit.ModelSlot.headSlot.position.y - realUnit.PlayerObj.position.y
    end
    tp.targetHeight = playerHeight + GeneralModelConfig.GetConfig(realUnit.ClientData.ModelId).NameboardHeight
end

function HUDControllerBase:OnPvpEnd()

end

function HUDControllerBase:OnLingNpcNameRefresh(state)

end

function HUDControllerBase:OnShowZhuZha(isShow)
    
end

function HUDControllerBase:OnUnitEpChange()
    
end

--region 不同hud层次相关
function HUDControllerBase:SetDepthOffset(value)
    if self.depthOffset ~= value then
        GuiUtils.OffsetDepthRecursively(self.hud.gameObject, value - self.depthOffset)
        self.depthOffset = value
    end
end

function HUDControllerBase:OnInPeaceStateChange()
    
end

local HUDDepthType = 
{
    Enemy = 1,
    Friend = 2,
    EnemyPlayer = 3,
    FriendlyPlayer = 4,
    Me = 5,
}

function HUDControllerBase:GetNewHUDDepth(index)
    eachTypeHudNextDepth[index] = eachTypeHudNextDepth[index] + self.HUD_DEPTH_OFFSET
    if eachTypeHudNextDepth[index] > self.HUD_DEPTH_MAX then
        eachTypeHudNextDepth[index] = 0
    end
    return self.EACH_HUD_DEPTH_EXTEND_OFFSET[index] + eachTypeHudNextDepth[index]
end

function HUDControllerBase:RefreshHudDepth()
    
    if (LuaDataMgr.gameDataMgr.myPlayerUnit == nil) then
        return
    end

    if self.unit.Pid == GameDataMgr.Instance.myId then
        self:SetDepthOffset(self:GetNewHUDDepth(HUDDepthType.Me))
    elseif self.unit.ClientData.Type == EntityType.Player then 
        if self.unit.ClientData.Camp == LuaDataMgr.gameDataMgr.myPlayerUnit.ClientData.Camp then
            self:SetDepthOffset(self:GetNewHUDDepth(HUDDepthType.FriendlyPlayer))
        else
            self:SetDepthOffset(self:GetNewHUDDepth(HUDDepthType.EnemyPlayer))
        end
    elseif self.unit.ClientData.Type == EntityType.Enemy then 
        if self.unit.ClientData.Camp == LuaDataMgr.gameDataMgr.myPlayerUnit.ClientData.Camp then
            self:SetDepthOffset(self:GetNewHUDDepth(HUDDepthType.Friend))
        else
            self:SetDepthOffset(self:GetNewHUDDepth(HUDDepthType.Enemy))
        end
    end
end
--endregion

function HUDControllerBase:SetActive(isActive)
    self.hud.gameObject:SetActive(isActive)
end

function HUDControllerBase:GetTransform()
    return self.hud.transform
end

local function HideHPOwn(hideObj)
    local tempDeltaTime = 0
    while tempDeltaTime <= 5 do
        tempDeltaTime = tempDeltaTime + Time.deltaTime
        yield(null)
    end
    if hideObj ~= nil and hideObj.activeSelf then
        hideObj:SetActive(false)
    end
end

function HUDControllerBase:RefreshHPOwn(hpRate)
    if self.HideHpCoroutine ~= nil then
        CoroutineMgr.CancelCoroutine(self.HideHpCoroutine)
    end
    if not self.hpOwnObj.activeSelf then
        self.hpOwnObj:SetActive(true)
    end
    self.hpOwn.fillAmount = hpRate
    self.HideHpCoroutine = CoroutineMgr.StartCoroutine(HideHPOwn, self.hpOwnObj)
end

function HUDControllerBase:RefreshOtherPlayerHP()
    if self.playerHero == nil or self.EnemyHP == nil then
        return;
    end

    if self.playerHero.hp <= 0 then
        if self.EnemyHP.activeSelf then
            self.EnemyHP:SetActive(false)
        end
        return
    else
        if not self.EnemyHP.activeSelf then
            self.EnemyHP:SetActive(true)
        end
    end

    local levelLabel = UIUtils.FindChildComponent(self.EnemyHP, "HPBG/LevelBG/LevelLabel", UILabel)
    levelLabel.text = tostring(self.playerHero.level)

    local hpSprite = UIUtils.FindChildComponent(self.EnemyHP, "HPBG/HP", UISprite)
    hpSprite.fillAmount = self.playerHero.hp / self.playerHero.hpMax
end

function HUDControllerBase:ShowFindTip()
	if self.findTipObj == nil or self.findTipAnimArr == nil or self.findTipAnimArr.Length <= 0 then
		return
	end
	
	self.findTipObj:SetActive(true)
	for i = 0, self.findTipAnimArr.Length - 1 do
		local anim = self.findTipAnimArr[i]
		anim:ResetToBeginning()
		anim:PlayForward()
	end
end


return HUDControllerBase