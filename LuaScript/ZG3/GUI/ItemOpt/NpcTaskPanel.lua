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
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance
local Utils = require('ZG3/Utils/Utils')
local GuiUtils = ZG3.Utils.GuiUtils
local GuideConfig = LTConfig.GuideConfig
local ItemConfig = LTConfig.ItemConfig
local DialogActionsDialogConfig=LTConfig.DialogActionsDialogConfig
local ExpressionPostionsExpressionPositionsConfig=LTConfig.ExpressionPostionsExpressionPositionsConfig
local GuideController = ZG3.Controller.GuideController.Instance
local GuideLineMgr = ZG3.Manager.GuideLineMgr
local Texture = UnityEngine.Texture
local NpcTaskPanel = 
{
    ONE_LINE_CELL_COUNT=10,
	CELL_OFFSET_X=0,
	CELL_HEIGHT = 100,   --单个高度
    CELL_WIDTH = 100,
}
local M = NpcTaskPanel
local this = NpcTaskPanel


function M.Awake(go)
    this.obj = go
	--this.panel=go:GetComponent(typeof(UIPanel))
	--this.panel.depth=5
	--[[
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

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_NPC_CHAT_SKIP, this.SkipClicked)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_NPC_CHAT_NEXT, this.NextClicked)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_DIALOG_YES, this.dialogYesClicked)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_DIALOG_NO, this.dialogNoClicked)
	--]]
	this.TittleLabel=go.transform:Find("TaskBG/Tittle/TittleLabel"):GetComponent(typeof(UILabel))
	this.LabelTaskTitle=go.transform:Find("TaskBG/BG/WhiteBG/Tittle01/LabelTaskTitle"):GetComponent(typeof(UILabel))
	this.LabelTaskContent=go.transform:Find("TaskBG/BG/WhiteBG/Tittle01/LabelTaskContent"):GetComponent(typeof(UILabel))
	this.LabelDesTitle=go.transform:Find("TaskBG/BG/WhiteBG/Tittle02/LabelDesTitle"):GetComponent(typeof(UILabel))
	this.LabelDesContent=go.transform:Find("TaskBG/BG/WhiteBG/Tittle02/LabelDesContent"):GetComponent(typeof(UILabel))
	this.LabelReward=go.transform:Find("TaskBG/BG/WhiteBG/Tittle03/LabelReward"):GetComponent(typeof(UILabel))
	this.PropBG01=go.transform:Find("TaskBG/BG/WhiteBG/Tittle02/PropBG01").gameObject
	this.PropBGPrefb=go.transform:Find("Template/PropBG").gameObject
	this.blueprintScrollview=go.transform:Find("TaskBG/BG/WhiteBG/Tittle02/PropBG01/Grid"):GetComponent(typeof(UIScrollView))
	this.blueGrid=go.transform:Find("TaskBG/BG/WhiteBG/Tittle02/PropBG01/Grid"):GetComponent(typeof(UIGrid))
	
	this.title3Go=go.transform:Find("TaskBG/BG/WhiteBG/Tittle03/PropBG01").gameObject
	this.titleGrid3=go.transform:Find("TaskBG/BG/WhiteBG/Tittle03/PropBG01/Grid"):GetComponent(typeof(UIGrid))
	this.buttonLabel=go.transform:Find("TaskBG/BG/WhiteBG/GoButtonBG/GoLabel"):GetComponent(typeof(UILabel))
	local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSGAE_CLOSE_NPCTASK, this.ClosePanel)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSGAE_NPC_TASK_GO, this.GoClicked)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSGAE_NPC_TASK_ITEM_CLICK, this.OnItemClick)
end

function M.ClosePanel()
	PanelManager.Close(PanelId.NPC_TASKPANEL, nil)
end

function M.GoClicked()
	 GuideLineMgr.Instance:ShowGuideEffect()
     
     if this.guideConfig.Type == 2 then --蓝图
			local configIdTab=UnityClassUtils.StrSplit(this.guideConfig.CompCond, ",")
			local configId=configIdTab[1]
            local itemConfig = ItemConfig.GetConfig(configId)
            GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
            PanelManager.CheckShow(PanelId.BLUEPRINT, itemConfig.BluePrintId)
	elseif this.guideConfig.Type  == 3 then --家里摆放单个物品
		local configIdTab=UnityClassUtils.StrSplit(this.guideConfig.CompCond, ",")
		local configId=tonumber(configIdTab[1])
		local configNum=configIdTab[2]
		if(Utils.CheckInHomeRaid(LuaDataMgr.gameDataMgr.CurrentRaidId)) then
			local hasItem = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(configId, configNum)    
			if hasItem then
				BuildModeMgr:Enter(configId) 
			else
				local itemConfig = ItemConfig.GetConfig(configId)
				if(itemConfig ~= nil) then
					GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
					PanelManager.CheckShow(PanelId.BLUEPRINT, itemConfig.BluePrintId)
				end
			end
		else -- 提示 需要在家做这个摆放任务
			local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1001671")
			UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)            
		end 
	elseif this.guideConfig.Type  == 8 and Utils.CheckInHomeRaid(LuaDataMgr.gameDataMgr.CurrentRaidId) then
		 BuildModeMgr:Enter(-3)
	elseif this.guideConfig.Type  == 10 and Utils.CheckInHomeRaid(LuaDataMgr.gameDataMgr.CurrentRaidId) then
		BuildModeMgr:Enter(-2)
	else	
		PanelManager.Close(PanelId.NPC_TASKPANEL, nil)
    end
