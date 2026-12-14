local UIUtils = require("ZG3/Utils/UIUtils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local MessageManager = require("ZG3/Manager/MessageManager")

local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local DeadPanel = {
  	DISP_FIRST_TIPS = 2,
  	DISP_SECOND_TIPS = 5,
  	DISP_THIRD_TIPS = 10,
}

local M = DeadPanel
local this = DeadPanel


function M.Awake(go)
	this.DeadLabel = UIUtils.FindChildComponent(go, "DeadBG/DeadLabel", UILabel)
	this.KillYouLabel = UIUtils.FindChildComponent(go, "DeadBG/KillYouLabel", UILabel)
	this.TimeAliveLabel = UIUtils.FindChildComponent(go, "DeadBG/TimeAliveLabel", UILabel)
	
	
	this.FirstIcon = UIUtils.FindChildComponent(go, "DiedOfThirst/tex01", UISprite)
	this.SecondIcon = UIUtils.FindChildComponent(go, "DiedOfThirst/tex02", UISprite)
	this.ThirdIcon = UIUtils.FindChildComponent(go, "DiedOfThirst/tex03", UISprite)

	this.FirstLabel = UIUtils.FindChildComponent(go, "DiedOfThirst/tex01/Label", UILabel)
	this.SecondLabel = UIUtils.FindChildComponent(go, "DiedOfThirst/tex02/Label", UILabel)
	this.ThirdLabel = UIUtils.FindChildComponent(go, "DiedOfThirst/tex03/Label", UILabel)

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_REVIVE, this.OnReviveButtonClick)
end

--[[
msg.Body[0] kill Text
msg.Body[1] Alive Label
msg.Body[2]	deadType
msg.Body[3]	deadCount
msg.Body[4] showClear

deadType:0.默认 1.饿死 2.渴死
]]

function M.OnShow(msg)
	this.TimeAliveLabel.text = UnityClassUtils.LanguageString.GetLang("1000249", msg.Body[1])

	--这里应该是获取表里数据的
	if nil == msg.Body[2] or nil == msg.Body[3] then
		return
	end
	if msg.Body[2] == 0 then
		this.KillYouLabel.text = msg.Body[0]
    	this.DeadLabel.text = UnityClassUtils.LanguageString.GetLang("1000248")
		this.deadTipsConfig = UnityClassUtils.DeadTipsConfig.GetConfig(13100001)
	elseif msg.Body[2] == 1 then
		this.KillYouLabel.text = ""
    	this.DeadLabel.text = UnityClassUtils.LanguageString.GetLang("1000823")
		this.deadTipsConfig = UnityClassUtils.DeadTipsConfig.GetConfig(13100002)
	elseif msg.Body[2] == 2 then
		this.KillYouLabel.text = ""
    	this.DeadLabel.text = UnityClassUtils.LanguageString.GetLang("1000824")
		this.deadTipsConfig = UnityClassUtils.DeadTipsConfig.GetConfig(13100003)
	end
	if msg.Body[4]==1 then
		this.DeadLabel.text =UnityClassUtils.LanguageString.GetLang("1000215")
	end

	if nil ~= this.deadTipsConfig then
		this.RefreshDeadTips(msg.Body[3])
	end
end

function M.Start()
	 
end

function M.Destroy()

end

function M.RefreshDeadTips(deadCount)
	isShowFirstTip = this.DISP_FIRST_TIPS <= deadCount
	isShowSwcondTip = this.DISP_SECOND_TIPS <= deadCount
	isShowThirdTip = this.DISP_THIRD_TIPS <= deadCount
	--分别对应0,1,2,3
	if this.FirstIcon.gameObject.activeSelf ~= isShowFirstTip then
		this.FirstIcon.gameObject:SetActive(isShowFirstTip)
	end
	if this.SecondIcon.gameObject.activeSelf ~= isShowSwcondTip then
		this.SecondIcon.gameObject:SetActive(isShowSwcondTip)
	end
	if this.ThirdIcon.gameObject.activeSelf ~= isShowThirdTip then
		this.ThirdIcon.gameObject:SetActive(isShowThirdTip)
	end

	if isShowFirstTip then
		this.SetSingleTip(this.FirstIcon, this.FirstLabel, this.deadTipsConfig.TipsPicture1, this.deadTipsConfig.Language1)
		if isShowSwcondTip then
			this.SetSingleTip(this.SecondIcon, this.SecondLabel, this.deadTipsConfig.TipsPicture2, this.deadTipsConfig.Language2)
			if isShowThirdTip then
				this.SetSingleTip(this.ThirdIcon, this.ThirdLabel, this.deadTipsConfig.TipsPicture3, this.deadTipsConfig.Language3)
			end
		end
	end
end

function M.SetSingleTip(targetSprite, targetLabel, spriteName, labelContent)
	targetSprite.spriteName = spriteName
	targetLabel.text = UnityClassUtils.LanguageString.GetLang(labelContent)
end

function M.OnReviveButtonClick()
    PanelManager.Close(PanelId.DEAD, nil)
    UnityClassUtils.HeroMgr.Instance:SendReviveMessage()
end

return DeadPanel