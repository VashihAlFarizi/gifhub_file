local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local LevelUpPanel =
{
    MESSAGE_BASE_Y = 10,
    MESSAGE_OFFSET_Y = 34,
}

local M = LevelUpPanel
local this = LevelUpPanel

function M.Awake(go)
    this.levelUpPanelTween1 = UIUtils.FindChildComponent(go, "LevelUpBG", TweenScale)
    this.levelUpPanelTween2 = UIUtils.FindChildComponent(go, "LevelUpBG", TweenAlpha)
    EventDelegate.Add(this.levelUpPanelTween2.onFinished, EventDelegate.Callback(this.OnLevelUpPanelTweenFinished))
    this.messagePanelTween1 = UIUtils.FindChildComponent(go, "MessageBG", TweenScale)
    this.messagePanelTween2 = UIUtils.FindChildComponent(go, "MessageBG/Panel/Label", TweenPosition)
    EventDelegate.Add(this.messagePanelTween2.onFinished, EventDelegate.Callback(this.OnMessagePanelTweenFinished))
    this.messagePanelTween1.enabled = false
    this.messagePanelTween2.enabled = false

    this.levelUpPanelEffect = UIUtils.FindChildGo(go, "Effect/Prb_Effect_LevelUp")
    if this.levelUpPanelEffect.activeSelf == true then
        this.levelUpPanelEffect:SetActive(false)
    end
    this.messagePanelEffect = UIUtils.FindChildGo(go, "Effect/Prb_Effect_Prompt")
    if this.messagePanelEffect.activeSelf == true then
        this.messagePanelEffect:SetActive(false)
    end

    this.levelUpLabel = UIUtils.FindChildComponent(go, "LevelUpBG/LevelLabel", UILabel)
    this.messageTypeLabel = UIUtils.FindChildComponent(go, "MessageBG/Label", UILabel)
    this.messageDetailLabel = UIUtils.FindChildComponent(go, "MessageBG/Panel/Label", UILabel)
end

function M.OnShow(msg)
    this.level = msg.Body[0]
    this.addPoints = msg.Body[1]
    this.unlockedBluePrintId = msg.Body[2]
    this.unlockedRaidId = msg.Body[3]
    
    --0:增加蓝图点 1:解锁蓝图 2:解锁场景
    this.curMessageTypeIndex = 0
    this.curMessageDetailIndex = 0

    this.messagePanelTween1:ResetToBeginning()
    this.messagePanelTween2:ResetToBeginning()
    this.messageTypeLabel.text = ""
    this.messageDetailLabel.text = ""

    this.levelUpPanelTween1:ResetToBeginning()
    this.levelUpPanelTween2:ResetToBeginning()
    this.levelUpLabel.text = UnityClassUtils.LanguageString.GetLang("1001805", tostring(this.level))

    if this.levelUpPanelEffect.activeSelf == false then
        this.levelUpPanelEffect:SetActive(true)
    end
    this.levelUpPanelTween1:PlayForward()
    this.levelUpPanelTween2:PlayForward()
end

function M.OnLevelUpPanelTweenFinished()
    if this.messagePanelEffect.activeSelf == false then
        this.messagePanelEffect:SetActive(true)
    end
    
    this.messagePanelTween1.enabled = true
    this.messagePanelTween2.enabled = true
    this.OnMessagePanelTweenFinished()
end

