local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local MessageManager = require("ZG3/Manager/MessageManager")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local GuiUtils = ZG3.Utils.GuiUtils
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local GuideConfig = LTConfig.GuideConfig
local ItemConfig = LTConfig.ItemConfig
local LanguageString = ZG3.Language.LanguageString
local TutorialSystem = ZG3.Tutorial.TutorialSystem
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local GuideController = ZG3.Controller.GuideController.Instance
local Utils = require('ZG3/Utils/Utils')
local LogUtils = LTClient.Utils.LogUtils
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance
local NoviceCollectionPanel = {
    BG_DEFAULT_HEIGHT_FOR_LABEL = 75,  --bg最基本高度
    BG_DEFAULT_HEIGHT_FOR_CELL = 70,  --bg最基本高度
    CELL_HEIGHT = 40,   --单个高度
    CELL_WIDTH = 90,
    CELL_OFFSET_X = 40, --cell距离左边偏移

    ONE_LINE_CELL_COUNT = 3,    --一行个数

    isTweening = false,
}

local M = NoviceCollectionPanel
local this = NoviceCollectionPanel


function M.Awake(go)
    this.transform = go.transform

    LuaUIMgr.noviceCollectionPanel = this

    --总的控制显示隐藏的node
    this.NoviceBG = UIUtils.FindChildComponent(go, "NoviceBG", UISprite)
	this.NoviceBGGo=go.transform:Find("NoviceBG").gameObject
    this.NoviceBG.gameObject:SetActive(false)

    this.tweenPosition = UIUtils.FindChildComponent(go, "NoviceBG", TweenPosition)

    this.CellsNode = UIUtils.FindChildGo(go, "NoviceBG/CellsNode")
    this.CellTemplate = UIUtils.FindChildGo(go, "NoviceBG/CellTemplate")

    this.titleLabel = UIUtils.FindChildComponent(go, "NoviceBG/titleLabel", UILabel)
    this.desLabel = UIUtils.FindChildComponent(go, "NoviceBG/desLabel", UILabel)

    this.OpenSprGO = UIUtils.FindChildGo(go, "NoviceBG/BlackBG/Open")
    this.CloseSprGO = UIUtils.FindChildGo(go, "NoviceBG/BlackBG/Close")
	this.EffectGameObject=UIUtils.FindChildGo(go, "NoviceBG/Effect")
	this.completedEffect = UIUtils.FindChildGo(go, "NoviceBG/Effect/Prb_Effect_Completed")
	this.completedP = this.completedEffect:GetComponentsInChildren(typeof(UnityEngine.ParticleSystem))
	this.completeEffect=UIUtils.FindChildGo(go, "NoviceBG/Effect/Prb_Effect_Complete")
	this.completeP=this.completeEffect:GetComponentsInChildren(typeof(UnityEngine.ParticleSystem))

    --定义事件
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_NOVICE_COLLECTION_CLICK, this.OnTargetClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_TAST_LIST_OPEN_CLOSE, this.OnShowHideClick)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.MESSAGE_ON_OPEN_PANEL, this.HideEffectOnOpenPanel)
end


local function HideEffect(tickCheck)
	
end

this.IsHasStart = false;
function M.Start()
	GuideController.showPanel=true
	GuideController:startCheck()
	
	this.IsHasStart = true;
	--print("zyc Start ********************************")
end

function M.Destroy()
	GuideController:endCheck()
	this.EffectGameObject =nil 
	this.completeEffect=nil
	this.completedEffect=nil
	this.NoviceBGGo=nil
	GuideController.showPanel=false
	
	--print("zyc Destroy ********************************")
	
end

function M.HideUi()
    this.NoviceBG.gameObject:SetActive(false)
end

function M.HideEffectOnOpenPanel()
	if this.EffectGameObject==nil then return end
	this.EffectGameObject:SetActive(false)
	--UnityClassUtils.LogUtils.Warn("zyc **************************************HideEffectOnOpenPanel")
end

local function HideEffect()
	if this.EffectGameObject==nil then return end
	coroutine.yield(WaitableUtils.WaitTime(2))
	this.EffectGameObject:SetActive(false)
end

function M.PlayQuestCompletedEffect()
	if this.EffectGameObject==nil then return end
	
	this.EffectGameObject:SetActive(true)
	this.completedEffect:SetActive(true)
	this.completeEffect:SetActive(false)
	for i = 1, this.completedP.Length do
		this.completedP[i - 1]:Stop()
        this.completedP[i - 1]:Play()
    end
	
