local UIUtils = require("ZG3/Utils/UIUtils")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local json = require("cjson/json")
local TutorialSystem = ZG3.Tutorial.TutorialSystem
local GuideController = ZG3.Controller.GuideController.Instance
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local MessageManager = require("ZG3/Manager/MessageManager")
local GuideConfig = LTConfig.GuideConfig
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized
local yield = coroutine.yield
local UIWorkBenchPanel = 
{
    DOUBLE_CLICK_LIMIT_TIME = 0.3,
    doubleClickTime = 0.3,
    WORK_BENCH_TIMER_KEY = "WB",
    NEW_WORK_BENCH_FUEL_TIMER_KEY = "WB_Fuel",
    STRIP_DEFAULT_SPRITE_NAME = "Working_Bg_Way"
}
local M = UIWorkBenchPanel
local this = UIWorkBenchPanel

function M.Awake(go)
--Button
    this.obj = go
    --this.Returnbutton = UIUtils.FindChildComponent(go, "interfacetop/Returnbutton", UIButton)
    this.UseButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton", UISprite)
    this.UseButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton/UseLabel", UILabel)
    this.SplitButtonSprite = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton", UISprite)
    this.SplitButtonLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/SplitButton/SplitLabel", UILabel)
    --this.DestroyButton = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/DeleteButton", UIButton)

	this.resourceGo=go.transform:Find("RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG1/BGlight").gameObject
	this.fireGo=go.transform:Find("RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG2/BGlight").gameObject
	this.GuidePanel=go.transform:Find("GuidePanel").gameObject
	this.GuideSpriteGo=go.transform:Find("GuidePanel/GuideSprite").gameObject


--RoleStatus
    this.HungryvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HungryBG/HungryvalueLabel", UILabel)
    this.ThirstyvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/ThirstyBG/ThirstyvalueLabel", UILabel)
    this.HpvalueLabel = UIUtils.FindChildComponent(go, "BagUiAll/RoleStatus/HpBG/HpvalueLabel", UILabel)

--load
    --this.LoadLabel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/WeighticonBG/WeightLabel1", UILabel)
    --this.LoadSlider = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/WeighticonBG/WeightBG", UISlider)

--UseLabel
    this.UseLabel = UIUtils.FindChildComponent(go, "BagUiAll/bagButton/UseButton/UseLabel", UILabel)
    this.MoneyLabel = UIUtils.FindChildComponent(go, "interfacetop/ZGoldBG/Label", UILabel)

--WorkBenchDesc
    this.WorkBenchLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/WorkBenchBG/WorkBenchLabel", UILabel)
    this.TitleDescLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/WorkBenchBG/WorkLabel", UILabel)

    this.FormulaLeftTimeLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/Product/LeftTimeLabel", UILabel)
    this.TargetProductNumLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/Product/TargetProductNumLabel", UILabel)

    this.SkipOneConsumeObj = UIUtils.FindChildGo(go, "RightSynthesizedTable/SkipButton")
    this.SkipOneConsumeLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/SkipButton/skipLabel", UILabel)
	this.SkipOneConsumeSprite=UIUtils.FindChildComponent(go, "RightSynthesizedTable/SkipButton/Sprite", UISprite)
	
    this.SkipAllConsumeObj = UIUtils.FindChildGo(go, "RightSynthesizedTable/SkipAllButton")
    this.SkipAllConsumeLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/SkipAllButton/SkipallLabel", UILabel)
--CellProperty
    this.dragItemIcon = UIUtils.FindChildComponent(go, "InfoPanel/DragItemIcon", UISprite)

    this.cellParent = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player/Table", UIGrid)
    this.cellPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", UIPanel)
    this.cellScrollView = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", UIScrollView)
    this.cellSpringPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/PocketBG/Player", SpringPanel)

    this.bagParent = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player/Table", UIGrid)
    this.bagPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", UIPanel)
    this.bagScrollView = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", UIScrollView)
    this.bagSpringPanel = UIUtils.FindChildComponent(go, "BagUiAll/PocketsPanel/BackpackBG/Player", SpringPanel)

    this.cellCount = 0
    this.CellObj = {}
    this.CellBG = {}
    this.CellEndurance = {}
    this.CellIcon = {}
    this.CellLabel = {}
    this.CellSelectOuter = {}
    this.CellItemCD = {}
    this.CellFuelMark = {}
    this.BGlightAni={}
    this.resourceId=0
	this.fireId=0

--WorkBenchMaterial     数据在OnShow里面初始化
	this.OneMaterialObj = UIUtils.FindChildGo(go, "RightSynthesizedTable/CompositeInterfaceBG/OneMaterialObj")
	this.OneMaterialGo=UIUtils.FindChildGo(go, "RightSynthesizedTable/CompositeInterfaceBG/OneMaterialObj/MaterialBG")
	this.MaterialCellIcon = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/OneMaterialObj/MaterialBG/cell", UISprite)
	this.MaterialNumLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/OneMaterialObj/MaterialBG/NumberLabel", UILabel)

	this.TwoMaterialObj = UIUtils.FindChildGo(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj")
	this.FirstMaterialCellIcon = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG1/cell", UISprite)
	this.FirstMaterialNumLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG1/NumberLabel", UILabel)
	this.SecondMaterialCellIcon = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG2/cell", UISprite)
	this.SecondMaterialNumLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG2/NumberLabel", UILabel)

	this.TwoMaterial1Go=UIUtils.FindChildGo(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG1")
	this.TwoMaterial2Go=UIUtils.FindChildGo(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG2")


    this.FourMaterialObj = UIUtils.FindChildGo(go, "RightSynthesizedTable/CompositeInterfaceBG/FourMaterialObj")
    this.FourMaterialCellIconMap = {}
    this.FourMaterialCellNumLblMap = {}
    for i = 1, 5 do
        this.FourMaterialCellIconMap[i] = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/FourMaterialObj/MaterialBG_" .. i .. "/cell", UISprite)
        this.FourMaterialCellNumLblMap[i] = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/FourMaterialObj/MaterialBG_" .. i .. "/NumberLabel", UILabel)
    end
	this.tweenposition = UIUtils.FindChildGo(go, "GuidePanel/GuideSprite"):GetComponents(typeof(TweenPosition))
	this.tweenscale = UIUtils.FindChildGo(go, "GuidePanel/GuideSprite"):GetComponent(typeof(TweenScale))
	
    this.ProductPart = UIUtils.FindChildGo(go, "RightSynthesizedTable/CompositeInterfaceBG/Product")

	this.ProductCellIcon = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/Product/ProductBG/cell", UISprite)
	this.ProductNumLabel = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/Product/ProductBG/NumberLabel", UILabel)
	this.ProductProgressBar = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/Product/ProductProgressBarBG", UIProgressBar)

    this.ProductPreviewIcon = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/Product/ProductBG/PreviewIcon", UISprite)

    this.TwoMaterialItemCDSprite = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG2/ItemCD", UISprite)
    this.FourMaterialItemCDSprite = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/FourMaterialObj/MaterialBG_2/ItemCD", UISprite)

    this.TwoMaterialFuelIcon = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/TwoMaterialObj/MaterialBG2/cell/Iconfuel", UISprite)
    this.FourMaterialFuelIcon = UIUtils.FindChildComponent(go, "RightSynthesizedTable/CompositeInterfaceBG/FourMaterialObj/MaterialBG_2/cell/Iconfuel", UISprite)
    --需要读表来判定One和Two。这里先写Tow的
    this.WorkBenchCellIcon = {}
    this.WorkBenchCellLabel = {}

--formula
    this.formulaCellParent = UIUtils.FindChildComponent(go, "RightSynthesizedTable/FormulaCellPanel/SyntheticRequirementBG/Grid", UIGrid)
    -- 1
    this.formulaObj = UIUtils.FindChildGo(go, "InfoPanel/EjectBG")
    this.formulaTitle = UIUtils.FindChildComponent(this.formulaObj, "EjectTopBG/PropLabel", UILabel)

    this.formulaMaterialIcon = UIUtils.FindChildComponent(this.formulaObj, "DemandGrid/Prop", UISprite)
    this.formulaMaterialNum = UIUtils.FindChildComponent(this.formulaObj, "DemandGrid/DemandQuantityBG/Number", UILabel)
--    this.formulaSupportIcon = UIUtils.FindChildComponent(this.formulaObj, "DemandGrid/FireIcon", UISprite)
    this.formulaStripIcon = UIUtils.FindChildComponent(this.formulaObj, "Strip/Strip5", UISprite)

    this.formulaProductIcon = UIUtils.FindChildComponent(this.formulaObj, "ProduceGrid/Prop", UISprite)
    this.formulaProductNum = UIUtils.FindChildComponent(this.formulaObj, "ProduceGrid/DemandQuantityBG/Number", UILabel)
    -- 4
    this.fourFormulaObj = UIUtils.FindChildGo(go, "InfoPanel/FourEjectBG")
    this.fourFormulaTitle = UIUtils.FindChildComponent(this.fourFormulaObj, "EjectTopBG/PropLabel", UILabel)

    this.fourFormulaMaterialIconMap = {}
    this.fourFormulaMaterialNumMap = {}
--    this.fourFormulaSupportIconMap = {}
    for i = 1, 4 do
        this.fourFormulaMaterialIconMap[i] = UIUtils.FindChildComponent(this.fourFormulaObj, "Four/Grid/DemandGrid_" .. i .. "/Prop", UISprite)
        this.fourFormulaMaterialNumMap[i] = UIUtils.FindChildComponent(this.fourFormulaObj, "Four/Grid/DemandGrid_" .. i .. "/DemandQuantityBG/Number", UILabel)
--        this.fourFormulaSupportIconMap[i] = UIUtils.FindChildComponent(this.fourFormulaObj, "Four/Grid/DemandGrid_" .. i .. "/FireIcon", UISprite)
    end
    this.fourFormulaStripIcon = UIUtils.FindChildComponent(this.fourFormulaObj, "Strip/Strip5", UISprite)

    this.fourFormulaProductIcon = UIUtils.FindChildComponent(this.fourFormulaObj, "ProduceGrid/Prop", UISprite)
    this.fourFormulaProductNum = UIUtils.FindChildComponent(this.fourFormulaObj, "ProduceGrid/DemandQuantityBG/Number", UILabel)
    --配方表数据
    this.formulaTable = {}
    this.formulaCellCount = 0
    this.formulaCellObj = {}
    this.formulaCellIcon = {}
end

function M.Initialize()
end


local function StartMoveFirst(params)
	yield(WaitableUtils.WaitTime(0.6))
	--找到对应的cell的位置
	local itemId=params[1]
	for i=1,UIItemOperationUtils.cellDatas.Count do
		if UIItemOperationUtils.cellDatas[i-1].m_ItemID==itemId then
			local bgSprite=this.CellBG[i]
			local worldpos=bgSprite.transform:TransformPoint(bgSprite.transform.localPosition)
			local localPos=this.GuidePanel.transform:InverseTransformPoint(worldpos)
			this.GuideSpriteGo:SetActive(true)
			this.GuideSpriteGo.transform.localPosition=Vector3.New(localPos.x,localPos.y,1)
			local endPos=nil
			if this.workBenchType == 1 then
				local worldpos=this.OneMaterialGo.transform:TransformPoint(this.OneMaterialGo.transform.localPosition)
				endPos=this.GuidePanel.transform:InverseTransformPoint(worldpos)
			elseif this.workBenchType == 2 or this.workBenchType == 3 then
				local worldpos=this.FirstMaterialCellIcon.gameObject.transform:TransformPoint(this.FirstMaterialCellIcon.gameObject.transform.localPosition)
				endPos=this.GuidePanel.transform:InverseTransformPoint(worldpos)
			end
			if endPos~=nil then
				local TweenPosition1=nil
				for k=1,this.tweenposition.Length do
					if this.tweenposition[k-1].tweenGroup==1 then
						TweenPosition1=this.tweenposition[k-1]
					else	
						this.tweenposition[k-1].enabled=false
					end
				end
				if TweenPosition1~=nil then
					TweenPosition1.from=Vector3.New(localPos.x,localPos.y,1)
					TweenPosition1.to=Vector3.New(endPos.x,endPos.y,1)
					this.tweenscale.enabled=false
					TweenPosition1:ResetToBeginning()
					TweenPosition1:PlayForward()
					this.startFirstGuide=true
				end
			end
			break
		end
	end
end


local function StartMoveSecond(params)
	local itemId=params[1]
	for i=1,UIItemOperationUtils.cellDatas.Count do
		if UIItemOperationUtils.cellDatas[i-1].m_ItemID==itemId then
			local bgSprite=this.CellBG[i]
			local worldpos=bgSprite.transform:TransformPoint(bgSprite.transform.localPosition)
			local localPos=this.GuidePanel.transform:InverseTransformPoint(worldpos)
			this.GuideSpriteGo:SetActive(true)
			this.GuideSpriteGo.transform.localPosition=Vector3.New(localPos.x,localPos.y,1)
			local worldpos=this.SecondMaterialCellIcon.gameObject.transform:TransformPoint(this.SecondMaterialCellIcon.gameObject.transform.localPosition)
			local endPos=this.GuidePanel.transform:InverseTransformPoint(worldpos)
			if endPos~=nil then
				local TweenPosition1=nil
				for k=1,this.tweenposition.Length do
					if this.tweenposition[k-1].tweenGroup==2 then
						TweenPosition1=this.tweenposition[k-1]
					else	
						this.tweenposition[k-1].enabled=false
					end
				end
				if TweenPosition1~=nil then
					TweenPosition1.from=Vector3.New(localPos.x,localPos.y,1)
					TweenPosition1.to=Vector3.New(endPos.x,endPos.y,1)
					this.tweenscale.enabled=false
					TweenPosition1:ResetToBeginning()
					TweenPosition1:PlayForward()
					this.startSecondGuide=true
				end
			end
			break
		end
	end
end

--msg.data = furniture
function M.OnShow(msg)
    this.resourceId =0 
    this.fireId =0
	this.ShowTaskItemState()
    this.PlayerHero = UnityClassUtils.HeroMgr.Instance:GetHero(ConfigIdConstants.Config_Current_HeroId)
    UnityClassUtils.LogUtils.Debug("furnitureID : "..msg.data)
    this.furnitureID = msg.data
    this.furnitureData = UnityClassUtils.FurnitureMgr.Instance:GetUserFurnitureByID(this.furnitureID)
    this.furnitureItemConfig = UnityClassUtils.ItemConfig.GetConfig(this.furnitureData.itemId)
    this.furnitureConfig = UnityClassUtils.FurnitureConfig.GetConfig(this.furnitureItemConfig.RelatedId)
    if nil == this.furnitureData then
        UnityClassUtils.LogUtils.Debug("[UIWorkBenchPanel] error, nil data")
        return
    end

    if this.furnitureConfig ~= nil and this.furnitureConfig.OpAudio ~= nil and this.furnitureConfig.OpAudio ~= "" then
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio(this.furnitureConfig.OpAudio)
    end

    this.WorkBenchLabel.text = UnityClassUtils.LanguageString.GetLang(this.furnitureItemConfig.Name)
    this.TitleDescLabel.text = UnityClassUtils.LanguageString.GetLang(this.furnitureConfig.Desc)
    --lua里面没有继承诶。只能每个里面都写了？
    --this.isStartTouch = false   --用于判定是否开始点击物品
    --this.isStartMove = false    --用于判断鼠标是否开始移动
    --this.isDragOrMove = true    --用于判断拖拽物品还是滑动面板,true为drag,false为move
    this.commonJudgeTable = {false, false, true}
    this.IsBagCell = false
    --0:none 1:旧版一个 2:旧版两个（已废弃！！！） 3:新版一种配方材料 4:新版四种配方材料
    this.workBenchType = 0

    this.formulaObj:SetActive(false)
    this.fourFormulaObj:SetActive(false)
    
    this.InitFormulaData()
    this.UpdateRoleStatus()
    this.InitProductCell()

    this.ResetBagCell()
    --this.RecoverBagCellPosition()
    this.ResetFormulaCell()
    this.ResetProductCell()

    this.OnGoldUpdate()
    
    this.EasyTouchStartListener = UnityClassUtils.LuaUtils.ListenTouchStart(this.HandleTouchStart)
    this.EasyTouchUpListener = UnityClassUtils.LuaUtils.ListenTouchUp(this.HandleTouchUp)

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_CLOSE, this.OnCloseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_USE, this.OnUseButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_SPLIT, this.OnSplitButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_DESTROY, this.OnDestroyButtonClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_DISP_FORMULA, this.OnFormulaItemClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_HIDE_FORMULA, this.OnFormulaCloseClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_SKIP_ONE, this.OnSkipOneConsumeClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_SKIP_ALL, this.OnSkipAllConsumeClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_FORMULA_MATERIAL, this.ShowMaterialTips)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WORKBENCH_FORMULA_PRODUCT, this.ShowProductTips)
    
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)

    --可能出现的问题：用多个不同组件脚本但是会添加相同事件？？？@继宁出现过的问题
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_RESET_WORKBENCH_CELL, this.ResetProductCell)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_WORKBENCH_PRODUCTION_BAR, this.UpdatePerformance)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_WORKBENCH_FUEL_UPDATE, this.UpdateFuelItemCD)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_WORKBENCH_SPLIT, this.SplitItemCallback)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_WORKBENCH_PREVIEW_PRODUCT, this.PreviewProduct)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_CLOSE_WORKBENCH_PANEL, this.OnCloseMessage)

    if this.currentCellID ~= nil and this.currentCellID >= 0 then
        this.CellSelectOuter[this.currentCellID]:SetActive(false)
    end

    --策划说要进去选中第一个的喽
    this.featureCellID = -1
    this.doubleClickTime = this.DOUBLE_CLICK_LIMIT_TIME
    
    this.InitPerformance()
    this.InitFuelItemCD()
    UnityClassUtils.FurnitureMgr.Instance:OnOpenFurniture(this.furnitureID)

    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
	this.showGuideAll=false
	--[[
	--是否需要引导动画
	this.startFirstGuide=false
	this.startSecondGuide=false
	this.GuideFuelId=nil
	this.GuideResId=nil
	this.GuideResNeedCount=nil
	this.IsForceGuide=this.furnitureConfig.IsForceGuide
	if this.IsForceGuide==1 then
		if this.furnitureConfig.Formula~=nil and #this.furnitureConfig.Formula>0 then
			local firstId=tonumber(this.furnitureConfig.Formula[1])			
			local firstTimeFree=false
			local jsonIds=this.furnitureData.speedFormulaIds
			if jsonIds ~=nil and jsonIds~="" then
				local alluse = json.decode(jsonIds, 1)
				for k=1,#alluse do
					if tonumber(alluse[k])==firstId then
						firstTimeFree=true
						break
					end
				end
			
			end
			local tempFFData = UnityClassUtils.FurnitureFormulaConfig.GetConfig(firstId)
			if firstTimeFree==false and tempFFData.IsFreeFirstTime==1 then
				--这个配方是可以免费加速的
				--那么它是两个还是一个
				local isTwoCell=false
				local fuelId=nil
				local resNeedCount=0
				local resId=nil
				local haveEnough=false
				if tempFFData~=nil and tempFFData.FuelItemId~=nil and #tempFFData.FuelItemId>0 then
					isTwoCell=true
					fuelId=tonumber(tempFFData.FuelItemId[1])
					this.GuideFuelId=fuelId
					resNeedCount=tempFFData.Num
					resId=tempFFData.Raw
					this.GuideResId=resId
					this.GuideResNeedCount=resNeedCount
					local havefuel=UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(fuelId, 1)
					local haveres=UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(resId, resNeedCount)
					haveEnough=havefuel and haveres
				else
					isTwoCell=false
					resNeedCount=tempFFData.Num
					resId=tempFFData.Raw
					local haveres=UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(resId, resNeedCount)
					haveEnough=haveres
					this.GuideResId=resId
					this.GuideResNeedCount=resNeedCount
				end
				
				if haveEnough==true then
					local starGuide=false
					--检查他有没有原料和燃料
					if this.workBenchType == 1  then
						local item1Tab=UnityClassUtils.StrSplit(this.furnitureData.inItem1, ",")
						local outItemTab=UnityClassUtils.StrSplit(this.furnitureData.outItem, ",")
						if #item1Tab==0 and #outItemTab==0 then
							starGuide=true
						end
					elseif this.workBenchType == 2 or this.workBenchType == 3 then
						local item1Tab=UnityClassUtils.StrSplit(this.furnitureData.inItem1, ",")
						local item2Tab=UnityClassUtils.StrSplit(this.furnitureData.inItem2, ",")
						local outItemTab=UnityClassUtils.StrSplit(this.furnitureData.outItem, ",")
						if #item1Tab==0 and #item2Tab==0 and #outItemTab==0 then
							starGuide=true
						end
					end
					if starGuide==true then
						--开始新手引导
						--获得resId所在的位置,他们搞了携程加载，所以我要延迟点时间
						CoroutineMgr.StartCoroutine(StartMoveFirst, {resId})
					end
				end
				
				
			end
		end
	end
	--]]