function M.OnMessagePanelTweenFinished()
    if this.curMessageTypeIndex == 0 then
        if this.addPoints <= 0 then
            this.curMessageTypeIndex = 1
            this.curMessageDetailIndex = 0
            this.OnMessagePanelTweenFinished()
        else
            this.curMessageTypeIndex = 1
            this.curMessageDetailIndex = 0
            this.messagePanelTween1:ResetToBeginning()
            this.messagePanelTween2.from = Vector3.New(0, this.MESSAGE_BASE_Y, 0)
            this.messagePanelTween2.to = Vector3.New(0, this.MESSAGE_BASE_Y ,0)
            this.messagePanelTween2:ResetToBeginning()
            this.messageTypeLabel.text = UnityClassUtils.LanguageString.GetLang("1001803")
            this.messageDetailLabel.text = "+" .. tostring(this.addPoints)
            this.messagePanelTween1:PlayForward()
            this.messagePanelTween2:PlayForward()
        end
    elseif this.curMessageTypeIndex == 1 then
        if this.unlockedBluePrintId == nil or this.curMessageDetailIndex >= this.unlockedBluePrintId.Count then
            this.curMessageTypeIndex = 2
            this.curMessageDetailIndex = 0
            this.OnMessagePanelTweenFinished()
        else
            this.curMessageDetailIndex = this.curMessageDetailIndex + 1

            if this.curMessageDetailIndex == 1 then
                this.messageTypeLabel.text = UnityClassUtils.LanguageString.GetLang("1001802")
                local detailStr = ""
                for i = 0, this.unlockedBluePrintId.Count - 1 do
                    local bluePrintConfig = UnityClassUtils.BlueprintConfig.GetConfig(this.unlockedBluePrintId[i])
                    if bluePrintConfig ~= nil then
                        local itemConfig = UnityClassUtils.ItemConfig.GetConfig(bluePrintConfig.ProductId)
                        if itemConfig ~= nil then
                            detailStr = detailStr .. UnityClassUtils.LanguageString.GetLang(itemConfig.Name) .. "\n"
                        end
                    end
                end
                this.messageDetailLabel.text = detailStr
                
                this.messagePanelTween1:ResetToBeginning()
                this.messagePanelTween1:PlayForward()
            end

            this.messagePanelTween2.from = Vector3.New(0, this.MESSAGE_BASE_Y + (this.curMessageDetailIndex - 1) * this.MESSAGE_OFFSET_Y, 0)
            if this.curMessageDetailIndex == this.unlockedBluePrintId.Count then
                this.messagePanelTween2.to = Vector3.New(0, this.MESSAGE_BASE_Y + (this.curMessageDetailIndex - 1) * this.MESSAGE_OFFSET_Y, 0)
            else
                this.messagePanelTween2.to = Vector3.New(0, this.MESSAGE_BASE_Y + this.curMessageDetailIndex * this.MESSAGE_OFFSET_Y, 0)
            end
            this.messagePanelTween2:ResetToBeginning()
            this.messagePanelTween2:PlayForward()
        end
    elseif this.curMessageTypeIndex == 2 then
        if this.unlockedRaidId == nil or this.curMessageDetailIndex >= this.unlockedRaidId.Count then
            PanelManager.Close(PanelId.LEVEL_UP_PANEL, nil)
        else
            this.curMessageDetailIndex = this.curMessageDetailIndex + 1

            if this.curMessageDetailIndex == 1 then
                this.messageTypeLabel.text = UnityClassUtils.LanguageString.GetLang("1001804")
                local detailStr = ""
                for i = 0, this.unlockedRaidId.Count - 1 do
                    local raidConfig = UnityClassUtils.RaidConfig.GetConfig(this.unlockedRaidId[i])
                    if raidConfig ~= nil then
                        detailStr = detailStr ..UnityClassUtils.LanguageString.GetLang(raidConfig.Name) .. "\n"
                    end
                end
                this.messageDetailLabel.text = detailStr

                this.messagePanelTween1:ResetToBeginning()
                this.messagePanelTween1:PlayForward()
            end

            this.messagePanelTween2.from = Vector3.New(0, this.MESSAGE_BASE_Y + (this.curMessageDetailIndex - 1) * this.MESSAGE_OFFSET_Y, 0)
            if this.curMessageDetailIndex == this.unlockedRaidId.Count then
                this.messagePanelTween2.to = Vector3.New(0, this.MESSAGE_BASE_Y + (this.curMessageDetailIndex - 1) * this.MESSAGE_OFFSET_Y, 0)
            else
                this.messagePanelTween2.to = Vector3.New(0, this.MESSAGE_BASE_Y + this.curMessageDetailIndex * this.MESSAGE_OFFSET_Y, 0)
            end
            this.messagePanelTween2:ResetToBeginning()
            this.messagePanelTween2:PlayForward()
        end
    end
end

return LevelUpPanel