end



function M.PlayQuestCompleteEffect()
	this.EffectGameObject=UIUtils.FindChildGo(this.transform.gameObject, "NoviceBG/Effect")
	if this.EffectGameObject ~=nil and this.completeEffect ~=nil then
		this.EffectGameObject.gameObject:SetActive(true)
		this.completeEffect:SetActive(true)
		for i = 1, this.completeP.Length do
			 if this.completeP[i - 1].isPlaying then
				return
			end
			this.completeP[i - 1]:Stop()
			this.completeP[i - 1]:Play()
		end
	end
	
	--CoroutineMgr.StartCoroutine(HideEffect)
end

function M.CheckItemIsEnough(guideData)
	if (guideData == nil) then
        return
    end
	if(not this.IsHasStart) then
		-- print("not has start")
		return
	end
	if this==nil then return end
	if this.EffectGameObject ==nil or  this.completeEffect ==nil then return end
	--print("zyc CheckItemIsEnough ********************************")
	if this.NoviceBGGo~=nil then
			local guideType = guideData.guideType
			if guideType~=2 then return end
			local bluePrintList = guideData.bluePrintList
			local size = bluePrintList.Count / 3
			local allfull=true
			for i=0,size-1 do
				if bluePrintList[i * 3 + 2]<bluePrintList[i * 3 + 1] then
					allfull=false
				end
			end
			if allfull==true then
				--播放之前先检测是不是已经在播放
				this.PlayQuestCompleteEffect()
			else
				if this.completeEffect~=nil then
					this.completeEffect:SetActive(false)
				end
			end
	end
end


function M.UpdateUi(guideData)

    if (guideData == nil) then
        return
    end

    this.NoviceBG.gameObject:SetActive(true)
    local guideConfig = GuideConfig.GetConfig(guideData.guideConfigId)

    this.titleLabel.text = LanguageString.GetLang(guideConfig.Title, guideData.owneNum, guideData.configNum)
	this.guideConfigId=guideConfig.Id
    this.guideType = guideData.guideType
    this.configId = guideData.configId
    this.configNum = guideData.configNum
	local GetDeerMeatGuideId = tonumber(UnityClassUtils.GameConfig.SneakGuide)
	if guideData.guideConfigId==GetDeerMeatGuideId then
		if guideData:ChceckIsComplete()==false then
			--通知潜行按钮动画 需要判断当前是不是前行状态
			MessageManager.SendMessage(EventConstants.FIRST_GET_DEER_MEAT, guideData)
		end
	end
	
	
    if (this.guideType == 1) then    --普通道具,比如草
        this.desLabel.gameObject:SetActive(true)
        this.CellsNode:SetActive(false)
        this.desLabel.text = LanguageString.GetLang(guideConfig.Desc)

        this.NoviceBG.height = this.desLabel.height + this.BG_DEFAULT_HEIGHT_FOR_LABEL

    elseif (this.guideType == 2) then --蓝图

        this.desLabel.gameObject:SetActive(false)
        if (not this.CellsNode.activeSelf) then
            this.CellsNode:SetActive(true)
        end

        local childCount = this.CellsNode.transform.childCount


        local bluePrintList = guideData.bluePrintList
        local size = bluePrintList.Count / 3
        for i=0,size-1 do
            local CellGO = nil
            if (i <= childCount -1) then
                --之前有，直接复用
                CellGO = this.CellsNode.transform:GetChild(i).gameObject
            else
                CellGO = NGUITools.AddChild(this.CellsNode, this.CellTemplate)
            end
            
            if (not CellGO.activeSelf) then
                CellGO:SetActive(true)
            end

            --pos
            local line = math.floor(i / this.ONE_LINE_CELL_COUNT)
            local index = i % this.ONE_LINE_CELL_COUNT

            local pos = Vector3.New(this.CELL_OFFSET_X + index * this.CELL_WIDTH, - line * this.CELL_HEIGHT, 0)
            CellGO.transform.localPosition = pos

            this.SetCell(CellGO, bluePrintList[i * 3 + 0], bluePrintList[i * 3 + 2], bluePrintList[i * 3 + 1])
        end

        if (size < childCount) then
            --需要把多余的隐藏
            for j=size,childCount-1 do
                local CellGO = this.CellsNode.transform:GetChild(j).gameObject
                if (CellGO.activeSelf) then
                    CellGO:SetActive(false)
                end
            end
        end

        local maxLine = math.ceil(size / this.ONE_LINE_CELL_COUNT)

        this.NoviceBG.height = maxLine * this.CELL_HEIGHT + this.BG_DEFAULT_HEIGHT_FOR_CELL
    elseif (this.guideType == 3 or this.guideType == 8 or this.guideType == 10) then
        this.desLabel.gameObject:SetActive(true)
        this.titleLabel.text = LanguageString.GetLang(guideConfig.Title,guideData.owneNum, guideData.configNum)
        this.desLabel.text = LanguageString.GetLang(guideConfig.Desc)
        this.CellsNode:SetActive(false)
	elseif (this.guideType == 4 or this.guideType==5 ) then
		this.desLabel.gameObject:SetActive(true)
        this.CellsNode:SetActive(false)
        this.desLabel.text = LanguageString.GetLang(guideConfig.Desc)
        this.NoviceBG.height = this.desLabel.height + this.BG_DEFAULT_HEIGHT_FOR_LABEL
    elseif (this.guideType == 11 or this.guideType == 12) then --地图和采集任务类型
        this.desLabel.gameObject:SetActive(true)
        this.CellsNode:SetActive(false)
        this.desLabel.text = LanguageString.GetLang(guideConfig.Desc)
        this.NoviceBG.height = this.desLabel.height + this.BG_DEFAULT_HEIGHT_FOR_LABEL
    end
