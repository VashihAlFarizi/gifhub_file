local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local MessageManager = require("ZG3/Manager/MessageManager")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance
local DialogActionsDialogConfig=LTConfig.DialogActionsDialogConfig
local ExpressionPostionsExpressionPositionsConfig=LTConfig.ExpressionPostionsExpressionPositionsConfig
local GuideController = ZG3.Controller.GuideController.Instance
local GuideConfig = LTConfig.GuideConfig
local Texture = UnityEngine.Texture
local NpcDialoguePanel = 
{
    
}
local M = NpcDialoguePanel
local this = NpcDialoguePanel


function M.Awake(go)
    this.obj = go
	this.panel=go:GetComponent(typeof(UIPanel))
	this.panel.depth=5
	this.MaskGameObject=go.transform:Find("Mask").gameObject
	this.MessagePanelGo=go.transform:Find("MessagePanel").gameObject
	this.Texture=go.transform:Find("Texture"):GetComponent(typeof(UITexture))
	
	this.CharacterBGSprite=go.transform:Find("CharacterBG"):GetComponent(typeof(UISprite))
	this.expressionSprite=go.transform:Find("CharacterBG/expression"):GetComponent(typeof(UISprite))
	this.SakiBGSprite=go.transform:Find("SakiBG"):GetComponent(typeof(UISprite))
	this.SakiExpressionSprite=go.transform:Find("SakiBG/expression"):GetComponent(typeof(UISprite))
	this.NpcNameLabel=go.transform:Find("DialogueBG/NpcNameLabel"):GetComponent(typeof(UILabel))
	this.contentLabel=go.transform:Find("DialogueBG/Label"):GetComponent(typeof(UILabel))
	this.SkipLabel=go.transform:Find("DialogueBG/SkipLabel"):GetComponent(typeof(UILabel))
	this.MessageLabel=go.transform:Find("MessagePanel/MessageBG/MessageLabel"):GetComponent(typeof(UILabel))
	
	this.NeedSatyTime=0
	--[[
    this.RootObj = UIUtils.FindChildGo(go, "TransformZ")
--Title
    this.ItemtipsLabel = UIUtils.FindChildComponent(this.RootObj, "ItemtipsBG/ItemtipsLabel", UILabel)
--Body
--Label
    this.TipsLabel = UIUtils.FindChildComponent(this.RootObj, "TipsLabel", UILabel)
    this.AttriLabel = UIUtils.FindChildComponent(this.RootObj, "AttriLabel", UILabel)
    this.FromLabel = UIUtils.FindChildComponent(this.RootObj, "FromLabel", UILabel)
--BG
    this.TipsExplainBGSprite = UIUtils.FindChildComponent(this.RootObj, "TipsExplainBG", UISprite)
    this.Get_Btn=UIUtils.FindChildComponent(this.RootObj, "Get_Btn", UISprite)
    this.Get_Btn.gameObject:SetActive(false)
	--]]
    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_NPC_CHAT_SKIP, this.SkipClicked)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_NPC_CHAT_NEXT, this.NextClicked)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_DIALOG_YES, this.dialogYesClicked)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_DIALOG_NO, this.dialogNoClicked)
end

function M.SkipClicked()
	
	this.MessagePanelGo:SetActive(true)
	
end

function M.NextClicked()
	--先看看时间
	if this.NeedSatyTime>0 then 
		return 
	end
	if this.nextConversationId==nil or this.nextConversationId==0 then
		PanelManager.Close(PanelId.NPC_CHATDIALOG, nil)
		if this.isGuide==true then
			this.QuestOver()
		else
			if this.guideId~=nil then
				this.NotType4Sayings()
			end
		end
	else
		--不等于nil
		this.ShowOneItem(this.nextConversationId)
	end
end


function M.NotType4Sayings()
	local guideConfig = GuideConfig.GetConfig(this.guideId)
	if guideConfig~=nil and guideConfig.Rewards~=nil and guideConfig.Rewards~="" then
		GuideController:GuideOverGetRequest(guideConfig.Id)
	end
end

function M.QuestOver()
	local currentGuide = GuideController:GetCurrentGuideData()
	if currentGuide~=nil and currentGuide:ChceckIsComplete()==false then
		if currentGuide.guideConfigId~=0 then
			local guideConfig = GuideConfig.GetConfig(currentGuide.guideConfigId)
			--结束这个引导了
			currentGuide.owneNum=1
			GuideController:UpdateAndCheckState()
			if guideConfig~=nil and guideConfig.Rewards~=nil and guideConfig.Rewards~="" then
				GuideController:GuideOverGetRequest(guideConfig.Id)
			end
		end
	end