end

function M.Start()
    
end

local function UnReigsterEvents()
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_CLOSE, this.OnCloseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_USE, this.OnUseButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_SPLIT, this.OnSplitButtonClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_DESTROY, this.OnDestroyButtonClick)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_DISP_FORMULA, this.OnFormulaItemClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_HIDE_FORMULA, this.OnFormulaCloseClick)

    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_SKIP_ONE, this.OnSkipOneConsumeClick)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_SKIP_ALL, this.OnSkipAllConsumeClick)
    
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_FORMULA_MATERIAL, this.ShowMaterialTips)
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_WORKBENCH_FORMULA_PRODUCT, this.ShowProductTips)
    
    MessageManager.RemoveButtonMessageListener(EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RESET_COMMON_BAG_CELL, this.ResetBagCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_RESET_WORKBENCH_CELL, this.ResetProductCell)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_START, this.OnStartCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_IN_AFTER, this.OnRefreshCD)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CD_ITEM_FINISH_AFTER, this.OnFinishCD)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_WORKBENCH_PRODUCTION_BAR, this.UpdatePerformance)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_WORKBENCH_FUEL_UPDATE, this.UpdateFuelItemCD)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_WORKBENCH_SPLIT, this.SplitItemCallback)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_DELETE_ITEM, this.DeleteItemCallback)

    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_WORKBENCH_PREVIEW_PRODUCT, this.PreviewProduct)
    MessageManager.RemoveMessageListener(EventConstants.MESSAGE_CLOSE_WORKBENCH_PANEL, this.OnCloseMessage)

    if this.EasyTouchStartListener ~= nil then
        UnityClassUtils.LuaUtils.RemoveTouchStartListener(this.EasyTouchStartListener)
        this.EasyTouchStartListener = nil
    end
    if this.EasyTouchUpListener ~= nil then
        UnityClassUtils.LuaUtils.RemoveTouchUpListener(this.EasyTouchUpListener)
        this.EasyTouchUpListener = nil
    end
end

function M.Update()
    if this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
        this.doubleClickTime = this.doubleClickTime + Time.deltaTime
    else
        if this.isClickShowTips then
            this.isClickShowTips = false
            if this.IsBagCell and UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
                PanelManager.CheckShow(PanelId.TIPS, {UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID ,
                    this.currentSelectCell.parent.position, this.CellIcon[this.currentCellID].width, this.CellIcon[this.currentCellID].height})
            end
        end
    end

    if this.commonJudgeTable[1] and (this.isPointerOnPanel or this.featureCellID ~= nil or this.featureCellID ~= -1) then
        if not this.commonJudgeTable[2] then
            --[[
            if this.deltaTime < UIItemOperationUtils.dispTipTime then 
                this.deltaTime = this.deltaTime + Time.deltaTime
                if this.deltaTime >= UIItemOperationUtils.dispTipTime then
                    if this.IsBagCell then
                        if this.featureSelectCell ~= this.currentSelectCell then
                            this.FeatureReplaceCurrentCell()
                            PanelManager.CheckShow(PanelId.TIPS, {UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID ,
                                this.currentSelectCell.parent.position, this.CellIcon[this.currentCellID].width, this.CellIcon[this.currentCellID].height})
                        end
                    end
                end
            end
            ]]
            if this.featureSelectCell == nil or this.featureCellID == nil then
                this.commonJudgeTable[2] = true
                this.commonJudgeTable[3] = false
            else
                if Vector3.Distance(this.startPos, UIItemOperationUtils.GetTouchPosition(this.finger)) > UIItemOperationUtils.minDistance then
                    this.commonJudgeTable[2], this.commonJudgeTable[3] = UIItemOperationUtils.JudgeDragOrMove(this.featureSelectCell, this.finger)
                    --[[
                    if this.deltaTime >= UIItemOperationUtils.dispTipTime then
                        this.deltaTime = 0
                        PanelManager.Close(PanelId.TIPS, nil)
                    end
                    ]]
                end
                if not this.IsBagCell then
                    this.commonJudgeTable[2] = true
                    UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drag")
                    this.commonJudgeTable[3] = true
                    --先不管吧，反正workbench里面没有装备没有建筑
                    --UnityClassUtils.SetSprite(this.dragItemIcon, this.[this.currentCellID - 1].m_ItemID)
                    this.dragItemIcon.spriteName = this.WorkBenchCellIcon[this.currentCellID].spriteName
                    local cellAboveIcon = UIUtils.FindChildComponent(this.dragItemIcon.gameObject, "AboveIcon", UISprite)
                    if nil ~= cellAboveIcon and cellAboveIcon.gameObject.activeSelf then
                        cellAboveIcon.gameObject:SetActive(false)
                    end
                    this.dragItemIcon.width = UIItemOperationUtils.COMMON_ICON_SIZE
                    this.dragItemIcon.height = UIItemOperationUtils.COMMON_ICON_SIZE
                else
                    if this.commonJudgeTable[3] then
                        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drag")
                        if this.featureSelectCell ~= this.currentSelectCell then
                            this.FeatureReplaceCurrentCell()
                        end
                        UIItemOperationUtils.InitDragCellInfo(this.dragItemIcon, UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1])
                    end
                end
            end
        end
        if this.commonJudgeTable[2] then
            if this.cellSpringPanel.enabled then
                this.cellSpringPanel.enabled = false
            end
            --move
            if not this.commonJudgeTable[3] then
                if this.isPointerOnPanel then
                    --UIItemOperationUtils.UpdatePanelMove(this.startPos, this.startPanelPos, this.startPanelOffest, this.cellPanel, this.finger)
                    --this.cellScrollView:UpdateScrollbars(true)
                end
            else --drag
                if nil ~= this.currentSelectCell then
                    if this.IsBagCell then
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.CellIcon[this.currentCellID], this.CellLabel[this.currentCellID], this.finger)
                    else
                        UIItemOperationUtils.UpdateCellDrag(this.dragItemIcon, this.WorkBenchCellIcon[this.currentCellID], this.WorkBenchCellLabel[this.currentCellID], this.finger)
                    end
                end
            end
        end
    end
