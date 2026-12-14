local GuiUtils = ZG3.Utils.GuiUtils
local EventConstants = require("ZG3/Constants/EventConstants")
local LuaComponent = ZG3.Lua.LuaComponent
local GameObject = UnityEngine.GameObject
local GameConfig = LTConfig.GameConfig
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local Screen = UnityEngine.Screen
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local ImageConfig = LTConfig.ImageConfig
local DisplayMessageMgr = require("ZG3/GUI/Message/DisplayMessageMgr")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local JobConfig = LTConfig.JobConfig
local ImageConfig = LTConfig.ImageConfig
local RaidConfig = LTConfig.RaidConfig
local MessageManager = require("ZG3/Manager/MessageManager")
-- local TeamPanelModel = require("ZG3/GUI/Team/TeamPanelModel")
local GameDataMgr = ZG3.Engine.GameDataMgr
local LuaUtils = ZG3.Utils.LuaUtils
local Screen = UnityEngine.Screen
local GuiMgr = ZG3.GUI.GuiMgr
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

--特殊消息，最好都集中放置在该面板中。
local M =
{
	--pvp关宁校场击杀消息
	COLOR_BLUE = Color.New(102/255,204/255,255/255), --blue
	COLOR_RED = Color.New(255/255,96/255,96/255), --red
	MSG_MAX_NUM_PVP = 3,	--最多堆叠几条消息
	msgsPvp = {},
	
	--点击人物出面板
	shiftLeftX = 120,	--X轴面板离人物的左距离
	shiftRightX = 50,	--X轴面板离人物的右距离
	shiftY = 20,	--Y轴面板离人物的距离
}

local SpecialMsgAll = M;
local this = M;

function M.Awake(go)
	LuaUIMgr.specialMsgAll = this
	GuiMgr.Instance.ClickModelPanel = go.transform:Find("RootView/ClickModelView").transform
	this.gameObject = go;
	this.LuaComponent = go:GetComponent(typeof(LuaComponent))
	this.rootGo = go.transform:Find("RootView")		--管理整个SpecialMsgAll可视性
	this.rootGo.gameObject:SetActive(true)
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.SYNC_ENTER_SCENE, this.Handler)		--切场景清除消息
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.MESSAGE_CLEAR, this.Handler)--清除现有消息
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.BC_SHOW_INVITE_PANEL, this.Handler)--邀请入队或者组队
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.BC_HINE_INVITE_BTNS, this.Handler)--隐藏面板
	
	PanelMsgManager.RegisterButtonHandler(this.LuaComponent,EventConstants.BC_INVITE_PLAYER, this.Handler)--邀请入队或者组队
	PanelMsgManager.RegisterButtonHandler(this.LuaComponent,EventConstants.BC_APPLY_TEAM, this.Handler)--申请入队
	PanelMsgManager.RegisterButtonHandler(this.LuaComponent,EventConstants.BC_INVITE_QIECUO, this.Handler)--切磋
	
	--pvp关宁校场
	this.rootGoPvp = go.transform:Find("RootView/PvpView")		
	this.tablePvp = go.transform:Find("RootView/PvpView/Table"):GetComponent(typeof(UITable))
	--pvp关宁校场:击杀消息
	this.messagePvpKill = go.transform:Find("RootView/PvpView/messagePvpKill")
	--pvp关宁校场:助攻消息
	this.messagePvpAssist = go.transform:Find("RootView/PvpView/messagePvpAssist")
	--pvp关宁校场:协杀消息
	this.messagePvpCoKill = go.transform:Find("RootView/PvpView/messagePvpCoKill")
	
	--点击人物模型出面板
	this.clickModelView = go.transform:Find("RootView/ClickModelView")
	this.clickModelBgSprite = go.transform:Find("RootView/ClickModelView/of"):GetComponent(typeof(UISprite))
	this.labelName = go.transform:Find("RootView/ClickModelView/of/LabelName"):GetComponent(typeof(UILabel))
end