end


function M.dialogYesClicked()
	--任务完成，关闭本对话
	PanelManager.Close(PanelId.NPC_CHATDIALOG, nil)
	if this.isGuide==true then
		this.QuestOver()
	else
		if this.guideId~=nil then
			this.NotType4Sayings()
		end
	end 
end

function M.dialogNoClicked()
	this.MessagePanelGo:SetActive(false)
end



function M.Initialize()

end


--msg.Data/Body[1] 是不是guide表中的对话任务
--msg.Body[2] == 对话id 
--msg.Body[3] == 对话的npcid 暂时没又用到
--msg.Body[4] == 在guide表中的id 不是guide中的任务填空
function M.OnShow(msg)
	local values=msg.Body
	this.isGuide=msg.Body[1]
	this.Texture.gameObject:SetActive(false)
	this.MaskGameObject:SetActive(false)
	local conersaionId=msg.Body[2]
	this.firstConversationId=msg.Body[2]
	local npcid=msg.Body[3]
	this.guideId=msg.Body[4]
	this.npcid=npcid
	this.ShowOneItem(conersaionId)
	GuideController:SetStateConversation(1,this.npcid)
	this.MessageLabel.text=UnityClassUtils.LanguageString.GetLang("1001815")
	this.MessagePanelGo:SetActive(false)

    local npcUint = UnityClassUtils.GameDataMgr.Instance:GetNpcUnitByStaticId(this.npcid)
    if npcUint ~= nil then
        npcUint:SetTarget()
    end
end

local function SetPic()
	if this.Drawing~=nil and this.Drawing~="" then
		local wait=ResourceMgr.LoadResource("Res/Atlas/UI/"..this.Drawing..".prefab", typeof(UIAtlas), true)
		UnityClassUtils.yield(wait)
		this.CharacterBGSprite.atlas=wait.Resource:GetComponent(typeof(UIAtlas))
		this.expressionSprite.atlas=wait.Resource:GetComponent(typeof(UIAtlas))
		this.CharacterBGSprite.spriteName="Expression_"..this.Drawing.."_"..this.DrawingBG
		this.expressionSprite.spriteName="Expression_"..this.Drawing.."_"..this.Expression
		this.CharacterBGSprite:MakePixelPerfect()
		this.expressionSprite:MakePixelPerfect()
		local ExpressionPostionsExpressionPositionsConfig=ExpressionPostionsExpressionPositionsConfig.GetConfig(this.PositionID1)
		this.expressionSprite.gameObject.transform.localPosition=Vector3.New(ExpressionPostionsExpressionPositionsConfig.LeftX,ExpressionPostionsExpressionPositionsConfig.LeftY,0)
	else
		this.CharacterBGSprite.atlas=nil
		this.expressionSprite.atlas=nil
		this.CharacterBGSprite.spriteName=nil
		this.expressionSprite.spriteName=nil
		UnityClassUtils.yield(null)
	end
	
	if this.RightDrawing~=nil and this.RightDrawing~="" then
		local rightwait=ResourceMgr.LoadResource("Res/Atlas/UI/"..this.RightDrawing..".prefab", typeof(UIAtlas), true)
		UnityClassUtils.yield(rightwait)
		this.SakiBGSprite.atlas=rightwait.Resource:GetComponent(typeof(UIAtlas))
		this.SakiExpressionSprite.atlas=rightwait.Resource:GetComponent(typeof(UIAtlas))
		this.SakiBGSprite.spriteName="Expression_"..this.RightDrawing.."_"..this.RightDrawingBG
		this.SakiExpressionSprite.spriteName="Expression_"..this.RightDrawing.."_"..this.RightExpression
		this.SakiBGSprite:MakePixelPerfect()
		this.SakiExpressionSprite:MakePixelPerfect()
		local ExpressionPostionsExpressionPositionsConfig=ExpressionPostionsExpressionPositionsConfig.GetConfig(this.PositionID2)
		this.SakiExpressionSprite.gameObject.transform.localPosition=Vector3.New(ExpressionPostionsExpressionPositionsConfig.RightX,ExpressionPostionsExpressionPositionsConfig.RightY,0)
	else
		this.SakiBGSprite.atlas=nil
		this.SakiExpressionSprite.atlas=nil
		this.SakiBGSprite.spriteName=nil
		this.SakiExpressionSprite.spriteName=nil
		UnityClassUtils.yield(null)
	end
	
