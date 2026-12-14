local UIUtils = require("ZG3/Utils/UIUtils")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local TargetPosition = ZG3.GUI.HUD.TargetPosition
local GameObject = UnityEngine.GameObject

local GatherHudPanel = 
{
    itemDic = {},
}

local this = GatherHudPanel

function GatherHudPanel.Awake(go)
    this.transform = go.transform

    this.container = UIUtils.FindChildGo(go, "Panel")
    this.deadBoxTemplate = UIUtils.FindChildGo(go, "deadBoxTemplate")
    this.deadBoxTemplate:SetActive(false)

    LuaUIMgr.gatherHudPanle = this
end

function GatherHudPanel.OnDestroy()
    LuaUIMgr.gatherHudPanle = nil
end

function GatherHudPanel.AddGatherHud(globalId)
    local gatherRes = UnityClassUtils.GatherMgr.Instance:GetGatherResByGlobalId(globalId)
    if gatherRes == nil then
        return
    end

    if gatherRes._objTransform == nil then
        return
    end

    if this.itemDic[globalId] ~= nil then
        return
    end

    local template =NGUITools.AddChild(this.container, this.deadBoxTemplate)
    local playerNameLabel = UIUtils.FindChildComponent(template, "PlayerName/Label", UILabel)
    playerNameLabel.text = gatherRes.resource.uname

    template:SetActive(true)
    local targetPosition = template:GetComponent(typeof(TargetPosition))
    targetPosition.target = gatherRes._objTransform
    targetPosition.targetHeight = 0

    this.itemDic[globalId] = template

    this.OnTickGatherHud(globalId, nil)
end

function GatherHudPanel.OnTickGatherHud(globalId, timeStr)
    local gatherHud = this.itemDic[globalId]
    if gatherHud == nil then
        return
    end

    local countDown = UIUtils.FindChildGo(gatherHud, "CountDown")
    if timeStr == nil then
        if countDown.activeSelf then
            countDown:SetActive(false)
        end
        return
    end

    if not countDown.activeSelf then
        countDown:SetActive(true)
    end

    local countDownLabel = UIUtils.FindChildComponent(countDown, "Label", UILabel)
    countDownLabel.text = timeStr
end

function GatherHudPanel.RemoveGatherHud(globalId)
    local gatherHud = this.itemDic[globalId]
    if gatherHud == nil then
        return
    end

    GameObject.Destroy(gatherHud)
    this.itemDic[globalId] = nil
end

return GatherHudPanel