end

function M.OnClose()
    UnReigsterEvents()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.OnDestroy()
    if this.easyTouchStartListener then
        UnityClassUtils.LuaUtils.RemoveTouchStartListener(this.easyTouchStartListener)
        this.easyTouchStartListener = nil
    end
    if this.EasyTouchUpListener then
        UnityClassUtils.LuaUtils.RemoveTouchUpListener(this.EasyTouchUpListener)
        this.EasyTouchUpListener = nil
    end
end

function M.FeatureReplaceCurrentCell()
    if this.featureCellID < 0 then
        return 
    end
    if this.IsBagCell then 
        if this.featureCellID > UIItemOperationUtils.cellDatas.Count then
            return
        end
    end

    if this.currentCellID ~= nil and this.currentCellID ~= -1 then
        if #this.CellSelectOuter >= this.currentCellID and this.CellSelectOuter[this.currentCellID].activeSelf then
            this.CellSelectOuter[this.currentCellID]:SetActive(false)
        end
    end

    if this.IsBagCell then
        this.currentCellID = this.featureCellID

        this.currentSelectCell = this.CellIcon[this.featureCellID].transform
        this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        this.JudgeCellItemSplittable()

        this.currentSelectCellParent = this.currentSelectCell.parent

        this.CellSelectOuter[this.currentCellID]:SetActive(true)
    else
        this.currentCellID = this.featureCellID

        this.currentSelectCell = this.WorkBenchCellIcon[this.featureCellID].transform

        this.UseButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.UseButtonLabel.color = UnityClassUtils.ColorGray
        this.SplitButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.SplitButtonLabel.color = UnityClassUtils.ColorGray
        this.JudgeCellItemSplittable()

        this.currentSelectCellParent = this.currentSelectCell.parent
    end
end

function M.JudgeCellItemUseable(itemID, itemCategry, itemType)
    if (itemCategry == 1 and itemType == 2 
            and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(itemID) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(itemID) == 0)
            and (not UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:ContainsKey(0) or UnityClassUtils.PlayerItemMgr.Instance.ItemCDMap:get_Item(0) == 0))
        or (itemCategry == 2)
        or ((itemCategry == 3 or itemCategry == 4) and UnityClassUtils.GameDataMgr.Instance.CurrentRaidId == UnityClassUtils.RaidConfig.Home) 
        or (itemCategry == 6)
        then
        this.currentCellUseable = true
    else
        this.currentCellUseable = false
    end
    --判断和表现，不需要分开的吧
    if this.currentCellUseable then
        this.UseButtonSprite.spriteName = UnityClassUtils.ButtonBlueBgName
        this.UseButtonLabel.color = UnityClassUtils.ColorWhite
    else
        this.UseButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.UseButtonLabel.color = UnityClassUtils.ColorGray
    end
end

function M.JudgeCellItemSplittable()
    this.currentCellSplittable = true
    local tempCellData
    local itemCategry
    local itemType
    local itemCount

    local tempCellID

    if this.IsBagCell then
        tempCellData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
        if nil == tempCellData then
            this.currentCellSplittable = false
        else
            itemCategry = tempCellData.m_ItemCategry
            itemType = tempCellData.m_ItemType
            itemCount = tempCellData.m_ItemCount
        end
    else
        this.currentCellSplittable = false
--        tempCellID = -1
--        itemCount = 0
--        if this.workBenchType == 1 then
--            if this.currentCellID == 1 then
--                tempCellID = this.furnitureData.m_FirstItemID
--                itemCount = this.furnitureData.m_FirstItemCount
--            elseif this.currentCellID == 2 then
--                tempCellID = this.furnitureData.m_ProductItemID
--                itemCount = this.furnitureData.m_ProductItemCount
--            end
--        elseif this.workBenchType == 2 or this.workBenchType == 3 then
--            if this.currentCellID == 1 then
--                tempCellID = this.furnitureData.m_FirstItemID
--                itemCount = this.furnitureData.m_FirstItemCount
--            elseif this.currentCellID == 2 then
--                tempCellID = this.furnitureData.m_SecondItemID
--                itemCount = this.furnitureData.m_SecondItemCount
--            elseif this.currentCellID == 3 then
--                tempCellID = this.furnitureData.m_ProductItemID
--                itemCount = this.furnitureData.m_ProductItemCount
--            end
--        elseif this.workBenchType == 4 then
--            if this.currentCellID == 1 then
--                tempCellID = this.furnitureData.m_FirstItemID
--                itemCount = this.furnitureData.m_FirstItemCount
--            elseif this.currentCellID == 2 then
--                tempCellID = this.furnitureData.m_SecondItemID
--                itemCount = this.furnitureData.m_SecondItemCount
--            elseif this.currentCellID == 3 then
--                tempCellID = this.furnitureData.m_ThirdItemID
--                itemCount = this.furnitureData.m_ThirdItemCount
--            elseif this.currentCellID == 4 then
--                tempCellID = this.furnitureData.m_FourthItemID
--                itemCount = this.furnitureData.m_FourthItemCount
--            elseif this.currentCellID == 5 then
--                tempCellID = this.furnitureData.m_FifthItemID
--                itemCount = this.furnitureData.m_FifthItemCount
--            elseif this.currentCellID == 6 then
--                tempCellID = this.furnitureData.m_ProductItemID
--                itemCount = this.furnitureData.m_ProductItemCount
--            end
--        end

--        if tempCellID == -1 or itemCount <= 0 then
--            this.currentCellSplittable = false
--        else
--            UnityClassUtils.LogUtils.Debug(tempCellID)
--            tempCellData = UnityClassUtils.ItemConfig.GetConfig(tempCellID)
--            itemCategry = tempCellData.Categry
--            itemType = tempCellData.Type
--        end
    end

--把自己(this.currentCellSplittable)当判断条件，好偷懒。不过无所谓啦
--之前还有个not，所以还写错条件了。咱去死一死吧
    if this.currentCellSplittable then
        if itemCount == 1 or tempCellData.m_ItemCategry == 2 then
            this.currentCellSplittable = false
        end
        --剩下的再说

    end

    --判断和表现，不需要分开的吧
    if this.currentCellSplittable then
        this.SplitButtonSprite.spriteName = UnityClassUtils.ButtonBlueBgName
        this.SplitButtonLabel.color = UnityClassUtils.ColorWhite
    else
        this.SplitButtonSprite.spriteName = UnityClassUtils.ButtonGrayBgName
        this.SplitButtonLabel.color = UnityClassUtils.ColorGray
    end
end

function M.HandleTouchStart(gesture)
    if nil ~= this.finger then
        return
    end
    --this.deltaTime = 0  --放哪里都无所谓啦，反正就赋个值。突然意识到，好像也不能太随便

    --假装工作台没有选中框
    this.startPanelPos = this.cellPanel.transform.localPosition 
    this.startPanelOffest = this.cellPanel.clipOffset

    this.commonJudgeTable, this.startPos = UIItemOperationUtils.HandleTouchStart(gesture)

    this.isPointerOnPanel = UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.startPos)
    if this.isPointerOnPanel then
        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1] 
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.CellIcon)
        this.IsBagCell = true
    else
        this.featureSelectCell, this.featureSelectCellParent, this.featureCellID,this.commonJudgeTable[1] 
            = UIItemOperationUtils.SetCurrentSelectCell(this.startPos, this.WorkBenchCellIcon)
        this.IsBagCell = false
        if nil ~= this.featureSelectCell then
            this.FeatureReplaceCurrentCell()
        end
    end

    if this.featureSelectCell ~= nil then
        this.finger = gesture.fingerIndex
    end
end

function M.HandleTouchUp(gesture)
    this.commonJudgeTable[1] = false;
    this.tempHasMoved = this.commonJudgeTable[2]
    this.commonJudgeTable[2] = false;
    if this.finger == nil then
        return
    end
    
    --[[
    if this.deltaTime >= UIItemOperationUtils.dispTipTime then
        PanelManager.Close(PanelId.TIPS, nil)
    end
    ]]
    this.upPos = UIItemOperationUtils.GetTouchPosition(this.finger)
    if this.IsBagCell then
        this.pointerUpCell, this.pointerUpCellParent, this.pointerUpCellID, this.isStartTouch 
            = UIItemOperationUtils.SetCurrentSelectCell(this.upPos, this.WorkBenchCellIcon)
        if this.commonJudgeTable[3] then
            if nil ~= this.pointerUpCell then     --这里还需要对应的条件,id之类的
                this.MoveBoxToWorkbench(this.pointerUpCellID)
            end
        UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
            this.CellIcon[this.currentCellID], this.CellLabel[this.currentCellID])
        end
    else
        if UIItemOperationUtils.IsPointerDownOnPanel({this.cellPanel, this.bagPanel}, this.upPos) then
            UnityClassUtils.LogUtils.Debug("Lack of Proto")

            local selectString = ""
            local selectLimitedNum = 0
            local tempItemID = 0
            local itemPos = 1

            if this.workBenchType == 1 then
                if this.currentCellID == 1 then
                    itemPos = 1
                    selectString = this.furnitureData.inItem1
                    selectLimitedNum = this.furnitureData.m_FirstItemCount
                    tempItemID = this.furnitureData.m_FirstItemID
                elseif this.currentCellID == 2 then
                    itemPos = 6
                    selectString = this.furnitureData.outItem
                    selectLimitedNum = this.furnitureData.m_ProductItemCount
                    tempItemID = this.furnitureData.m_ProductItemID
                end
            elseif this.workBenchType == 2 or this.workBenchType == 3 then
                if this.currentCellID == 1 then
                    itemPos = 1
                    selectString = this.furnitureData.inItem1
                    selectLimitedNum = this.furnitureData.m_FirstItemCount
                    tempItemID = this.furnitureData.m_FirstItemID
                elseif this.currentCellID == 2 then
                    itemPos = 2
                    selectString = this.furnitureData.inItem2
                    selectLimitedNum = this.furnitureData.m_SecondItemCount
                    tempItemID = this.furnitureData.m_SecondItemID
                elseif this.currentCellID == 3 then
                    itemPos = 6
                    selectString = this.furnitureData.outItem
                    selectLimitedNum = this.furnitureData.m_ProductItemCount
                    tempItemID = this.furnitureData.m_ProductItemID
                end
            elseif this.workBenchType == 4 then
                if this.currentCellID == 1 then
                    itemPos = 1
                    selectString = this.furnitureData.inItem1
                    selectLimitedNum = this.furnitureData.m_FirstItemCount
                    tempItemID = this.furnitureData.m_FirstItemID
                elseif this.currentCellID == 2 then
                    itemPos = 2
                    selectString = this.furnitureData.inItem2
                    selectLimitedNum = this.furnitureData.m_SecondItemCount
                    tempItemID = this.furnitureData.m_SecondItemID
                elseif this.currentCellID == 3 then
                    itemPos = 3
                    selectString = this.furnitureData.inItem3
                    selectLimitedNum = this.furnitureData.m_ThirdItemCount
                    tempItemID = this.furnitureData.m_ThirdItemID
                elseif this.currentCellID == 4 then
                    itemPos = 4
                    selectString = this.furnitureData.inItem4
                    selectLimitedNum = this.furnitureData.m_FourthItemCount
                    tempItemID = this.furnitureData.m_FourthItemID
                elseif this.currentCellID == 5 then
                    itemPos = 5
                    selectString = this.furnitureData.inItem5
                    selectLimitedNum = this.furnitureData.m_FifthItemCount
                    tempItemID = this.furnitureData.m_FifthItemID
                elseif this.currentCellID == 6 then
                    itemPos = 6
                    selectString = this.furnitureData.outItem
                    selectLimitedNum = this.furnitureData.m_ProductItemCount
                    tempItemID = this.furnitureData.m_ProductItemID
                end
            end

            --假装不需要判断selectString是否为""
            local tempParsedData = UnityClassUtils.StrSplit(selectString, ",")
            selectLimitedNum = UIItemOperationUtils.BoxPanelMoveNumCal(tempItemID, selectLimitedNum, UIItemOperationUtils.cellDatas, this.maxCellNum)
            
            if selectLimitedNum > 0 then
                UnityClassUtils.FurnitureMgr.Instance:ChangeWorkbenchItem(this.furnitureID, tonumber(tempParsedData[1]), selectLimitedNum, itemPos, 2)
            end

            UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
                this.WorkBenchCellIcon[this.currentCellID], this.WorkBenchCellLabel[this.currentCellID])
        else
            UIItemOperationUtils.HandleTouchUp(gesture, this.commonJudgeTable[3], this.dragItemIcon, 
                this.WorkBenchCellIcon[this.currentCellID], this.WorkBenchCellLabel[this.currentCellID])
        end
    end

    if this.commonJudgeTable[3] then
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("drop")
    elseif not this.tempHasMoved then
        if this.IsBagCell and this.featureCellID <= UIItemOperationUtils.cellDatas.Count then
            UnityClassUtils.AudioManager.Instance:PlayOtherAudio("main_click")
        end
    end

    if this.IsBagCell then
        if this.tempHasMoved then

        else 
            if this.featureSelectCell ~= this.currentSelectCell then
                this.isClickShowTips = false
                this.FeatureReplaceCurrentCell()
            elseif this.doubleClickTime < this.DOUBLE_CLICK_LIMIT_TIME then
                this.isClickShowTips = false
                this.doubleClickTime = 0
                if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
                    if this.workBenchType == 4 then
                        if (UIItemOperationUtils.cellDatas ~= nil and UIItemOperationUtils.cellDatas.Count ~= 0
                            and this.currentCellID ~= nil and this.currentCellID ~= -1) then
                            --是燃料直接放到燃料格子里
                            local tempItemID = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID
                            local isFuel = UnityClassUtils.FurnitureMgr.Instance:CheckIsWorkBenchFuel(this.furnitureData, tempItemID)
                            if isFuel == true then
                                this.MoveBoxToWorkbench(2)
                            else
                                --如果有相同物品 不需要区分哪个格子 MoveBoxToWorkbench有判断
                                if this.furnitureData.m_FirstItemID == tempItemID or
                                    this.furnitureData.m_ThirdItemID == tempItemID or
                                    this.furnitureData.m_FourthItemID == tempItemID or
                                    this.furnitureData.m_FifthItemID == tempItemID then
                                    this.MoveBoxToWorkbench(1)
                                elseif this.furnitureData.m_FirstItemID <= 0 then
                                    this.MoveBoxToWorkbench(1)
                                elseif this.furnitureData.m_ThirdItemID <= 0 then
                                    this.MoveBoxToWorkbench(3)
                                elseif this.furnitureData.m_FourthItemID <= 0 then
                                    this.MoveBoxToWorkbench(4)
                                elseif this.furnitureData.m_FifthItemID <= 0 then
                                    this.MoveBoxToWorkbench(5)
                                end
                            end
                        end
                    elseif this.workBenchType >= 1 and this.workBenchType <= 3 then
                        this.MoveBoxToWorkbench(1)
                        this.MoveBoxToWorkbench(2)
                    end
                end
            else
                this.isClickShowTips = true
            end
            this.doubleClickTime = 0
        end
    end
    this.finger = nil
    this.commonJudgeTable[3] = false;