--1.pvp关宁校场：击杀消息（camp表示玩家是击杀者，2表示是被击杀者）
function M.ShowPvpKillMsg(autoHideTime, killerName, victimName, camp, spriteName, cardOrSkillName, assistIds)
	--判错
	UnityClassUtils.LogUtils.Debug("SpecialMsgAll ShowPvpKillMsg",autoHideTime, killerName, victimName, camp, spriteName)
	if autoHideTime == nil or killerName == nil or victimName == nil or spriteName == nil then
		UnityClassUtils.LogUtils.Debug("SpecialMsgAll ShowPvpKillMsg error")
		return
	end
	
	-- this.rootGoPvp.gameObject:SetActive(true)	
	
	--增加一个消息控件并返回
	local msgTemp = DisplayMessageMgr.QueueMsg(autoHideTime, this.MSG_MAX_NUM_PVP, this.tablePvp, this.messagePvpKill, this.msgsPvp)

	-- --调整整体位置，保证对称
	-- local widget = msgTemp.transform:GetComponent(typeof(UIWidget))
	-- widget.width = 2000
	--击杀者名字
	local labelKillerName = msgTemp.transform:Find("KillerName"):GetComponent(typeof(UILabel))
	labelKillerName.text = killerName
	--被击杀者姓名	
	local labelVictimName = msgTemp.transform:Find("VictimName"):GetComponent(typeof(UILabel))
	labelVictimName.text = victimName
	--设置颜色
	if camp == 1 then
		labelKillerName.color = this.COLOR_BLUE 
		labelVictimName.color = this.COLOR_RED 
	elseif camp == 2 then
		labelKillerName.color = this.COLOR_RED 
		labelVictimName.color = this.COLOR_BLUE
	end
	--使用的卡牌
	local cardOrSkillGo = msgTemp.transform:Find("CardOrSkillName").gameObject
	local cardGo = msgTemp.transform:Find("Card").gameObject
	if LuaDataMgr.gameDataMgr.devProfile.isPvpShowMsgUseText then	--使用文字
		cardOrSkillGo:SetActive(true)
		cardGo:SetActive(false)
		local cardOrSkillLabel = msgTemp.transform:Find("CardOrSkillName"):GetComponent(typeof(UILabel))
		cardOrSkillLabel.text = cardOrSkillName
		labelKillerName.transform.localPosition = Vector3.New(cardOrSkillLabel.transform.localPosition.x - cardOrSkillLabel.width - 20, cardOrSkillLabel.transform.localPosition.y , cardOrSkillLabel.transform.localPosition.z)
	else	--使用图片
		cardOrSkillGo:SetActive(false)
		cardGo:SetActive(true)
		local spriteCard = msgTemp.transform:Find("Card/CardMask/CardSprite"):GetComponent(typeof(UISprite))
		spriteCard.spriteName = spriteName
		local cardBg = msgTemp.transform:Find("Card/CardBg"):GetComponent(typeof(UISprite))
		if camp == 1 then
			cardBg.color = this.COLOR_BLUE 
		else
			cardBg.color = this.COLOR_RED 
		end
	end

end

--2.pvp关宁校场：协杀消息
function M.ShowPvpCoKillMsg(autoHideTime, victimName)
	--判错
	UnityClassUtils.LogUtils.Debug("SpecialMsgAll ShowPvpCoKillMsg",autoHideTime, victimName)
	if autoHideTime == nil or victimName == nil then
		UnityClassUtils.LogUtils.Debug("SpecialMsgAll ShowPvpCoKillMsg error")
		return
	end
	killerName = LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.Name
	-- this.rootGoPvp.gameObject:SetActive(true)	
	
	--增加一个消息控件并返回
	local msgTemp = DisplayMessageMgr.QueueMsg(autoHideTime, this.MSG_MAX_NUM_PVP, this.tablePvp, this.messagePvpCoKill, this.msgsPvp)

	-- --调整整体位置，保证对称
	-- local widget = msgTemp.transform:GetComponent(typeof(UIWidget))
	-- widget.width = 2000
	--击杀者名字
	local labelKillerName = msgTemp.transform:Find("KillerName"):GetComponent(typeof(UILabel))
	labelKillerName.text = killerName
	labelKillerName.color = this.COLOR_BLUE 
	--被击杀者姓名	
	local labelVictimName = msgTemp.transform:Find("VictimName"):GetComponent(typeof(UILabel))
	labelVictimName.text = victimName
	labelVictimName.color = this.COLOR_RED 
end

