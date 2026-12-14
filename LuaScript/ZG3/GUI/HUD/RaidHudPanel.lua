local UIUtils = require("ZG3/Utils/UIUtils")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local GuiUtils = ZG3.Utils.GuiUtils
local Utils = require("ZG3/Utils/Utils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local TargetPosition = ZG3.GUI.HUD.TargetPosition
local GameObject = UnityEngine.GameObject
local HUDLayout = ZG3.GUI.HUD.HUDLayout
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local GameDataMgr = ZG3.Engine.GameDataMgr.Instance
local LanguageString = ZG3.Language.LanguageString
-- local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local GatherMgr = ZG3.Manager.GatherMgr.Instance
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local BUILDING_STATE = ZG3.Build.BUILDING_STATE
local FurnitureAndBuildingMgrCSharp = ZG3.Manager.FurnitureAndBuildingMgr

--[[
    场景的家具建筑、采集物等hud都放这里
--]]
local RaidHudPanel = 
{
    --data
    itemDict = {},
    buildingHpHudItemDic = {},
}
local this = RaidHudPanel

function RaidHudPanel.Awake(go)
    this.transform = go.transform

    --模版
    -- 采集物头顶手
    this.GatherResHandTemplate = UIUtils.FindChildGo(go, "GatherResHandTemplate")
    -- type为5的采集物头顶的hud
    this.GatherResType5Template = UIUtils.FindChildGo(go, "GatherResType5Template")
    -- 家具不能工作
    this.FurnitureUnableTemplate = UIUtils.FindChildGo(go, "FurnitureUnableTemplate")
    -- 建筑受损血条
    this.BuildingHpTemplate = UIUtils.FindChildGo(go, "BuildingHPTemplate")
	
	this.NpcDialog=go.transform:Find("NpcDialog").gameObject

    LuaUIMgr.raidHudPanel = this
end

function RaidHudPanel.OnDestroy()
    LuaUIMgr.raidHudPanel = nil
end

-- 采集物头顶手的hud
function RaidHudPanel.AddHud(resId, targetTransform)
    if (targetTransform == nil) then
        return
    end
    local newTemplate = NGUITools.AddChild(this.transform.gameObject, this.GatherResHandTemplate)
    -- local Map_Label = UIUtils.FindChildComponent(newTemplate, "choosed/OtherHome/EnterLabel", UILabel)
    local resIdStr = tostring(resId)
    newTemplate.name = resIdStr
    newTemplate:SetActive(true)
    local targetPosition = newTemplate:GetComponent(typeof(TargetPosition))
    targetPosition.target = targetTransform
    targetPosition.targetHeight = 1
    this.itemDict[resIdStr] = newTemplate
    return newTemplate
end

-- type为5的采集物头顶的hud
function RaidHudPanel.AddGatherType5Hud(resId, targetTransform)
    if (targetTransform == nil) then
        return
    end
    local newTemplate = NGUITools.AddChild(this.transform.gameObject, this.GatherResType5Template)
    local resIdStr = tostring(resId)
    newTemplate.name = resIdStr
    newTemplate:SetActive(true)
    local targetPosition = newTemplate:GetComponent(typeof(TargetPosition))
    targetPosition.target = targetTransform
    targetPosition.targetHeight = 1.7
    this.itemDict[resIdStr] = newTemplate
    return newTemplate
end

function RaidHudPanel.AddNpcHud(resId,targetTransform)
	if (targetTransform == nil) then
        return
    end
	this.NpcDialog:SetActive(true)
	local targetPosition = this.NpcDialog:GetComponent(typeof(TargetPosition))
    targetPosition.target = targetTransform
    targetPosition.targetHeight = 1.98
end

function RaidHudPanel.RemoveNpcHud()
	this.NpcDialog:SetActive(false)
end

-- 家具头顶不能工作的hud
function RaidHudPanel.AddFurnitureHud(resId, targetTransform, height)
    if (targetTransform == nil) then
        return
    end
    local resIdStr = tostring(resId)
    local newTemplate = NGUITools.AddChild(this.transform.gameObject, this.FurnitureUnableTemplate)
    newTemplate.name = resIdStr
    newTemplate:SetActive(true)
    this.itemDict[resIdStr] = newTemplate
    local targetPosition = newTemplate:GetComponent(typeof(TargetPosition))
    targetPosition.target = targetTransform
    targetPosition.targetHeight = height
    return newTemplate
end

function RaidHudPanel.RemoveHud(resId)
    local resIdStr = tostring(resId)
    local hud = this.itemDict[resIdStr]
    if (hud == nil) then
        return
    end

    GameObject.Destroy(hud)
    this.itemDict[resIdStr] = nil
end

function RaidHudPanel.AddBuildingHpHud(building, isBuilding)
    if UnityClassUtils.GameDataMgr.Instance.CurrentRaidId ~= UnityClassUtils.RaidConfig.Home then
        return
    end

    if building == nil then
        return
    end

    local itemCfg = UnityClassUtils.ItemConfig.GetConfig(building:GetItemId())
    if itemCfg == nil then
        return
    end

    local buildingCfg = UnityClassUtils.GeneralBuildingConfig.GetConfig(itemCfg.RelatedId)
    if buildingCfg == nil then
        return
    end

    if buildingCfg.EnemyAttackAble ~= true then
        --升级之后不能破坏的删掉
        this.RemoveBuildingHpHud(building:GetGlobalId())
        return
    end

    local idStr = tostring(building:GetGlobalId())
    local hud = this.buildingHpHudItemDic[idStr]
    if hud == nil then
        hud = NGUITools.AddChild(this.transform.gameObject, this.BuildingHpTemplate)
        hud.name = "BuildingHpHud" .. idStr
        this.buildingHpHudItemDic[idStr] = hud
    end

    local targetPosition = hud:GetComponent(typeof(TargetPosition))
    if targetPosition ~= nil and targetPosition.target == nil and building:GetBuildingGO() ~= nil then
        targetPosition.target = building:GetBuildingGO().transform
        targetPosition.targetHeight = buildingCfg.BuildingHeight
    end

    if building.BuildingState ~= BUILDING_STATE.BUILDING_STATE_NORMAL and building:GetHp() < building:GetHpMax() then
        if building:GetHp() <= 0 and isBuilding == true then
            if hud.activeSelf ~= false then
                hud:SetActive(false)
            end
        else
            if hud.activeSelf ~= true then
                hud:SetActive(true)
            end

            local fixProgress = UIUtils.FindChildComponent(hud, "BuildLifeBG", UISlider)
            local HPLabel = UIUtils.FindChildComponent(hud, "HPLabel", UILabel)
            fixProgress.value = (building:GetHp() / building:GetHpMax())
            HPLabel.text = string.format("%d/%d", building:GetHp(), building:GetHpMax())
        end
    else
        if hud.activeSelf ~= false then
            hud:SetActive(false)
        end
    end
end

function RaidHudPanel.RemoveBuildingHpHud(id)
    local idStr = tostring(id)
    local hud = this.buildingHpHudItemDic[idStr]
    if hud == nil then
        return
    end

    GameObject.Destroy(hud)
    this.buildingHpHudItemDic[idStr] = nil
end

--重连需要用到
function RaidHudPanel.RemoveAll()
    for k, v in pairs(this.itemDict) do
        if (v ~= nil) then
            GameObject.Destroy(v)
        end
    end
    this.itemDict = {}

    for k, v in pairs(this.buildingHpHudItemDic) do
        if v ~= nil then
            GameObject.Destroy(v)
        end
    end
    this.buildingHpHudItemDic = {}
end

return RaidHudPanel