end




function M.Initialize()

end

--msg.Data/Body == ItemID   10/15 modifyed for BluePrintPanel(修改部分注释掉了)
--msg.Data/Body[1] == PackItem。什么的才不是，明明只是个ID
--msg.Body[2] == cellPosition(和mousePosition不一样的！)
--msg.Body[3] == cellWidth
--msg.Body[4] == cellHeight
--msg.Body[5] == pet feature专用 true为显示当前宠物是否解锁提示
function M.OnShow(msg)
	this.TittleLabel.text=UnityClassUtils.LanguageString.GetLang("1002173")
	this.LabelTaskTitle.text=UnityClassUtils.LanguageString.GetLang("1002175")
	this.LabelDesTitle.text=UnityClassUtils.LanguageString.GetLang("1002176")
	this.LabelReward.text=UnityClassUtils.LanguageString.GetLang("1002177")
	this.buttonLabel.text=UnityClassUtils.LanguageString.GetLang("1002178")
	local guideData = GuideController:GetCurrentGuideData()
	if guideData==nil then return end
	
	local guideConfigId=msg.Body[1]
	local guideConfig = GuideConfig.GetConfig(guideConfigId)
	this.guideConfig=guideConfig
	this.LabelTaskContent.text = UnityClassUtils.LanguageString.GetLang(guideConfig.Title, guideData.owneNum, guideData.configNum)
	this.LabelDesContent.text=UnityClassUtils.LanguageString.GetLang(guideConfig.Desc)
	if guideConfig.Type==2 then
		this.PropBG01:SetActive(true)
		--this.LabelDesContent.gameObject:SetActive(false)
		
		--这里要设置里面的东西
		local guideData = GuideController:GetCurrentGuideData()
		if guideData~=nil then
			
			local listChildren=this.blueGrid:GetChildList()
			for i=1,listChildren.Count do
				this.blueGrid:RemoveChild(listChildren[i])
			end
			local bluePrintList = guideData.bluePrintList
			local size = bluePrintList.Count / 3
			for i=0,size-1 do
				local CellGO = NGUITools.AddChild(this.blueGrid.gameObject, this.PropBGPrefb)
				if (not CellGO.activeSelf) then
					CellGO:SetActive(true)
				end

				--pos
				local line = math.floor(i / this.ONE_LINE_CELL_COUNT)
				local index = i % this.ONE_LINE_CELL_COUNT

				local pos = Vector3.New(this.CELL_OFFSET_X + index * this.CELL_WIDTH, - line * this.CELL_HEIGHT, 0)
				CellGO.transform.localPosition = pos

				this.SetCell(CellGO, bluePrintList[i * 3 + 0], bluePrintList[i * 3 + 2], bluePrintList[i * 3 + 1],true)
				this.blueGrid:Reposition()
			end
			
		end
	else
		this.PropBG01:SetActive(false)
		this.LabelDesContent.gameObject:SetActive(true)
	end
	if guideConfig.Rewards~=nil and guideConfig.Rewards~="" then
		this.title3Go:SetActive(true)
		this.rewardsList = UnityClassUtils.StrSplit(guideConfig.Rewards, "|")
		for i=1,#this.rewardsList do
			local oneConfigList=UnityClassUtils.StrSplit(this.rewardsList[i], ",")
			local CellGO = NGUITools.AddChild(this.titleGrid3.gameObject, this.PropBGPrefb)
			if (not CellGO.activeSelf) then
					CellGO:SetActive(true)
			end
			--pos
			local line = math.floor(i / this.ONE_LINE_CELL_COUNT)
			local index = i % this.ONE_LINE_CELL_COUNT

			local pos = Vector3.New(this.CELL_OFFSET_X + index * this.CELL_WIDTH, - line * this.CELL_HEIGHT, 0)
			CellGO.transform.localPosition = pos

			this.SetCell(CellGO, oneConfigList[1], 0, oneConfigList[2],false)
			this.blueGrid:Reposition()
		end
		
	else
		this.title3Go:SetActive(false)
	end
	
end


function M.SetCell(go, itemId, owneNum, configNum,showOwn)
    go.name = tostring(itemId)
    local PropSpr = UIUtils.FindChildComponent(go, "Prop", UISprite)
    local PropLbl = UIUtils.FindChildComponent(go, "Label", UILabel)
	if showOwn==false then
		local itemConfig = ItemConfig.GetConfig(itemId)
		
		UnityClassUtils.SetSprite(PropSpr, itemConfig.Id)
		PropLbl.text = configNum
		UnityClassUtils.LogUtils.Warn("zyc configNum is "..configNum)
	else
		 local itemConfig = ItemConfig.GetConfig(itemId)

		UnityClassUtils.SetSprite(PropSpr, itemConfig.Id)
		PropLbl.text = owneNum.."/"..configNum
		if (owneNum >= configNum) then
			PropLbl.color = Color.New(120/255, 243/255, 133/255)
		else
			PropLbl.color = Color.New(221/255, 82/255, 82/255)
		end
	end

end


function M.Start()

end

function M.Update()

end

function M.OnDestroy()
	
end

function M.OnClose()
	
end


function M.SetPetFeaturePanelDesp(isShowLock)
    
end

function M.SetPanelDesp()
	
end

function M.OnItemClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    PanelManager.CheckShow(PanelId.TIPS, { tonumber(msg.target.name), msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height})
end

return NpcTaskPanel