end

--因为，需要，多个地方，挪东西了，所以写两个方法吧
function M.MoveBoxToWorkbench(targetCellID)
    local tempTargetCellID = targetCellID
    local isSameItem = false
    local tempTotleNum = 0
    local tempValidItem = false         --物品必须在formula表里，且位置对应

    if (UIItemOperationUtils.cellDatas == nil 
        or UIItemOperationUtils.cellDatas.Count == 0
        or this.currentCellID == nil
        or this.currentCellID == -1) then
        return
    end
    local tempItemID = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID --只是变量太长了
    local tempItemCount = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemTotalCount
    
    if this.workBenchType == 1 or this.workBenchType == 2 then
        if tempTargetCellID == 1 then
            for i = 1, #this.formulaTable do
                if tempItemID == this.formulaTable[i].Raw then
                    tempValidItem = true
                end
            end
            if tempValidItem then
                if this.furnitureData.m_FirstItemID == tempItemID then
                    isSameItem = true
                end
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                    tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
            end
        elseif tempTargetCellID == 2 then
            if this.workBenchType == 2 then
                for i = 1, #this.formulaTable do
                    if tempItemID == this.formulaTable[i].Support then
                        tempValidItem = true
                    end
                end
                if tempValidItem then
                    if this.furnitureData.m_SecondItemID == tempItemID then
                        isSameItem = true
                    end
                    tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_SecondItemCount, 
                        tempItemCount, this.furnitureConfig.SupportUplimit, isSameItem)            
                end
            end
        end
    elseif this.workBenchType == 3 then
        if tempTargetCellID == 1 then
            if this.furnitureData.m_FirstItemID == tempItemID then
                tempValidItem = true
                isSameItem = true
            end

            if tempValidItem ~= true then
                for i = 1, #this.formulaTable do 
                    if tempItemID == this.formulaTable[i].Raw then
                        tempValidItem = true
                        break
                    end
                end
            end
            
            if tempValidItem then
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                    tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
            end
        elseif tempTargetCellID == 2 then
            local isFuel = UnityClassUtils.FurnitureMgr.Instance:CheckIsWorkBenchFuel(this.furnitureData, tempItemID)
            if isFuel == true then
                tempValidItem = true
                if this.furnitureData.m_SecondItemID == tempItemID then
                    isSameItem = true
                end
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_SecondItemCount, 
                    tempItemCount, this.furnitureConfig.SupportUplimit, isSameItem)
            end
        end
    elseif this.workBenchType == 4 then
        if tempTargetCellID == 2 then
            local isFuel = UnityClassUtils.FurnitureMgr.Instance:CheckIsWorkBenchFuel(this.furnitureData, tempItemID)
            if isFuel == true then
                tempValidItem = true
                if this.furnitureData.m_SecondItemID == tempItemID then
                    isSameItem = true
                end
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_SecondItemCount, 
                    tempItemCount, this.furnitureConfig.SupportUplimit, isSameItem)
            end
        elseif tempTargetCellID == 1 or tempTargetCellID == 3 or tempTargetCellID == 4 or tempTargetCellID == 5 then
            --如果工作台里面有相同的 不考虑位置
            if this.furnitureData.m_FirstItemID == tempItemID then
                tempTargetCellID = 1
                tempValidItem = true
                isSameItem = true
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                    tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
            end

            if tempValidItem ~= true then
                if this.furnitureData.m_ThirdItemID == tempItemID then
                    tempTargetCellID = 3
                    tempValidItem = true
                    isSameItem = true
                    tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_ThirdItemCount, 
                        tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                end
            end

            if tempValidItem ~= true then
                if this.furnitureData.m_FourthItemID == tempItemID then
                    tempTargetCellID = 4
                    tempValidItem = true
                    isSameItem = true
                    tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FourthItemCount, 
                        tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                end
            end

            if tempValidItem ~= true then
                if this.furnitureData.m_FifthItemID == tempItemID then
                    tempTargetCellID = 5
                    tempValidItem = true
                    isSameItem = true
                    tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FifthItemCount, 
                        tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                end
            end
            --检验物品是否为配方 然后替换相应格子
            if tempValidItem ~= true then
                local isRaw = false
                
                for i = 1, #this.formulaTable do 
                    if tempItemID == this.formulaTable[i].Raw then
                        isRaw = true
                        break
                    end
                end

                if isRaw ~= true then
                    for i = 1, #this.formulaTable do 
                        if tempItemID == this.formulaTable[i].Raw2 then
                            isRaw = true
                            break
                        end
                    end
                end

                if isRaw ~= true then
                    for i = 1, #this.formulaTable do 
                        if tempItemID == this.formulaTable[i].Raw3 then
                            isRaw = true
                            break
                        end
                    end
                end

                if isRaw ~= true then
                    for i = 1, #this.formulaTable do 
                        if tempItemID == this.formulaTable[i].Raw4 then
                            isRaw = true
                            break
                        end
                    end
                end

                if isRaw == true then
                    if tempTargetCellID == 1 then
                        tempValidItem = true
                        tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                            tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                    elseif tempTargetCellID == 3 then
                        tempValidItem = true
                        tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_ThirdItemCount, 
                            tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                    elseif tempTargetCellID == 4 then
                        tempValidItem = true
                        tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FourthItemCount, 
                            tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                    elseif tempTargetCellID == 5 then
                        tempValidItem = true
                        tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FifthItemCount, 
                            tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                    end
                end
            end
        end
    end
    
    if not tempValidItem then
        --等窗口/提示
    end
    if tempValidItem then
        UnityClassUtils.FurnitureMgr.Instance:ChangeWorkbenchItem(this.furnitureID, tempItemID, 
            tempTotleNum, tempTargetCellID, 1)
    else
        UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_workstation_error")
    end
end


--Loading Cells
local function LoadingCellObj(params)
    local wait = ResourceMgr.LoadResource(params[1], typeof(UnityClassUtils.GameObject), false)

    UnityClassUtils.yield(wait)
    this.cellCount = this.cellCount + 1
    local obj = UnityClassUtils.GameObject.Instantiate(wait.Resource)
    obj.name = params[3]
    obj.transform:SetParent(params[2])
    obj.transform.localScale = Vector3.one
    obj.transform.localPosition = Vector3.zero
    obj.transform.localRotation = Quaternion.identity
    obj:SetActive(true)

    table.insert(this.CellObj, this.cellCount, obj)
    table.insert(this.CellBG, this.cellCount, UIUtils.FindChildComponent(obj, "CellBG", UISprite))
    table.insert(this.CellEndurance, this.cellCount, UIUtils.FindChildComponent(obj, "Durability", UISlider))
    table.insert(this.CellIcon, this.cellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))
    table.insert(this.CellLabel, this.cellCount, UIUtils.FindChildComponent(obj, "PropLabel", UILabel))
    table.insert(this.CellSelectOuter, this.cellCount, UIUtils.FindChildGo(obj, "PropSelectOuter"))
	table.insert(this.BGlightAni, this.cellCount, UIUtils.FindChildComponent(obj, "BGlight", UISprite))
    this.CellSelectOuter[this.cellCount]:SetActive(false)
    table.insert(this.CellFuelMark, this.cellCount, UIUtils.FindChildComponent(obj, "PropIcon/Iconfuel", UISprite))
    if this.CellFuelMark[this.cellCount].gameObject.activeSelf == false then
        this.CellFuelMark[this.cellCount].gameObject:SetActive(true)
    end
    this.CellFuelMark[this.cellCount].spriteName = ""
    UIItemOperationUtils.InitCellInfo(this.cellCount, this.CellIcon[this.cellCount], this.CellLabel[this.cellCount], this.CellBG[this.cellCount], this.CellEndurance[this.cellCount],this.BGlightAni[this.cellCount],this.resourceId,this.fireId)
    this.SetBagCellFuelMark(this.cellCount)
    this.SetTaskItemBglightMark(this.cellCount,this.resourceId,this.fireId)
    this.cellParent:Reposition()
    this.bagParent:Reposition()

    --前面还没加载完
    if (this.cellCount == this.tempTargetCellCount) then
        UIItemOperationUtils.RefreshCellBGColor(this.CellBG)
    end

end


function M.CreateBagCell()
    --UnityClassUtils.LogUtils.Debug(this.cellDatas.Count)
    this.tempTargetCellCount = UIItemOperationUtils.GetTargetBaseCellNum(UIItemOperationUtils.cellDatas.Count)
    if this.tempTargetCellCount >= this.cellCount + 1 then
        for i = this.cellCount + 1, this.tempTargetCellCount do
            local tempCellParent = UIItemOperationUtils.GetTargetCellParent(i, this.cellParent, this.bagParent)
            -- UnityClassUtils.LogUtils.Debug(i)
            -- UnityClassUtils.LogUtils.Debug(tempCellParent.transform.parent.parent.gameObject.name)
            if #this.CellObj >= i then  --table中没有key值才可以这么用
                this.cellCount = this.cellCount + 1
                this.CellObj[i]:SetActive(true)
                UIItemOperationUtils.InitCellInfo(this.cellCount, this.CellIcon[this.cellCount], this.CellLabel[this.cellCount], this.CellBG[this.cellCount], this.CellEndurance[this.cellCount],this.BGlightAni[this.cellCount],this.resourceId,this.fireId)
                this.SetBagCellFuelMark(this.cellCount)
                this.SetTaskItemBglightMark(this.cellCount,this.resourceId,this.fireId)
                tempCellParent:Reposition()
            else
                CoroutineMgr.StartCoroutine(LoadingCellObj, {"Res/Prefab/GUI/Warehouse/Cell.prefab", tempCellParent.transform, string.format("Cell%d", i)})
            end
        end
    --minus
    else
        if this.tempTargetCellCount + 1 <= this.cellCount then
            for i = this.tempTargetCellCount + 1, this.cellCount do
                this.CellObj[i]:SetActive(false)
            end
            this.cellCount = this.tempTargetCellCount
        end
    end
    UIItemOperationUtils.RefreshCellBGColor(this.CellBG)
end

local function LoadingFormulaCellObj(params)
    local wait = ResourceMgr.LoadResource(params[1], typeof(UnityClassUtils.GameObject), false)

    UnityClassUtils.yield(wait)
    this.formulaCellCount = this.formulaCellCount + 1
    local obj = UnityClassUtils.GameObject.Instantiate(wait.Resource)
    obj.name = params[3]
    obj.transform:SetParent(params[2])
    obj.transform.localScale = Vector3.one
    obj.transform.localPosition = Vector3.zero
    obj:SetActive(true)

    table.insert(this.formulaCellObj, this.formulaCellCount, obj)
    table.insert(this.formulaCellIcon, this.formulaCellCount, UIUtils.FindChildComponent(obj, "PropIcon", UISprite))

    this.InitFormulaCellInfo(this.formulaCellCount)
    this.formulaCellParent:Reposition()