--3.pvp关宁校场：助攻消息
function M.ShowPvpAssistMsg(autoHideTime, killerId, victimId)
	--判错
	UnityClassUtils.LogUtils.Debug("SpecialMsgAll ShowPvpAssistMsg",autoHideTime, killerId, victimId)
	if autoHideTime == nil or killerId == nil or victimId == nil then
		UnityClassUtils.LogUtils.Debug("SpecialMsgAll ShowPvpAssistMsg error")
		DisplayMessageMgr.ShowMessageContent("SpecialMsgAll ShowPvpAssistMsg error")
		return
	end
	-- this.rootGoPvp.gameObject:SetActive(true)	
	
	--增加一个消息控件并返回
	local msgTemp = DisplayMessageMgr.QueueMsg(autoHideTime, this.MSG_MAX_NUM_PVP, this.tablePvp, this.messagePvpAssist, this.msgsPvp)
	
	-- --调整整体位置，保证对称
	-- local widget = msgTemp.transform:GetComponent(typeof(UIWidget))
	-- widget.width = 2000
	--击杀者
	local labelKiller = msgTemp.transform:Find("Assist/KillerName"):GetComponent(typeof(UILabel))
	labelKiller.text = this.GetNameByPid(killerId)
	labelKiller.color = this.COLOR_BLUE 
	--被击杀者	
	local labelVictim = msgTemp.transform:Find("Assist/VictimName"):GetComponent(typeof(UILabel))
	labelVictim.text = this.GetNameByPid(victimId)
	labelVictim.color = this.COLOR_RED 
end

--------------------------------------------------------辅助函数---------------------------------------------------
--根据玩家id获取头像
function M.GetHeadImgByPid(playerId)
	local targetUnit = LuaDataMgr.gameDataMgr:GetPlayerUnit(playerId)
	if targetUnit ~= nil then
		local jobCfg = JobConfig.GetConfig(targetUnit.ClientData.job)
		if nil == jobCfg then
			UnityClassUtils.LogUtils.Debug("JobConfig not found, ID = " .. targetUnit.ClientData.job)
		else
			local imageCfg = ImageConfig.GetConfig(jobCfg.HeadImage)
        	if nil == imageCfg then
            	UnityClassUtils.LogUtils.Debug("ImageConfig not found, ID = " .. jobCfg.HeadImage)
        	else
            	return imageCfg.ImgName
        	end
		end
	else
		UnityClassUtils.LogUtils.Debug("ShowPvpKillMsg targetUnit is nil")
	end
	return nil
end

--根据玩家id获取名字
function M.GetNameByPid(playerId)
	local targetUnit = LuaDataMgr.gameDataMgr:GetPlayerUnit(playerId)
	if targetUnit ~= nil then
		if targetUnit.ClientData ~= nil then
			return targetUnit.ClientData.Name
		else
			DisplayMessageMgr.ShowMessageContent("GetNameByPid targetUnit.ClientData is nil")
		end
	else
		DisplayMessageMgr.ShowMessageContent("GetNameByPid targetUnit is nil")
	end
	return nil
end