end

local function SetTextureBg()
	local path
	if LuaDataMgr.useBundle then
		path = "Res/Textures/Default/"..this.textureName..".tex"
	else
		path = "Res/Textures/Default/"..this.textureName..".png"
	end
    local waitRes = ResourceMgr.LoadResource(path, typeof(Texture), false)
    local yield = coroutine.yield
    yield(waitRes)
    this.Texture.mainTexture = waitRes.Resource
	this.Texture.gameObject:SetActive(true)
end

function M.ShowOneItem(itemid)
	local DialogActionsDialogConfig=DialogActionsDialogConfig.GetConfig(itemid)
	if DialogActionsDialogConfig.Name~=nil and DialogActionsDialogConfig.Name~="" then
		if DialogActionsDialogConfig.Name=="[characterName]" then
			this.NpcNameLabel.text=ZG3.Engine.GameDataMgr.Instance.myProfile.name
		else
			this.NpcNameLabel.text=UnityClassUtils.LanguageString.GetLang(DialogActionsDialogConfig.Name)
		end
		
	else
		this.NpcNameLabel.text=""
	end
	if DialogActionsDialogConfig.Message~=nil and DialogActionsDialogConfig.Message~="" then
		this.contentLabel.text=UnityClassUtils.LanguageString.GetLang(DialogActionsDialogConfig.Message)
	else
		this.contentLabel.text=""
	end
	this.SkipLabel.text=UnityClassUtils.LanguageString.GetLang("1001818")
	if DialogActionsDialogConfig.HideCover==nil or DialogActionsDialogConfig.HideCover==false then
		this.MaskGameObject:SetActive(true)
	else
		this.MaskGameObject:SetActive(false)
	end
	if DialogActionsDialogConfig.DialogStayTime==nil then
		this.NeedSatyTime=0.1
	else
		this.NeedSatyTime=DialogActionsDialogConfig.DialogStayTime/1000.0
	end
	if  DialogActionsDialogConfig.CoverBG==nil or DialogActionsDialogConfig.CoverBG=="" then
		this.Texture.gameObject:SetActive(false)
	else
		this.textureName=DialogActionsDialogConfig.CoverBG
		CoroutineMgr.StartCoroutine(SetTextureBg)
	end
	
	
	this.nextConversationId=DialogActionsDialogConfig.NextDialog
	this.Drawing=DialogActionsDialogConfig.Drawing
	this.DrawingBG=DialogActionsDialogConfig.DrawingBG
	this.Expression=DialogActionsDialogConfig.Expression
	this.PositionID1=DialogActionsDialogConfig.PositionID1
	
	this.RightDrawing=DialogActionsDialogConfig.RightDrawing
	this.RightDrawingBG=DialogActionsDialogConfig.RightDrawingBG
	this.RightExpression=DialogActionsDialogConfig.RightExpression
	this.PositionID2=DialogActionsDialogConfig.PositionID2
	CoroutineMgr.StartCoroutine(SetPic)
	
	
end


function M.Start()

end

function M.Update()
	if this.NeedSatyTime>0 then
		this.NeedSatyTime=this.NeedSatyTime-Time.deltaTime
	else
		this.NeedSatyTime=0
	end
end

function M.OnDestroy()
	
end

function M.OnClose()
	GuideController:SetStateConversation(0,this.npcid)
--	if 48000192==this.firstConversationId then
--		--接着引导
--		--UnityClassUtils.GameDataMgr.Instance.cameraManager.moveOffPosition=UnityClassUtils.GameDataMgr.Instance.cameraManager.moveOffPosition+Vector3.New(22,0,16)
--		WorldMapMgr:guideToClickRun()
--	end

    local npcUint = UnityClassUtils.GameDataMgr.Instance:GetNpcUnitByStaticId(this.npcid)
    if npcUint ~= nil then
        npcUint:ClearTarget()
    end
end


function M.SetPetFeaturePanelDesp(isShowLock)
    
end

function M.SetPanelDesp()
	
end
--[[
function M.SetPanelPos(msg)
   
end

function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.TIPS, nil)
end
--]]
return NpcDialoguePanel