end

function M.CreateFormulaCell()
    if #this.formulaTable >= this.formulaCellCount + 1 then
        for i = this.formulaCellCount + 1, #this.formulaTable do
            if #this.formulaCellObj >= i then 
                this.formulaCellCount = this.formulaCellCount + 1
                this.formulaCellObj[i]:SetActive(true)
                this.InitFormulaCellInfo(i)
                this.formulaCellParent:Reposition()
            else
                CoroutineMgr.StartCoroutine(LoadingFormulaCellObj, {"Res/Prefab/GUI/Warehouse/FormulaCell.prefab", 
                    this.formulaCellParent.transform, string.format("FormulaCell_%d", i)})
            end
        end
    else
        if #this.formulaTable + 1 <= this.formulaCellCount then
            for i = #this.formulaTable + 1, this.formulaCellCount do
                this.formulaCellObj[i]:SetActive(false)
            end
            this.formulaCellCount = #this.formulaTable
        end
    end
end

function M.InitFormulaCellInfo(fCellID)
    local itemData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[fCellID].ProductId)
    if itemData == nil then
        UnityClassUtils.LogUtils.Debug("[UIWorkBenchPanel] Error no item table data of ID : "..this.formulaTable[fCellID].ProductId)
        return
    end
    this.formulaCellIcon[fCellID].spriteName = itemData.Icon
end

function M.ResetFormulaCell()
    this.CreateFormulaCell()
    for i = 1, this.formulaCellCount do
        this.InitFormulaCellInfo(i)
    end
end

function M.SetBagCellFuelMark(index)
    if this.CellFuelMark[index] == nil then
        return
    end

    if index <= UIItemOperationUtils.cellDatas.Count then
        if UnityClassUtils.FurnitureMgr.Instance:CheckIsWorkBenchFuel(this.furnitureData, UIItemOperationUtils.cellDatas[index - 1].m_ItemID) == true then
            this.CellFuelMark[index].spriteName = this.furnitureConfig.FuelIcon
        else
            this.CellFuelMark[index].spriteName = ""
        end
    else
        this.CellFuelMark[index].spriteName = ""
    end
end
function M.SetTaskItemBglightMark(index,resourceId,fireId)
    if this.BGlightAni[index] == nil then
        return
    end    
    if index <= UIItemOperationUtils.cellDatas.Count then
        local isRes = UIItemOperationUtils.cellDatas[index - 1].m_ItemID == resourceId;
        local isFire = UIItemOperationUtils.cellDatas[index - 1].m_ItemID == fireId;
        if isRes then
            local isFire = UIItemOperationUtils.cellDatas[index - 1].m_ItemID == fireId;
            this.BGlightAni[index].gameObject:SetActive(true)
            this.BGlightAni[index].color=Color.New(1,1,1,1)
            local ani=this.BGlightAni[index].gameObject.transform:GetComponent(typeof(TweenAlpha))
            if ani~=nil then
                ani:ResetToBeginning()
                ani:PlayForward()
            end
        elseif isFire then
            this.BGlightAni[index].gameObject:SetActive(true)
            this.BGlightAni[index].color=Color.New(1,0,0,1)
            local ani=this.BGlightAni[index].gameObject.transform:GetComponent(typeof(TweenAlpha))
            if ani~=nil then
                ani:ResetToBeginning()
                ani:PlayForward()
            end
        else 
            this.BGlightAni[index].gameObject:SetActive(false)
        end
        
    else
        this.BGlightAni[index].gameObject:SetActive(false)
    end
end
function M.ResetBagCell()
    if this.IsBagCell 
        and UIItemOperationUtils.cellDatas.Count > 0 
        and nil ~= this.featureCellID
        and this.featureCellID > UIItemOperationUtils.cellDatas.Count then
        this.featureCellID = UIItemOperationUtils.cellDatas.Count
        this.FeatureReplaceCurrentCell()
    end
    this.CreateBagCell()
    if this.cellCount > 0 then
        for i = 1, this.cellCount do
            UIItemOperationUtils.InitCellInfo(i, this.CellIcon[i], this.CellLabel[i], this.CellBG[i], this.CellEndurance[i],this.BGlightAni[this.cellCount],this.resourceId,this.fireId)
            this.SetBagCellFuelMark(i)
            this.SetTaskItemBglightMark(i,this.resourceId,this.fireId)
            if i <= UIItemOperationUtils.cellDatas.Count and
                UIItemOperationUtils.cellDatas[i - 1].m_ItemCategry == 1 and 
                UIItemOperationUtils.cellDatas[i - 1].m_ItemType == 2 then
                table.insert(this.CellItemCD, i, UIUtils.FindChildComponent(this.CellObj[i], "ItemCD", UISprite))
            else
                if nil ~= this.CellItemCD[i] then
                    this.CellItemCD[i].fillAmount = 0
                end
                this.CellItemCD[i] = nil
            end
        end
    end

    local usedGridNum = UIItemOperationUtils.cellDatas.Count
    this.maxCellNum = math.floor(UnityClassUtils.HeroMgr.Instance:GetHero(UnityClassUtils.GameDataMgr.Instance.myProfile.mainHeroId):getTotalWeight() / UnityClassUtils.GameConfig.StandardWeight)

    if this.currentCellID ~= nil and this.currentCellID ~= -1 and this.currentCellID > UIItemOperationUtils.cellDatas.Count then
        this.CellSelectOuter[this.currentCellID]:SetActive(false)
    end
    this.ShowTaskItemState()
end

function M.RecoverBagCellPosition()
    this.cellSpringPanel.enabled = false
    this.cellPanel.transform.localPosition = UIItemOperationUtils.cellPanelBaseTransform
    this.cellPanel.clipOffset = UIItemOperationUtils.cellPanelBaseOffset
end

local function ResetProductCellInfo(icon, label, data, index)
    if data[1] ~= nil then
        icon.spriteName = UnityClassUtils.ItemConfig.GetConfig(tonumber(data[1])).Icon
        label.text = data[2]
    else
        icon.spriteName = ""
        label.text = ""
    end
    
    if (this.workBenchType == 2 or this.workBenchType == 3) and index == 2 then
        if data[1] ~= nil then
            if this.TwoMaterialFuelIcon.gameObject.activeSelf == false then
                this.TwoMaterialFuelIcon.gameObject:SetActive(true)
            end
            this.TwoMaterialFuelIcon.spriteName = this.furnitureConfig.FuelIcon
        else
            if this.TwoMaterialFuelIcon.gameObject.activeSelf == true then
                this.TwoMaterialFuelIcon.gameObject:SetActive(false)
            end
        end
    elseif this.workBenchType == 4 and index == 2 then
        if data[1] ~= nil then
            if this.FourMaterialFuelIcon.gameObject.activeSelf == false then
                this.FourMaterialFuelIcon.gameObject:SetActive(true)
            end
            this.FourMaterialFuelIcon.spriteName = this.furnitureConfig.FuelIcon
        else
            if this.FourMaterialFuelIcon.gameObject.activeSelf == true then
                this.FourMaterialFuelIcon.gameObject:SetActive(false)
            end
        end
    end
end