local btnHandler =
{
    [EventConstants.SYNC_ENTER_SCENE] = function(msg)--切场景清除关宁消息
		--UnityClassUtils.LogUtils.Debug("specialmsg SYNC_ENTER_SCENE")
		while this.tablePvp.transform.childCount > 0 do
        	GameObject.DestroyImmediate(this.tablePvp.gameObject.transform:GetChild(0).gameObject)
    	end
		-- this.rootGoPvp.gameObject:SetActive(false)
		this.msgsPvp = {}
    end,
	
	[EventConstants.MESSAGE_CLEAR] = function(msg)--清除关宁消息
		UnityClassUtils.LogUtils.Debug("specialmsg MESSAGE_CLEAR")
		while this.tablePvp.transform.childCount > 0 do
        	GameObject.DestroyImmediate(this.tablePvp.gameObject.transform:GetChild(0).gameObject)
    	end
		this.msgsPvp = {}
		--不在显示消息
		this.rootGoPvp.gameObject:SetActive(false)
    end,

	[EventConstants.BC_SHOW_INVITE_PANEL] = function(msg)--点击人物模型，出现邀请面板
		if msg.Body == nil then
			UnityClassUtils.LogUtils.Debug("BC_SHOW_INVITE_PANEL error")
			return
		end
		local raidCfg = RaidConfig.GetConfig(GameDataMgr.Instance.myPlayerInfo.InfoLogin.RaidId)
		if raidCfg.Id ~= nil and (raidCfg.Id == RaidConfig.PVPBattle or raidCfg.Id == RaidConfig.BattlePrepare) then
			return
		else
			this.clickModelView.gameObject:SetActive(true)
			local playerUnit = GameDataMgr.Instance:GetPlayerUnit(msg.Body)
			--更新姓名
			this.labelName.text = playerUnit.ClientData.Name
			--计算位置
			local ScreenActiveHeight = LuaUIMgr.uiRoot.activeHeight
    		local ScreenActiveWidth = ScreenActiveHeight * Screen.width * 1.0 / Screen.height
			local targetHudPos = playerUnit.hudController:GetTransform().localPosition
			local newPos = Vector3.New(targetHudPos.x + this.clickModelBgSprite.width/2 + this.shiftRightX, targetHudPos.y - this.clickModelBgSprite.height/2, targetHudPos.z)
			--调整位置保证不超出屏幕：X轴
			local lastX = newPos.x
			if (newPos.x + this.clickModelBgSprite.width/2) > ScreenActiveWidth/2 then
				lastX = targetHudPos.x - this.clickModelBgSprite.width/2 - this.shiftLeftX
			elseif (newPos.x - this.clickModelBgSprite.width/2) < -ScreenActiveWidth/2 then
				lastX = -ScreenActiveWidth/2 + this.clickModelBgSprite.width/2
			end
			--调整位置保证不超出屏幕：Y轴
			local lastY = newPos.y
			if (newPos.y + this.clickModelBgSprite.height/2) > ScreenActiveHeight/2 then
				lastY = ScreenActiveHeight/2 - this.clickModelBgSprite.height/2 - this.shiftY
			elseif (newPos.y - this.clickModelBgSprite.height/2) < -ScreenActiveHeight/2 then
				lastY = -ScreenActiveHeight/2 + this.clickModelBgSprite.height/2 + this.shiftY
			end
			--确定位置
			this.clickModelView.transform.localPosition = Vector3.New(lastX, lastY, newPos.z)
		end 
    end,	 

	[EventConstants.BC_INVITE_PLAYER] = function(msg)-- 邀请玩家入队或组队
		this.clickModelView.gameObject:SetActive(false)
		-- if TeamPanelModel.GetConfigValue("IsForbidTeamUp") == true then
  --           MessageManager.SendMessage(EventConstants.BC_TEAM_TIPS_MSG, "当前地图禁止组队")
  --           return
  --       end
        if GameDataMgr.Instance.teamMenberData ~= nil and GameDataMgr.Instance.teamMenberData.Length == GameConfig.TeamMemberLimit then
            MessageManager.SendMessage(EventConstants.BC_TEAM_TIPS_MSG, "队伍已满")
            return
        end
        if LuaUtils.clickPid ~= 0 then
			UnityClassUtils.LogUtils.Debug("发起 邀请入队")
            LuaUtils.LuaRequestInviteTeam()
        end 
    end,	
	
	[EventConstants.BC_APPLY_TEAM] = function(msg)-- 申请入队
		this.clickModelView.gameObject:SetActive(false)
        -- if TeamPanelModel.GetConfigValue("IsForbidTeamUp") == true then
        --     MessageManager.SendMessage(EventConstants.BC_TEAM_TIPS_MSG, "当前地图禁止组队")
        --     return
        -- end
        if GameDataMgr.Instance.teamMenberData ~= nil and GameDataMgr.Instance.teamMenberData.Length > 0 then
            MessageManager.SendMessage(EventConstants.BC_TEAM_TIPS_MSG, "已有队伍")
            return
        end
        if LuaUtils.clickPid ~= 0 then
            LuaUtils.LuaAskApplyTeam()
        end
    end,
	
	[EventConstants.BC_INVITE_QIECUO] = function(msg)-- 切磋
		this.clickModelView.gameObject:SetActive(false)
		if LuaUtils.clickPid ~= 0 then
            UnityClassUtils.LogUtils.Debug("要求切磋的id：",tostring(LuaUtils.clickPid))
            -- LuaDataMgr.masterDelegate:AskLaunchOneOnOne(LuaUtils.clickPid)
        end  
    end,
	
	[EventConstants.BC_HINE_INVITE_BTNS] = function(msg)-- 隐藏面板
		this.clickModelView.gameObject:SetActive(false)
    end,
	
}

function M.Handler(msg)
	if btnHandler == nil then
		return
	end 
    btnHandler[msg.eventId](msg)
end

function M.OnDestroy()
    LuaUIMgr.specialMsgAll = nil
	GuiMgr.Instance.ClickModelPanel = nil
end

function M.Initialize()
	--UnityClassUtils.LogUtils.Debug("specialmsg Initialize")
	--清除关宁消息
	while this.tablePvp.transform.childCount > 0 do
        GameObject.DestroyImmediate(this.tablePvp.gameObject.transform:GetChild(0).gameObject)
    end
	this.msgsPvp = {}
	this.rootGoPvp.gameObject:SetActive(true)
	
	--清除点击人物模型出的面板
	this.clickModelView.gameObject:SetActive(false)
end

return SpecialMsgAll