end

function M.SetCell(go, itemId, owneNum, configNum)
    
    local PropSpr = UIUtils.FindChildComponent(go, "Prop", UISprite)
    local PropLbl = UIUtils.FindChildComponent(go, "NumberLabel", UILabel)

    local itemConfig = ItemConfig.GetConfig(itemId)

    UnityClassUtils.SetSprite(PropSpr, itemConfig.Id)
    PropLbl.text = owneNum.."/"..configNum
    if (owneNum >= configNum) then
        PropLbl.color = Color.New(120/255, 243/255, 133/255)
    else
        PropLbl.color = Color.New(221/255, 82/255, 82/255)
    end

end

function M.OnTargetClick(msg)
    -- UnityClassUtils.LogUtils.Debug("-----panel OnTargetClick ")
    if (this.isTweening) then
        return
    end
    --防止引导中点开
    if TutorialSystem.Instance.TutorialLogic == nil then
		PanelManager.CheckShow(PanelId.NPC_TASKPANEL, {this.guideConfigId})
		--[[
        if this.guideType == 2 then --蓝图
            local itemConfig = ItemConfig.GetConfig(this.configId)
            GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
            PanelManager.CheckShow(PanelId.BLUEPRINT, itemConfig.BluePrintId)
        elseif this.guideType == 3 then --家里摆放单个物品
            if(Utils.CheckInHomeRaid(LuaDataMgr.gameDataMgr.CurrentRaidId)) then
                local hasItem = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(this.configId, this.configNum)    
                if hasItem then
                    BuildModeMgr:Enter(this.configId) 
                else
                    local itemConfig = ItemConfig.GetConfig(this.configId)
                    if(itemConfig ~= nil) then
                        GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
                        PanelManager.CheckShow(PanelId.BLUEPRINT, itemConfig.BluePrintId)
                    end
                end
            else -- 提示 需要在家做这个摆放任务
                local tempBillBoardMsg = UnityClassUtils.LanguageString.GetLang("1001671")
                UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(tempBillBoardMsg)            
            end 
        end
		--]]
		
		
    end
end

function M.OnShowHideClick(msg)
    -- UnityClassUtils.LogUtils.Debug("-----panel OnShowHideClick ")
    if (this.isTweening or this.tweenPosition == nil) then
        return
    end
    this.isTweening = true

    local playForward = this.CloseSprGO.activeSelf  --true->close
    this.tweenPosition:Play(playForward)
end

function M.OnSendMessage(go)
    --tween end callback
    -- UnityClassUtils.LogUtils.Debug("-----panel task OnSendMessage ")
    this.isTweening = false
    if (this.CloseSprGO.activeSelf) then
        this.CloseSprGO:SetActive(false)
        this.OpenSprGO:SetActive(true)
    else
        this.CloseSprGO:SetActive(true)
        this.OpenSprGO:SetActive(false)
    end

end

return NoviceCollectionPanel