function M.ResetProductCell()
    ResetProductCellInfo(this.WorkBenchCellIcon[1], this.WorkBenchCellLabel[1], UnityClassUtils.StrSplit(this.furnitureData.inItem1, ","), 1)

    if this.workBenchType > 1 then
        ResetProductCellInfo(this.WorkBenchCellIcon[2], this.WorkBenchCellLabel[2], UnityClassUtils.StrSplit(this.furnitureData.inItem2, ","), 2)
    end

    if this.workBenchType == 4 then
        ResetProductCellInfo(this.WorkBenchCellIcon[3], this.WorkBenchCellLabel[3], UnityClassUtils.StrSplit(this.furnitureData.inItem3, ","), 3)
        ResetProductCellInfo(this.WorkBenchCellIcon[4], this.WorkBenchCellLabel[4], UnityClassUtils.StrSplit(this.furnitureData.inItem4, ","), 4)
        ResetProductCellInfo(this.WorkBenchCellIcon[5], this.WorkBenchCellLabel[5], UnityClassUtils.StrSplit(this.furnitureData.inItem5, ","), 5)
    end

    ResetProductCellInfo(this.WorkBenchCellIcon[#this.WorkBenchCellIcon], this.WorkBenchCellLabel[#this.WorkBenchCellLabel], 
        UnityClassUtils.StrSplit(this.furnitureData.outItem, ","), 6)
    this.RefreshTargetProductNum()
end

function M.InitProductCell()
    this.WorkBenchCellIcon = {}
    this.WorkBenchCellLabel = {}
    if this.workBenchType == 1 then
        table.insert(this.WorkBenchCellIcon, 1, this.MaterialCellIcon)
        table.insert(this.WorkBenchCellLabel, 1, this.MaterialNumLabel)
    elseif this.workBenchType == 2 or this.workBenchType == 3 then
        table.insert(this.WorkBenchCellIcon, 1, this.FirstMaterialCellIcon)
        table.insert(this.WorkBenchCellLabel, 1, this.FirstMaterialNumLabel)
        table.insert(this.WorkBenchCellIcon, 2, this.SecondMaterialCellIcon)
        table.insert(this.WorkBenchCellLabel, 2, this.SecondMaterialNumLabel)
    elseif this.workBenchType == 4 then
        for i = 1, 5 do
            table.insert(this.WorkBenchCellIcon, i, this.FourMaterialCellIconMap[i])
            table.insert(this.WorkBenchCellLabel, i, this.FourMaterialCellNumLblMap[i])
        end
    end
    table.insert(this.WorkBenchCellIcon, #this.WorkBenchCellIcon + 1, this.ProductCellIcon)
    table.insert(this.WorkBenchCellLabel, #this.WorkBenchCellLabel + 1, this.ProductNumLabel)
end

--function M.GetProductCellInfo(cellID)
--    local selectItemID = ""
--    local selectLimitedNum = 0
--    local itemPos = 1
--    if this.workBenchType == 1 then
--        if cellID == 1 then
--            itemPos = 1
--            selectItemID = this.furnitureData.m_FirstItemID
--            selectLimitedNum = this.furnitureData.m_FirstItemCount
--        elseif cellID == 2 then
--            itemPos = 6
--            selectItemID = this.furnitureData.m_ProductItemID
--            selectLimitedNum = this.furnitureData.m_ProductItemCount
--        end
--    elseif this.workBenchType == 2 or this.workBenchType == 3 then
--        if cellID == 1 then
--            itemPos = 1
--            selectItemID = this.furnitureData.m_FirstItemID
--            selectLimitedNum = this.furnitureData.m_FirstItemCount
--        elseif cellID == 2 then
--            itemPos = 2
--            selectItemID = this.furnitureData.m_SecondItemID
--            selectLimitedNum = this.furnitureData.m_SecondItemCount
--        elseif cellID == 3 then
--            itemPos = 6
--            selectItemID = this.furnitureData.m_ProductItemID
--            selectLimitedNum = this.furnitureData.m_ProductItemCount
--        end
--    elseif this.workBenchType == 4 then
--        if cellID == 1 then
--            itemPos = 1
--            selectItemID = this.furnitureData.m_FirstItemID
--            selectLimitedNum = this.furnitureData.m_FirstItemCount
--        elseif cellID == 2 then
--            itemPos = 2
--            selectItemID = this.furnitureData.m_SecondItemID
--            selectLimitedNum = this.furnitureData.m_SecondItemCount
--        elseif cellID == 3 then
--            itemPos = 3
--            selectItemID = this.furnitureData.m_ThirdItemID
--            selectLimitedNum = this.furnitureData.m_ThirdItemCount
--        elseif cellID == 4 then
--            itemPos = 4
--            selectItemID = this.furnitureData.m_FourthItemID
--            selectLimitedNum = this.furnitureData.m_FourthItemCount
--        elseif cellID == 5 then
--            itemPos = 5
--            selectItemID = this.furnitureData.m_FifthItemID
--            selectLimitedNum = this.furnitureData.m_FifthItemCount
--        elseif cellID == 6 then
--            itemPos = 6
--            selectItemID = this.furnitureData.m_ProductItemID
--            selectLimitedNum = this.furnitureData.m_ProductItemCount
--        end
--    end

--    return selectItemID, selectLimitedNum, itemPos
--end

function M.UpdateRoleStatus()
    if this.PlayerHero.hunger < UIItemOperationUtils.playerStateThreshold then
        this.HungryvalueLabel.color = UnityClassUtils.ColorRed
    else
        this.HungryvalueLabel.color = UnityClassUtils.ColorWhite
    end

    if this.PlayerHero.thirst < UIItemOperationUtils.playerStateThreshold then
        this.ThirstyvalueLabel.color = UnityClassUtils.ColorRed
    else
        this.ThirstyvalueLabel.color = UnityClassUtils.ColorWhite
    end

    this.HungryvalueLabel.text = this.PlayerHero.hunger
    this.ThirstyvalueLabel.text = this.PlayerHero.thirst
    this.HpvalueLabel.text = string.format("%d/%d", this.PlayerHero.hp, this.PlayerHero.hpMax)
end

function M.OnHpUpdate(msg)
    this.HpvalueLabel.text = string.format("%d/%d", this.PlayerHero.hp, this.PlayerHero.hpMax)
end

function M.OnGoldUpdate(msg)
    this.MoneyLabel.text = tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold())
end

function M.OnStartCD()
    if this.IsBagCell then
        if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
            this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        end
    end
end

function M.OnRefreshCD(msg)
    UIItemOperationUtils.RefreshItemCD(UIItemOperationUtils.cellDatas, this.CellItemCD, msg.Body)
end

function M.OnFinishCD(msg)
    UIItemOperationUtils.RefreshItemCD(UIItemOperationUtils.cellDatas, this.CellItemCD, msg.Body)
    if this.IsBagCell then
        if UIItemOperationUtils.cellDatas.Count >= this.currentCellID then
            this.JudgeCellItemUseable(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCategry, 
                UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemType)
        end
    end
end

function M.InitPerformance()
    if this.furnitureData.beginTime > 0 and this.furnitureData.endTime > 0 then
        if this.furnitureData.isBeginCountDown == true then
            local tempTimer = UnityClassUtils.TimeManager.Instance:SearchTimerByName(this.WORK_BENCH_TIMER_KEY .. this.furnitureID);
            if nil ~= tempTimer then
                this.ProductProgressBar.value = tempTimer.m_DeltaTime / tempTimer.m_StepTime
                local leftTime = tempTimer.m_StepTime - tempTimer.m_DeltaTime
                this.FormulaLeftTimeLabel.text = UnityClassUtils.NumberToTime(leftTime)
            else
                UnityClassUtils.LogUtils.Error("工作台工作中，但是未找到相关计时器")
                this.ProductProgressBar.value = 1
                this.FormulaLeftTimeLabel.text = " "
            end
        else
            local ffData = UnityClassUtils.FurnitureFormulaConfig.GetConfig(this.furnitureData.formulaId)
            if ffData ~= nil then
                this.ProductProgressBar.value = (this.furnitureData.endTime - this.furnitureData.beginTime) / ffData.Time
                this.FormulaLeftTimeLabel.text = UnityClassUtils.NumberToTime(ffData.Time - this.furnitureData.endTime + this.furnitureData.beginTime)
            end
        end
    else
        this.ProductProgressBar.value = 1
        this.FormulaLeftTimeLabel.text = " "
    end
    
    if this.SkipOneConsumeObj.activeSelf then
        this.SkipOneConsumeObj:SetActive(false)
        this.SkipAllConsumeObj:SetActive(false)
    end

    this.RefreshTargetProductNum()
end

function M.UpdatePerformance(msg)
	--this.furnitureData = UnityClassUtils.FurnitureMgr.Instance:GetUserFurnitureByID(this.furnitureID)
    local key = msg.Body
    if tonumber(key) ~= this.furnitureID then
        return
    end

    if this.furnitureData.beginTime <= 0 or this.furnitureData.endTime <= 0 then
        this.ProductProgressBar.value = 1
        this.FormulaLeftTimeLabel.text = " "

        if this.SkipOneConsumeObj.activeSelf then
            this.SkipOneConsumeObj:SetActive(false)
            this.SkipAllConsumeObj:SetActive(false)
        end
        return
    end

    if this.furnitureData.isBeginCountDown ~= true then
        local ffData = UnityClassUtils.FurnitureFormulaConfig.GetConfig(this.furnitureData.formulaId)
        if ffData ~= nil then
            this.ProductProgressBar.value = (this.furnitureData.endTime - this.furnitureData.beginTime) / ffData.Time
            this.FormulaLeftTimeLabel.text = UnityClassUtils.NumberToTime(ffData.Time - this.furnitureData.endTime + this.furnitureData.beginTime)
        end

        if this.SkipOneConsumeObj.activeSelf then
            this.SkipOneConsumeObj:SetActive(false)
            this.SkipAllConsumeObj:SetActive(false)
        end
        return
    end

    local tempTimer = UnityClassUtils.TimeManager.Instance:SearchTimerByName(this.WORK_BENCH_TIMER_KEY .. key)
    if nil == tempTimer then
        UnityClassUtils.LogUtils.Error("工作台工作中，但是未找到相关计时器")
        return
    end

    this.ProductProgressBar.value = tempTimer.m_DeltaTime / tempTimer.m_StepTime
    local leftTime = tempTimer.m_StepTime - tempTimer.m_DeltaTime
    this.FormulaLeftTimeLabel.text = UnityClassUtils.NumberToTime(leftTime)

--默认，这里已经有PreviewProduct了啊
--什么的是不行的！！！
    if this.furnitureData.formulaId ~= nil and this.furnitureData.formulaId > 0 then
        local tempFFData = UnityClassUtils.FurnitureFormulaConfig.GetConfig(this.furnitureData.formulaId)
        --lua读表精度有问题，策划说这个数值只要小数点后两位
        local tempSpeedUpCostNew = math.floor(tempFFData.SpeedUpCostNew * 100) / 100
        this.skipOneConsumeNum = math.ceil(math.ceil(leftTime / 60) * tempSpeedUpCostNew)
        this.skipAllConsumeNum = math.ceil(math.ceil(((this.CalculateTargetProductNum() - 1) * tempFFData.Time + leftTime) / 60) * tempSpeedUpCostNew)
        --取下物品最后可能会刷新一帧
        if this.skipAllConsumeNum < 0 then
            this.skipAllConsumeNum = 0
        end
        if not this.SkipOneConsumeObj.activeSelf and this.skipAllConsumeNum > 0 then
            this.SkipOneConsumeObj:SetActive(true)
            this.SkipAllConsumeObj:SetActive(true)
        elseif this.SkipOneConsumeObj.activeSelf and this.skipAllConsumeNum <= 0 then
            this.SkipOneConsumeObj:SetActive(false)
            this.SkipAllConsumeObj:SetActive(false)
        end
        if this.SkipOneConsumeObj.activeSelf then
            local currentGoldNum = tonumber(tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold()))
            local tempOneContent
            local tempAllContent
            if this.skipOneConsumeNum > currentGoldNum then
                tempOneContent = "[D35252FF]"..this.skipOneConsumeNum.."[-]"
            else
                tempOneContent = "[ffffffff]"..this.skipOneConsumeNum.."[-]"
            end
            if this.skipAllConsumeNum > currentGoldNum then
                tempAllContent = "[D35252FF]"..this.skipAllConsumeNum.."[-]"
            else
                tempAllContent = "[ffffffff]"..this.skipAllConsumeNum.."[-]"
            end

			local firstTimeFree=false
			local jsonIds=this.furnitureData.speedFormulaIds
			if jsonIds ~=nil and jsonIds~="" then
				local alluse = json.decode(jsonIds, 1)
				for k=1,#alluse do
					if tonumber(alluse[k])==this.furnitureData.formulaId then
						firstTimeFree=true
						break
					end
				end
			end
			if tempFFData.IsFreeFirstTime==1 and firstTimeFree==false then
				this.SkipOneConsumeLabel.text = UnityClassUtils.LanguageString.GetLang("1001057")
				this.SkipOneConsumeSprite.gameObject:SetActive(false)
				if this.furnitureData.formulaId==this.furnitureConfig.Formula[1] and this.showGuideAll==false then
					this.showGuideAll=true
					TutorialSystem.Instance:InitTutorial(12800006)
				end
			else
				this.SkipOneConsumeLabel.text = UnityClassUtils.LanguageString.GetLang("1000088", tempOneContent)
				this.SkipOneConsumeSprite.gameObject:SetActive(true)
			end
            
            this.SkipAllConsumeLabel.text = UnityClassUtils.LanguageString.GetLang("1000364", tempAllContent)
        end
    else
        if this.SkipOneConsumeObj.activeSelf then
            this.SkipOneConsumeObj:SetActive(false)
            this.SkipAllConsumeObj:SetActive(false)
        end
    end
    --实在，不知道怎么写了。。就丢在这里好了  ？？？干什么用的？？？算了 留着吧
    if not tempTimer.m_IsStart then
        if this.ProductPreviewIcon.gameObject.activeSelf then
            this.ProductPreviewIcon.gameObject:SetActive(false)
        end
    end
	
	--[[
	if this.startFirstGuide==true then
		--开始检测第二部了
		if this.workBenchType==1 then
			--引导点击按钮
		elseif this.workBenchType==2 or this.workBenchType==3 then
			--第二次引导了
			if this.GuideFuelId~=nil and this.GuideResId~=nil and this.GuideResNeedCount~=nil then
				local item1Tab=UnityClassUtils.StrSplit(this.furnitureData.inItem1, ",")
				local item2Tab=UnityClassUtils.StrSplit(this.furnitureData.inItem2, ",")
				local outItemTab=UnityClassUtils.StrSplit(this.furnitureData.outItem, ",")
				if #item1Tab==2 and #item2Tab==0 and #outItemTab==0 then
					local tabItem1Id=tonumber(item1Tab[1])
					local tabItemCount=tonumber(item1Tab[2])
					if tabItem1Id==this.GuideResId and tabItemCount>=this.GuideResNeedCount then
						--第一个格子好了，其他两个格子是空的
						this.startFirstGuide=false
						StartMoveSecond({this.GuideFuelId})
					end
				end
			end
		end
	end
--]]
end

function M.PreviewProduct(msg)
    if msg.Body.furnitureId ~= this.furnitureID then
        return
    end
    local tempProductData = UnityClassUtils.StrSplit(this.furnitureData.outItem, ",")
    if tempProductData[1] ~= nil or msg.Body.formulaId <= 0 then
        if this.ProductPreviewIcon.gameObject.activeSelf then
            this.ProductPreviewIcon.gameObject:SetActive(false)
        end
    else
        if not this.ProductPreviewIcon.gameObject.activeSelf then
            this.ProductPreviewIcon.gameObject:SetActive(true)
        end
        local tempFFData = UnityClassUtils.FurnitureFormulaConfig.GetConfig(this.furnitureData.formulaId)
        if nil == tempFFData then
            UnityClassUtils.LogUtils.Debug("[UIWorkBenchPanel] PreviewProduct error formulaID : "..this.furnitureData.formulaId)
            return
        end
        this.ProductPreviewIcon.spriteName = UnityClassUtils.ItemConfig.GetConfig(tempFFData.ProductId).Icon
    end
    this.RefreshTargetProductNum()
end

--包括正在做的一个物品。记得删掉
function M.CalculateTargetProductNum()
    local targetNum = 0
    if this.furnitureData.formulaId <= 0 then
        return targetNum
    end

    if this.furnitureData.isBeginCountDown ~= true or this.furnitureData.beginTime <= 0 or this.furnitureData.endTime <= 0 then
        return targetNum
    end

    local tempFFData = UnityClassUtils.FurnitureFormulaConfig.GetConfig(this.furnitureData.formulaId)
    if this.workBenchType == 1 or this.workBenchType == 2 then
        --材料1
        if this.furnitureData.m_FirstItemCount > 0 then
            targetNum = math.floor(this.furnitureData.m_FirstItemCount / tempFFData.Num)
        end
        --材料2
        if tempFFData.SupportNum ~= nil and tempFFData.SupportNum > 0 then
            local tempNum = 0
            if this.furnitureData.m_SecondItemCount > 0 then
                tempNum = math.floor(this.furnitureData.m_SecondItemCount / tempFFData.SupportNum)
            end
            if targetNum > tempNum then
                targetNum = tempNum
            end
        end
    elseif this.workBenchType == 3 then
        if this.furnitureData.m_FirstItemCount > 0 then
            targetNum = math.floor(this.furnitureData.m_FirstItemCount / tempFFData.Num)
        end
    elseif this.workBenchType == 4 then
        if tempFFData.Num > 0 and tempFFData.Num2 >0 and tempFFData.Num3 > 0 and tempFFData.Num4 > 0 then
            if this.furnitureData.m_FirstItemID == tempFFData.Raw then
                targetNum = math.floor(this.furnitureData.m_FirstItemCount / tempFFData.Num)
            elseif this.furnitureData.m_ThirdItemID == tempFFData.Raw then
                targetNum = math.floor(this.furnitureData.m_ThirdItemCount / tempFFData.Num)
            elseif this.furnitureData.m_FourthItemID == tempFFData.Raw then
                targetNum = math.floor(this.furnitureData.m_FourthItemCount / tempFFData.Num)
            elseif this.furnitureData.m_FifthItemID == tempFFData.Raw then
                targetNum = math.floor(this.furnitureData.m_FifthItemCount / tempFFData.Num)
            end
            
            local tempNum2 = 0
            if this.furnitureData.m_FirstItemID == tempFFData.Raw2 then
                tempNum2 = math.floor(this.furnitureData.m_FirstItemCount / tempFFData.Num2)
            elseif this.furnitureData.m_ThirdItemID == tempFFData.Raw2 then
                tempNum2 = math.floor(this.furnitureData.m_ThirdItemCount / tempFFData.Num2)
            elseif this.furnitureData.m_FourthItemID == tempFFData.Raw2 then
                tempNum2 = math.floor(this.furnitureData.m_FourthItemCount / tempFFData.Num2)
            elseif this.furnitureData.m_FifthItemID == tempFFData.Raw2 then
                tempNum2 = math.floor(this.furnitureData.m_FifthItemCount / tempFFData.Num2)
            end
            if targetNum > tempNum2 then
                targetNum = tempNum2
            end

            local tempNum3 = 0
            if this.furnitureData.m_FirstItemID == tempFFData.Raw3 then
                tempNum3 = math.floor(this.furnitureData.m_FirstItemCount / tempFFData.Num3)
            elseif this.furnitureData.m_ThirdItemID == tempFFData.Raw3 then
                tempNum3 = math.floor(this.furnitureData.m_ThirdItemCount / tempFFData.Num3)
            elseif this.furnitureData.m_FourthItemID == tempFFData.Raw3 then
                tempNum3 = math.floor(this.furnitureData.m_FourthItemCount / tempFFData.Num3)
            elseif this.furnitureData.m_FifthItemID == tempFFData.Raw3 then
                tempNum3 = math.floor(this.furnitureData.m_FifthItemCount / tempFFData.Num3)
            end
            if targetNum > tempNum3 then
                targetNum = tempNum3
            end

            local tempNum4 = 0
            if this.furnitureData.m_FirstItemID == tempFFData.Raw4 then
                tempNum4 = math.floor(this.furnitureData.m_FirstItemCount / tempFFData.Num4)
            elseif this.furnitureData.m_ThirdItemID == tempFFData.Raw4 then
                tempNum4 = math.floor(this.furnitureData.m_ThirdItemCount / tempFFData.Num4)
            elseif this.furnitureData.m_FourthItemID == tempFFData.Raw4 then
                tempNum4 = math.floor(this.furnitureData.m_FourthItemCount / tempFFData.Num4)
            elseif this.furnitureData.m_FifthItemID == tempFFData.Raw4 then
                tempNum4 = math.floor(this.furnitureData.m_FifthItemCount / tempFFData.Num4)
            end
            if targetNum > tempNum4 then
                targetNum = tempNum4
            end
        end
    end
    
    --格子上限
    local productItemCount = this.furnitureData.m_ProductItemCount < 0 and 0 or this.furnitureData.m_ProductItemCount
    if targetNum > this.furnitureConfig.ProductUplimit - productItemCount then
        targetNum = this.furnitureConfig.ProductUplimit - productItemCount
    end
    return targetNum
end

function M.RefreshTargetProductNum()
    local tempTargetProductNum = this.CalculateTargetProductNum()
    if tempTargetProductNum == 0 then
        if this.furnitureData.formulaId > 0 and this.furnitureData.m_ProductItemCount == this.furnitureConfig.ProductUplimit then
            this.TargetProductNumLabel.text = UnityClassUtils.LanguageString.GetLang("1000366")
        else
            this.TargetProductNumLabel.text = ""
        end
    else
        this.TargetProductNumLabel.text = UnityClassUtils.LanguageString.GetLang("1000365", tempTargetProductNum)
    end
end

function M.InitFuelItemCD()
    if this.furnitureData.fuelBeginTime > 0 and this.furnitureData.fuelEndTime > 0 then
        local tempTimer = UnityClassUtils.TimeManager.Instance:SearchTimerByName(this.NEW_WORK_BENCH_FUEL_TIMER_KEY .. this.furnitureID);
        if nil ~= tempTimer then
            this.SetFuelItemCD(1 - tempTimer.m_DeltaTime / tempTimer.m_StepTime)
        else
            UnityClassUtils.LogUtils.Error("工作台燃烧中，但是未找到相关燃烧计时器")
            this.SetFuelItemCD(0)
        end
    else
        this.SetFuelItemCD(0)
    end
end

function M.UpdateFuelItemCD(msg)
    local key = msg.Body
    if tonumber(key) ~= this.furnitureID then
        return
    end

    this.InitFuelItemCD()
end

function M.SetFuelItemCD(value)
    if this.workBenchType == 2 or this.workBenchType == 3 then
        this.TwoMaterialItemCDSprite.fillAmount = value
    elseif this.workBenchType == 4 then
        this.FourMaterialItemCDSprite.fillAmount = value
    end
end

function M.OnSkipOneConsumeClick()
    if nil ~= this.skipOneConsumeNum and this.skipOneConsumeNum > 0 then
        this.TryAccelerateItem(this.furnitureID, false, this.skipOneConsumeNum)
    end
end

function M.OnSkipAllConsumeClick()
    if nil ~= this.skipAllConsumeNum and this.skipAllConsumeNum > 0 then
        this.TryAccelerateItem(this.furnitureID, true, this.skipAllConsumeNum)
    end
end

function M.TryAccelerateItem(furnitureID, isAll, consumeNum)
    local tempPlayerMoney = tonumber(tostring(UnityClassUtils.GameDataMgr.Instance:GetTotalGold()))
    UnityClassUtils.LogUtils.Debug(tempPlayerMoney)
    UnityClassUtils.LogUtils.Debug(consumeNum)
    if tempPlayerMoney >= consumeNum then
        UnityClassUtils.FurnitureMgr.Instance:AccelerateItem(furnitureID, isAll, consumeNum)
        UnityClassUtils.AudioManager.Instance:PlayOtherAudio("workbench_speed_success")
    else
        local tempData = 
        {
            "1001012", 
            10099998,
            "1001013", 
            "1001014",
            EventConstants.MESSAGE_CHAT_EJECT_LACK_MONEY,
            nil,
            nil,
            nil,
        }
        PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
    end
end

function M.OnCloseButtonClick()
    PanelManager.Close(PanelId.WORKBENCH, nil)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL);
end

function M.InitFormulaData()
    if nil == this.furnitureData then
        return nil
    end

    this.formulaTable = {}
    if this.furnitureConfig == nil then
        UnityClassUtils.LogUtils.Debug("furnitureConfig not found, ID ="..this.furnitureData.itemId)
        return
    end
    for i = 1, #this.furnitureConfig.Formula do
        local FFConfig = UnityClassUtils.FurnitureFormulaConfig.GetConfig(this.furnitureConfig.Formula[i])
        table.insert(this.formulaTable, i, FFConfig)
    end

    if #this.formulaTable <= 0 then
        UnityClassUtils.LogUtils.Debug("[UIWorkBenchPanel] nil formula data in this workbench")
    else
        local benchType = UnityClassUtils.FurnitureMgr.Instance:GetWorkBenchType(this.furnitureData)
        if benchType == 0 then
            UnityClassUtils.LogUtils.Error("[UIWorkBenchPanel] nil formula data in this workbench")
        elseif benchType == 1 then
            this.workBenchType = 1
            this.OneMaterialObj:SetActive(true)
            this.TwoMaterialObj:SetActive(false)
            this.FourMaterialObj:SetActive(false)
            this.ProductPart.transform.localPosition = Vector3.zero
        elseif benchType == 2 then
            this.workBenchType = 2
            this.OneMaterialObj:SetActive(false)
            this.TwoMaterialObj:SetActive(true)
            this.FourMaterialObj:SetActive(false)
            this.ProductPart.transform.localPosition = Vector3.zero
        elseif benchType == 3 then
            this.workBenchType = 3
            this.OneMaterialObj:SetActive(false)
            this.TwoMaterialObj:SetActive(true)
            this.FourMaterialObj:SetActive(false)
            this.ProductPart.transform.localPosition = Vector3.zero
        elseif benchType == 4 then
            this.workBenchType = 4
            this.OneMaterialObj:SetActive(false)
            this.TwoMaterialObj:SetActive(false)
            this.FourMaterialObj:SetActive(true)
            this.ProductPart.transform.localPosition = Vector3.New(55, 0, 0)
        end
    end
end

function M.OnUseButtonClick()
    --根据表做个判断。是怎么用。
    if not this.IsBagCell or not this.currentCellUseable or nil == UIItemOperationUtils.cellDatas or UIItemOperationUtils.cellDatas.Count <= 0 then
        return 
    end

    local tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end
    local currentCellCategry = tempDeleteData.m_ItemCategry
    local currentCellType = tempDeleteData.m_ItemType
    if currentCellCategry == 1 and currentCellType == 2 then
        UIItemOperationUtils.UseSupplyItem(tempDeleteData.m_ItemID, this.PlayerHero.heroId, 1, 0)
    elseif currentCellCategry == 2 then
        UIItemOperationUtils.UseEquipmentItem(this.PlayerHero.heroId, tempDeleteData.m_ItemType, tempDeleteData.m_EquipUUID, 1, 0)
        PanelManager.Close(PanelId.WORKBENCH, nil)
        PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, tempDeleteData.m_ItemType)
    elseif currentCellCategry == 3 or currentCellCategry == 4 then     
        --还需要判断是否在家里,同boxPanel，偷懒
        PanelManager.Close(PanelId.WORKBENCH, nil)
        UIItemOperationUtils.UseFurnitureItem(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID)
    elseif currentCellCategry == 6 then
        local tempRelatedItemConfig = UnityClassUtils.ItemConfig.GetConfig(tempDeleteData.m_ItemID)
        if nil == tempRelatedItemConfig then
            UnityClassUtils.LogUtils.Debug("[UIBagPanel] nil drawing related ID : "..tempRelatedItemConfig.BluePrintId)
            return
        end
        if tempDeleteData.m_ItemType ~= 7 then
            PanelManager.Close(PanelId.WORKBENCH, nil)
            PanelManager.CheckShow(PanelId.BLUEPRINT, {tempRelatedItemConfig.BluePrintId, true})
        else
            PanelManager.Close(PanelId.WORKBENCH, nil)
            PanelManager.CheckShow(PanelId.BLUEPRINT, tempRelatedItemConfig.BluePrintId)
        end
    end
end

function M.OnSplitButtonClick()
    if not this.IsBagCell or this.currentSelectCell == nil or not this.currentCellSplittable then
        return
    end
    local splitData = {}
    --这里的SplitNum有问题的，不过暂时放着不管
--    if this.IsBagCell then
        if UIItemOperationUtils.cellDatas.Count <= 0 then
            return
        end
        splitData = 
        {
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
            1,   --minNum
            UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCount,     --maxNum
            math.ceil(UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCount / 2),     --primaryNum
            EventConstants.MESSAGE_WORKBENCH_SPLIT
        }
--    else
--        local selectItemID, selectLimitedNum, itemPos = this.GetProductCellInfo(this.currentCellID)
--        --偷懒不做nil判断了啊(null:明明是我先的)
--        if (selectItemID == nil) then
--            return
--        end
--        local itemConfig = UnityClassUtils.ItemConfig.GetConfig(selectItemID)
--        if (itemConfig == nil) then
--            return
--        end
--        local tempItemIcon = itemConfig.Id
--        splitData = 
--        {
--            tempItemIcon,--UnityClassUtils.ItemConfig.GetConfig(tonumber(this.cellDatas [this.currentCellID - 1].m_ItemID)).Icon,
--            1,   --minNum
--            selectLimitedNum,     --maxNum
--            math.ceil(selectLimitedNum / 2),     --primaryNum
--            EventConstants.MESSAGE_WORKBENCH_SPLIT
--        }
--    end
    PanelManager.CheckShow(PanelId.SPLITDIALOG, splitData)
end

function M.SplitItemCallback(msg)
    if not this.IsBagCell or UIItemOperationUtils.cellDatas.Count <= 0 then
        return
    end

    local tempItemID = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID --只是变量太长了
    local tempItemCount = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCount

    local isSameItem = false
    local tempTotleNum = 0
    local tempMoveCellID = 0     --物品要移动到的cell
    local tempValidItem = false         --物品必须在formula表里，且位置对应

    if this.workBenchType == 1 or this.workBenchType == 2 then
        for i = 1, #this.formulaTable do 
            if tempItemID == this.formulaTable[i].Raw then
                tempMoveCellID = 1
                tempValidItem = true
            end
        end
        if tempValidItem then
            if this.furnitureData.m_FirstItemID == tempItemID then
                isSameItem = true
            end
            tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
        end

        if tempMoveCellID == 0 and this.workBenchType == 2 then
            for i = 1, #this.formulaTable do
                if tempItemID == this.formulaTable[i].Support then
                    tempMoveCellID = 2
                    tempValidItem = true
                end
            end
            if tempValidItem then
                if this.furnitureData.m_SecondItemID == tempItemID then
                    isSameItem = true
                end
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_SecondItemCount, 
                    tempItemCount, this.furnitureConfig.SupportUplimit, isSameItem)
            end
        end
    elseif this.workBenchType == 3 then
        local isFuel = UnityClassUtils.FurnitureMgr.Instance:CheckIsWorkBenchFuel(this.furnitureData, tempItemID)
        if isFuel == true then
            tempMoveCellID = 2
            tempValidItem = true
            if this.furnitureData.m_SecondItemID == tempItemID then
                isSameItem = true
            end
            tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_SecondItemCount, 
                tempItemCount, this.furnitureConfig.SupportUplimit, isSameItem)
        else
            if this.furnitureData.m_FirstItemID == tempItemID then
                tempMoveCellID = 1
                tempValidItem = true
                isSameItem = true
            end

            if tempValidItem ~= true then
                for i = 1, #this.formulaTable do 
                    if tempItemID == this.formulaTable[i].Raw then
                        tempMoveCellID = 1
                        tempValidItem = true
                        break
                    end
                end
            end
            
            if tempValidItem then
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                    tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
            end
        end
    elseif this.workBenchType == 4 then
        local isFuel = UnityClassUtils.FurnitureMgr.Instance:CheckIsWorkBenchFuel(this.furnitureData, tempItemID)
        if isFuel == true then
            tempMoveCellID = 2
            tempValidItem = true
            if this.furnitureData.m_SecondItemID == tempItemID then
                isSameItem = true
            end
            tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_SecondItemCount, 
                tempItemCount, this.furnitureConfig.SupportUplimit, isSameItem)
        else
            if this.furnitureData.m_FirstItemID == tempItemID then
                tempMoveCellID = 1
                tempValidItem = true
                isSameItem = true
                tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                    tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
            end

            if tempValidItem ~= true then
                if this.furnitureData.m_ThirdItemID == tempItemID then
                    tempMoveCellID = 3
                    tempValidItem = true
                    isSameItem = true
                    tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_ThirdItemCount, 
                        tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                end
            end

            if tempValidItem ~= true then
                if this.furnitureData.m_FourthItemID == tempItemID then
                    tempMoveCellID = 4
                    tempValidItem = true
                    isSameItem = true
                    tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FourthItemCount, 
                        tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                end
            end

            if tempValidItem ~= true then
                if this.furnitureData.m_FifthItemID == tempItemID then
                    tempMoveCellID = 5
                    tempValidItem = true
                    isSameItem = true
                    tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FifthItemCount, 
                        tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                end
            end

            if tempValidItem ~= true then
                local isRaw = false
                
                for i = 1, #this.formulaTable do 
                    if tempItemID == this.formulaTable[i].Raw then
                        isRaw = true
                        break
                    end
                end

                if isRaw ~= true then
                    for i = 1, #this.formulaTable do 
                        if tempItemID == this.formulaTable[i].Raw2 then
                            isRaw = true
                            break
                        end
                    end
                end

                if isRaw ~= true then
                    for i = 1, #this.formulaTable do 
                        if tempItemID == this.formulaTable[i].Raw3 then
                            isRaw = true
                            break
                        end
                    end
                end

                if isRaw ~= true then
                    for i = 1, #this.formulaTable do 
                        if tempItemID == this.formulaTable[i].Raw4 then
                            isRaw = true
                            break
                        end
                    end
                end

                if isRaw == true then
                    if this.furnitureData.m_FirstItemID <= 0 then
                        tempMoveCellID = 1
                        tempValidItem = true
                        tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FirstItemCount, 
                            tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                    end

                    if tempValidItem ~= true then
                        if this.furnitureData.m_ThirdItemID <= 0 then
                            tempMoveCellID = 3
                            tempValidItem = true
                            tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_ThirdItemCount, 
                                tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                        end
                    end

                    if tempValidItem ~= true then
                        if this.furnitureData.m_FourthItemID <= 0 then
                            tempMoveCellID = 4
                            tempValidItem = true
                            tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FourthItemCount, 
                                tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                        end
                    end

                    if tempValidItem ~= true then
                        if this.furnitureData.m_FifthItemID <= 0 then
                            tempMoveCellID = 5
                            tempValidItem = true
                            tempTotleNum = UIItemOperationUtils.WorkbenchMoveNumCal(this.furnitureData.m_FifthItemCount, 
                                tempItemCount, this.furnitureConfig.RawUplimit, isSameItem)
                        end
                    end
                end
            end
        end
    end

    if not tempValidItem then
        --等窗口/提示
    end
    if tempTotleNum > 0 and tempValidItem then
        UnityClassUtils.LogUtils.Debug("!!!!!!")
        if tempTotleNum > msg.Body then
            tempTotleNum = msg.Body
        end
        UnityClassUtils.FurnitureMgr.Instance:ChangeWorkbenchItem(this.furnitureID, tempItemID, 
            tempTotleNum, tempMoveCellID, 1)
    end
--    else
--        local selectString = ""
--        local selectLimitedNum = 0
--        local itemPos = 1
--        if this.currentCellID == 1 then
--            itemPos = 1
--            selectString = this.furnitureData.inItem1
--            selectLimitedNum = this.furnitureData.m_FirstItemCount
--        else
--            if this.currentCellID == 2 then
--                if this.workBenchType == 2 then
--                    itemPos = 2
--                    selectString = this.furnitureData.inItem2
--                    selectLimitedNum = this.furnitureData.m_SecondItemCount
--                else
--                    itemPos = 3
--                    selectString = this.furnitureData.outItem
--                    selectLimitedNum = this.furnitureData.m_ProductItemCount
--                end
--            else
--                if this.currentCellID == 3 then
--                    itemPos = 3
--                    selectString = this.furnitureData.outItem
--                    selectLimitedNum = this.furnitureData.m_ProductItemCount
--                end
--            end
--        end
--        local tempParsedData = UnityClassUtils.StrSplit(selectString, ",")
--        if selectLimitedNum >= msg.Body then
--            UnityClassUtils.FurnitureMgr.Instance:ChangeWorkbenchItem(this.furnitureID, tonumber(tempParsedData[1]), msg.Body, itemPos, 2)
--        end
--    end
end

function M.OnDestroyButtonClick()
    UnityClassUtils.LogUtils.Debug("destroy")
    if this.currentSelectCell == nil or not this.IsBagCell or nil == UIItemOperationUtils.cellDatas or UIItemOperationUtils.cellDatas.Count <= 0 then
        return
    end

    local deleteData = 
    {
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemID,
        1,   --minNum
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCount,     --maxNum
        UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1].m_ItemCount, --primaryNum
        EventConstants.MESSAGE_DELETE_ITEM,
        false
    }
    PanelManager.CheckShow(PanelId.SPLITDIALOG, deleteData)
end

function M.DeleteItemCallback(msg)

    if (not this.IsBagCell
        or UIItemOperationUtils.cellDatas == nil
        or UIItemOperationUtils.cellDatas.Count == 0
        or this.currentCellID == nil
        or this.currentCellID < 0) then
        return
    end

    local tempDeleteData = UIItemOperationUtils.cellDatas[this.GetCurrentCellID() - 1]
    if tempDeleteData == nil then
        UnityClassUtils.LogUtils.Debug("[UIBagPanel] Error no match data of ID : "..(this.currentCellID - 1))
        return
    end

    if(UnityClassUtils.IsItemUseUUID(tempDeleteData)) then
        if tempDeleteData.m_EquipUUID > 0 then
            UIItemOperationUtils.DeleteItem(tempDeleteData.m_EquipUUID, msg.Body, tempDeleteData.m_ItemCategry, 1, 0)
        end
    else
        UIItemOperationUtils.DeleteItem(tempDeleteData.m_ItemID, msg.Body, tempDeleteData.m_ItemCategry, 1, 0)
    end
    this.ShowTaskItemState()
end

local function InitFormulaPanel(fCellID)
    this.currentFormulaDialogID = tonumber(fCellID)
    local numID = tonumber(fCellID)

    local tempProductData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[numID].ProductId)
    if this.workBenchType == 4 then
        this.fourFormulaMaterialIconMap[1].spriteName = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[numID].Raw).Icon
        this.fourFormulaMaterialNumMap[1].text = this.formulaTable[numID].Num
        this.fourFormulaMaterialIconMap[2].spriteName = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[numID].Raw2).Icon
        this.fourFormulaMaterialNumMap[2].text = this.formulaTable[numID].Num2
        this.fourFormulaMaterialIconMap[3].spriteName = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[numID].Raw3).Icon
        this.fourFormulaMaterialNumMap[3].text = this.formulaTable[numID].Num3
        this.fourFormulaMaterialIconMap[4].spriteName = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[numID].Raw4).Icon
        this.fourFormulaMaterialNumMap[4].text = this.formulaTable[numID].Num4
        
        this.fourFormulaTitle.text = UnityClassUtils.LanguageString.GetLang(tempProductData.Name)
        this.fourFormulaProductIcon.spriteName = tempProductData.Icon
        this.fourFormulaProductNum.text = this.formulaTable[numID].ProductNum
    else
        this.formulaMaterialIcon.spriteName = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[numID].Raw).Icon
        this.formulaMaterialNum.text = this.formulaTable[numID].Num

        this.formulaTitle.text = UnityClassUtils.LanguageString.GetLang(tempProductData.Name)
        this.formulaProductIcon.spriteName = tempProductData.Icon
        this.formulaProductNum.text = this.formulaTable[numID].ProductNum
    end
end

function M.OnFormulaItemClick(msg)
    --msg.target.name
    local tempFormulaItemData = UnityClassUtils.StrSplit(msg.target.name, "_")
    InitFormulaPanel(tempFormulaItemData[2])
    
    if this.workBenchType == 1 then
--        this.formulaSupportIcon.gameObject:SetActive(false)
        this.formulaStripIcon.spriteName = this.STRIP_DEFAULT_SPRITE_NAME
        this.formulaStripIcon:MakePixelPerfect()
        
        this.formulaObj:SetActive(true)
        this.fourFormulaObj:SetActive(false)
    elseif this.workBenchType == 2 or this.workBenchType == 3 then
--        this.formulaSupportIcon.spriteName = this.furnitureConfig.FuelIcon
--        this.formulaSupportIcon.gameObject:SetActive(true)
        this.formulaStripIcon.spriteName = this.furnitureConfig.FuelIcon
        this.formulaStripIcon:MakePixelPerfect()

        this.formulaObj:SetActive(true)
        this.fourFormulaObj:SetActive(false)
    elseif this.workBenchType == 4 then
--        for i = 1, 4 do
--            this.fourFormulaSupportIconMap[i].spriteName = this.furnitureConfig.FuelIcon
--        end
        this.fourFormulaStripIcon.spriteName = this.furnitureConfig.FuelIcon
        
        this.formulaObj:SetActive(false)
        this.fourFormulaObj:SetActive(true)
    end
end

function M.ShowMaterialTips(msg)
    local tempTipsData = nil
    if this.workBenchType == 4 then
        local tempIndex = tonumber(UnityClassUtils.StrSplit(msg.target.name, "_")[2])
        if tempIndex == 1 then
            tempTipsData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[this.currentFormulaDialogID].Raw)
        elseif tempIndex == 2 then
            tempTipsData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[this.currentFormulaDialogID].Raw2)
        elseif tempIndex == 3 then
            tempTipsData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[this.currentFormulaDialogID].Raw3)
        elseif tempIndex == 4 then
            tempTipsData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[this.currentFormulaDialogID].Raw4)
        end
    else
        tempTipsData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[this.currentFormulaDialogID].Raw)
    end
    if tempTipsData ~= nil then
        local tempTipsCell =  msg.target.gameObject:GetComponent(typeof(UISprite))
        PanelManager.CheckShow(PanelId.TIPS, {tempTipsData.Id, tempTipsCell.transform.position, 
            tempTipsCell.width, tempTipsCell.height})
    end
end

function M.ShowProductTips(msg)
    local tempTipsData = UnityClassUtils.ItemConfig.GetConfig(this.formulaTable[this.currentFormulaDialogID].ProductId)
    local tempTipsCell =  msg.target.gameObject:GetComponent(typeof(UISprite))
    PanelManager.CheckShow(PanelId.TIPS, {tempTipsData.Id, tempTipsCell.transform.position,
    tempTipsCell.width, tempTipsCell.height})
end

function M.OnFormulaCloseClick(msg)
    this.formulaObj:SetActive(false)
    this.fourFormulaObj:SetActive(false)
end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        PanelManager.Close(PanelId.WORKBENCH)
    end
end

function M.OnCloseMessage(msg)
    if (this.furnitureID ~= nil and this.furnitureID == msg.data) then
        this.OnCloseButtonClick()
    end
end

function M.GetCurrentCellID()
    return UnityClassUtils.GetMaxCount(this.currentCellID, UIItemOperationUtils.cellDatas)
end

function M.ShowTaskItemState()
    this.resourceGo:SetActive(false)
	this.fireGo:SetActive(false)
	local currentGuide = GuideController:GetCurrentGuideData()
	if currentGuide~=nil and currentGuide.guideConfigId~=0 then
		--UnityClassUtils.LogUtils.Warn("zyc currentGuide.guideConfigId is "..currentGuide.guideConfigId)
		local guideConfig = GuideConfig.GetConfig(currentGuide.guideConfigId)
		if guideConfig~=nil then
			if  guideConfig.Instruct==3 and guideConfig.InstructParameter~=nil and guideConfig.InstructParameter~="" then
				local tab=UnityClassUtils.StrSplit(guideConfig.InstructParameter, ";")
				this.resourceId=tonumber(tab[1])
				this.fireId=tonumber(tab[2])
				
                if this.resourceId~=0 and this.fireId~=0 then

                    local hasResource = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(this.resourceId, 1)
                    local hasfire = UnityClassUtils.PlayerItemMgr.Instance:CheckBagHaveItem(this.fireId, 1)
					this.resourceGo:SetActive(hasResource)
					this.fireGo:SetActive(hasfire)
				end
				--UnityClassUtils.LogUtils.Warn("zyc this.resourceId is "..this.resourceId)
				--UnityClassUtils.LogUtils.Warn("zyc this.fireId is "..this.fireId)
			end
		end
	end
end

return UIWorkBenchPanel