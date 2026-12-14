local UIUtils = require("ZG3/Utils/UIUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local TimeUtils = ZG3.Utils.TimeUtils
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized

local PetExpeditionPanel = 
{
    DefaulePetIconName = "Pet_Choice",
    -- 1:MissionGrid 2:ExpeditionPanel 3:PetChoiceGrid
    CurChildPanelIndex = 0,
    MaxPetFeatureCount = 5,
    CurChoosePetGridIndex = 0,
    DISP_MAX_CELL_NUM = 6,
}

local M = PetExpeditionPanel
local this = PetExpeditionPanel

function M.Awake(go)
    this.obj = go

    this.HungryvalueLabel = UIUtils.FindChildComponent(go, "interfacetop/RoleStatus/HungryBG/HungryvalueLabel", UILabel)
    this.ThirstyvalueLabel = UIUtils.FindChildComponent(go, "interfacetop/RoleStatus/ThirstyBG/ThirstyvalueLabel", UILabel)
    this.HpvalueLabel = UIUtils.FindChildComponent(go, "interfacetop/RoleStatus/HpBG/HpvalueLabel", UILabel)
    this.MoneyLabel = UIUtils.FindChildComponent(go, "interfacetop/ZGoldBG/Label", UILabel)

    this.TaskItemUIMap = {}
    this.MissionGrid = UIUtils.FindChildComponent(go, "PetBG/TaskPanel/MissionGrid", UIGrid)
    this.MissionTemplate = UIUtils.FindChildGo(go, "Multiplexing/MissionBG")

    this.CurPetTaskConfigId = 0
    this.ExpeditionPanel = UIUtils.FindChildGo(go, "PetBG/ExpeditionPanel")
    this.FeaturesIconGrid = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/ExpeditionBG/FeaturesIcon", UIGrid)
    this.PetChoose1 = UIUtils.FindChildGo(go, "PetBG/ExpeditionPanel/ExpeditionBG/PetBG01")
    this.PetChoose2 = UIUtils.FindChildGo(go, "PetBG/ExpeditionPanel/ExpeditionBG/PetBG02")
    this.TaskSchedulePanel = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/ExpeditionBG/ExpeditionInstructionsBG/Panel", UIPanel)
    this.TaskScheduleLabel = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/ExpeditionBG/ExpeditionInstructionsBG/Panel/Label", UILabel)
    this.SuccessRateLabel = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/ExpeditionBG/SuccessRateLabel/PercentLabel", UILabel)
    this.TimeLabel = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/ExpeditionBG/Success/TimeLabel", UILabel)
    this.SuccessIcon = UIUtils.FindChildGo(go, "PetBG/ExpeditionPanel/ExpeditionBG/Success/SuccessIcon")
    this.GreatSuccessIcon = UIUtils.FindChildGo(go, "PetBG/ExpeditionPanel/ExpeditionBG/Success/GreatSuccessIcon")
    this.GoToBtnLabel = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/GoBtn/GoLabel", UILabel)
    this.NeedDiamond = UIUtils.FindChildGo(go, "PetBG/ExpeditionPanel/GoBtn/needDiamond")
    this.NeedDiamondCountLbl = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/GoBtn/needDiamond/diaCount", UILabel)
    this.RewardLabel = UIUtils.FindChildComponent(go, "PetBG/ExpeditionPanel/Reward/RewardLabel", UILabel)
    this.RewardGrid = UIUtils.FindChildGo(go, "PetBG/ExpeditionPanel/Reward/Grid")
    this.RewardCellObj = {}
    this.RewardCellBG = {}
    this.RewardCellIcon = {}
    this.RewardCellAboveIcon = {}
    this.RewardCellNumLabel = {}
    this.RewardCellLevelIcon = {}
    for i = 1, this.DISP_MAX_CELL_NUM do
        if this.RewardGrid.transform.childCount < i then
            break
        end
        local tempObj = this.RewardGrid.transform:GetChild(i - 1).gameObject
        table.insert(this.RewardCellObj, i, tempObj)
        table.insert(this.RewardCellBG, i, tempObj:GetComponent(typeof(UISprite)))
        table.insert(this.RewardCellIcon, i, UIUtils.FindChildComponent(tempObj, "PropIcon", UISprite))
        table.insert(this.RewardCellAboveIcon, i, UIUtils.FindChildComponent(tempObj, "PropIcon/AboveIcon", UISprite))
        table.insert(this.RewardCellNumLabel, i, UIUtils.FindChildComponent(tempObj, "NumberLabel", UILabel))
        table.insert(this.RewardCellLevelIcon, i, UIUtils.FindChildComponent(tempObj, "PropLevel", UISprite))
    end
    this.RewardCellMoreObj = UIUtils.FindChildGo(this.RewardGrid, "PropColumn_6/More")
    this.RewardCellMoreNumLabel = UIUtils.FindChildComponent(this.RewardCellMoreObj, "NumberLabel", UILabel)

    this.AllPetIdListData = nil
    this.PetChoiceItemUIMap = {}
    this.PetChoiceGrid = UIUtils.FindChildComponent(go, "PetBG/TaskPanel/PetChoiceGrid", UIGrid)
    this.PetChoiceTemplate = UIUtils.FindChildGo(go, "Multiplexing/PetChoiceBG")

    this.SummonPanel = UIUtils.FindChildGo(go, "PetBG/SummonPanel")
    this.SummonPet01 = UIUtils.FindChildComponent(go, "PetBG/SummonPanel/SummonBG/Pet01", UISprite)
    this.SummonPet02 = UIUtils.FindChildComponent(go, "PetBG/SummonPanel/SummonBG/Pet02", UISprite)
    this.SummonLabel = UIUtils.FindChildComponent(go, "PetBG/SummonPanel/SummonBG/desLabel", UILabel)

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ONE_PET_TASK_CLICK, this.OnOneTaskItemClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_CLOSE, this.OnReturnBtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_ADD_1, this.OnAddPet1BtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_ADD_2, this.OnAddPet2BtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_GO_TO_CLICK, this.OnGoToBtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_CHOOSE_PET, this.OnChoosePetClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_SUMMON_CONFIRM, this.OnSummonConfirmClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_PANEL_SUMMON_CLOSE, this.OnSummonCloseClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_ONE_PET_TASK_UPDATE, this.RefreshOneTask)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_ONE_PET_TASK_COUNT_DOWN, this.RefreshOneTaskCountDown)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_TASK_REWARD_CLICK, this.OnRewardClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_UPDATE_STATE, this.UpdateRoleStatus)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_TAB_MONEY, this.OnShopMoneyButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_GOLD_CHANGE, this.OnGoldUpdate)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_PET_BAG_FEATURE_CLICK, this.OnFeatureClick)
end

function M.Initialize()
    
end

function M.OnShow(msg)
    this.InitMissionGrid()
    this.InitPetChoiceGrid()
    this.PlayerHero = UnityClassUtils.HeroMgr.Instance:GetHero(ConfigIdConstants.Config_Current_HeroId)
    this.UpdateRoleStatus()
    this.OnGoldUpdate()

    if msg.Body == nil then
        return
    end

    local chooseTaskId = tonumber(msg.Body)
    this.ChooseOneTaskItem(chooseTaskId)
    local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.CurPetTaskConfigId)
    if state == 1 then
        this.OpenSummonPanel()
    end
end

function M.Start()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

function M.OnClose()
    
end

function M.OnDestroy()
    UnityClassUtils.GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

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

function M.RefreshOneTask(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    local taskCfgId = tonumber(msg.Body)
    this.RefreshOneMission(taskCfgId, true)
    if this.ExpeditionPanel.activeSelf == true and this.CurChildPanelIndex == 2 and this.CurPetTaskConfigId == taskCfgId then
        this.RefreshExpeditionPanel(taskCfgId, true)
    end
end

function M.RefreshOneTaskCountDown(msg)
    if msg == nil or msg.Body == nil then
        return
    end

    local taskCfgId = tonumber(msg.Body)
    this.RefreshOneMission(taskCfgId, false)
    if this.ExpeditionPanel.activeSelf == true and this.CurChildPanelIndex == 2 and this.CurPetTaskConfigId == taskCfgId then
        this.RefreshExpeditionPanel(taskCfgId, false)
    end
end

function M.InitMissionGrid()
    this.TaskItemUIMap = {}
    if this.MissionGrid.gameObject.activeSelf == false then
        this.MissionGrid.gameObject:SetActive(true)
    end
    this.CurChildPanelIndex = 1
    local taskList = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskConfigIdList()
    for i = 0, taskList.Count - 1 do
        local taskItemUI = NGUITools.AddChild(this.MissionGrid.gameObject, this.MissionTemplate)
        this.TaskItemUIMap[taskList[i]] = taskItemUI
        taskItemUI.name = tostring(taskList[i])
        this.RefreshOneMission(taskList[i], true)
    end
    this.MissionGrid:Reposition()
end

function M.RefreshOneMission(taskConfigId, isInit)
    local oneTaskItemUI = this.TaskItemUIMap[taskConfigId]
    if oneTaskItemUI == nil then
        return
    end

    local cfg = UnityClassUtils.PetTaskConfig.GetConfig(taskConfigId)
    if cfg == nil then
        return
    end

    if oneTaskItemUI.activeSelf == false then
        oneTaskItemUI:SetActive(true)
    end

    local taskData = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskByConfigId(taskConfigId)
    local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(taskConfigId)
    local timeLabel = UIUtils.FindChildComponent(oneTaskItemUI, "timeLabel", UILabel)

    if isInit == true then
        local titleText = UIUtils.FindChildComponent(oneTaskItemUI, "titleLabel", UILabel)
        titleText.text = UnityClassUtils.LanguageString.GetLang(cfg.Name)
        local iconSprite = UIUtils.FindChildComponent(oneTaskItemUI, "AreaIcon", UISprite)
        iconSprite.spriteName = cfg.TaskIcon
        local clickTipLabel = UIUtils.FindChildComponent(oneTaskItemUI, "clickTipLabel", UILabel)
        local PetChoice01 = UIUtils.FindChildComponent(oneTaskItemUI, "PetChoice01", UISprite)
        local PetChoice02 = UIUtils.FindChildComponent(oneTaskItemUI, "PetChoice02", UISprite)
        if state == 0 then
            if timeLabel.gameObject.activeSelf == true then
                timeLabel.gameObject:SetActive(false)
            end
            if clickTipLabel.gameObject.activeSelf == false then
                clickTipLabel.gameObject:SetActive(true)
            end
        else
            if timeLabel.gameObject.activeSelf == false then
                timeLabel.gameObject:SetActive(true)
            end
            if clickTipLabel.gameObject.activeSelf == true then
                clickTipLabel.gameObject:SetActive(false)
            end
        end
        if taskData == nil then
            PetChoice01.spriteName = this.DefaulePetIconName
            PetChoice02.spriteName = this.DefaulePetIconName
        else
            local petList = taskData.petConfigIdList
            if petList.Count >= 1 and petList[0] > 0 then
                local enemyCfg = UnityClassUtils.EnemyConfig.GetConfig(petList[0])
                if enemyCfg ~= nil then
                    PetChoice01.spriteName = enemyCfg.PetIcon
                end
            else
                PetChoice01.spriteName = this.DefaulePetIconName
            end
            if petList.Count >= 2 and petList[1] > 0 then
                local enemyCfg = UnityClassUtils.EnemyConfig.GetConfig(petList[1])
                if enemyCfg ~= nil then
                    PetChoice02.spriteName = enemyCfg.PetIcon
                end
            else
                PetChoice02.spriteName = this.DefaulePetIconName
            end
        end
    end

    if taskData == nil then
        return
    end

    if state == 1 then
        local leftTime = TimeUtils.GetTimeSymbolDesc(UnityClassUtils.PetTaskMgr.Instance:GetTaskLeftTime(taskConfigId))
        timeLabel.text = UnityClassUtils.LanguageString.GetLang("1001569", leftTime)
    elseif state == 2 then
        timeLabel.text = UnityClassUtils.LanguageString.GetLang("1001551")
    end
end

function M.RefreshExpeditionPanel(configId, isInit)
    if this.ExpeditionPanel.activeSelf == false then
        return
    end

    local taskData = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskByConfigId(configId)
    local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(configId)

    if isInit then
        this.CurChildPanelIndex = 2
        this.CurPetTaskConfigId = configId
        
        local cfg = UnityClassUtils.PetTaskConfig.GetConfig(configId)
        if cfg == nil then
            return
        end

        local featuresList = UnityClassUtils.PetTaskMgr.Instance:GetTaskFeaturesByCfgId(configId)
        for i = 1, this.MaxPetFeatureCount do
            local tempFeature = UIUtils.FindChildGo(this.FeaturesIconGrid.gameObject, tostring(i))
            if featuresList:Contains(i) then
                if tempFeature.activeSelf == false then
                    tempFeature:SetActive(true)
                end
            else
                if tempFeature.activeSelf == true then
                    tempFeature:SetActive(false)
                end
            end
        end
        this.FeaturesIconGrid:Reposition()

        if taskData == nil then
            this.SetChoosedPet(this.PetChoose1, 0)
            this.SetChoosedPet(this.PetChoose2, 0)
        else
            local petList = taskData.petConfigIdList
            if petList.Count >= 1 and petList[0] > 0 then
                this.SetChoosedPet(this.PetChoose1, petList[0])
            else
                this.SetChoosedPet(this.PetChoose1, 0)
            end
            if petList.Count >= 2 and petList[1] > 0 then
                this.SetChoosedPet(this.PetChoose2, petList[1])
            else
                this.SetChoosedPet(this.PetChoose2, 0)
            end
        end

        if taskData == nil then
            this.SuccessRateLabel.text = "0%"
        else
            local rate1 = 0
            local rate2 = 0
            if taskData.petConfigIdList.Count >= 1 then
                rate1 = UnityClassUtils.PetTaskMgr.Instance:GetTaskCompleteRate(configId, taskData.petConfigIdList[0])
            end
            if taskData.petConfigIdList.Count >= 2 then
                rate2 = UnityClassUtils.PetTaskMgr.Instance:GetTaskCompleteRate(configId, taskData.petConfigIdList[1])
            end
            this.SuccessRateLabel.text = tostring(rate1 + rate2) .. "%"
        end

        if state == 0 then
            this.GoToBtnLabel.text = UnityClassUtils.LanguageString.GetLang("1001545")
            if this.NeedDiamond.activeSelf == true then
                this.NeedDiamond:SetActive(false)
            end
            if this.SuccessIcon.activeSelf == true then
                this.SuccessIcon:SetActive(false)
            end
            if this.GreatSuccessIcon.activeSelf == true then
                this.GreatSuccessIcon:SetActive(false)
            end
            local needTime = TimeUtils.GetTimeSymbolDesc(cfg.Time)
            this.TimeLabel.text = UnityClassUtils.LanguageString.GetLang("1001544") .. needTime
        elseif state == 1 then
            this.GoToBtnLabel.text = UnityClassUtils.LanguageString.GetLang("1001546")
            if this.NeedDiamond.activeSelf == false then
                this.NeedDiamond:SetActive(true)
            end
            if this.SuccessIcon.activeSelf == true then
                this.SuccessIcon:SetActive(false)
            end
            if this.GreatSuccessIcon.activeSelf == true then
                this.GreatSuccessIcon:SetActive(false)
            end
        elseif state == 2 then
            this.GoToBtnLabel.text = UnityClassUtils.LanguageString.GetLang("1001552")
            if this.NeedDiamond.activeSelf == true then
                this.NeedDiamond:SetActive(false)
            end
            if taskData ~= nil then
                if taskData.resultState == 2 then
                    if this.GreatSuccessIcon.activeSelf == false then
                        this.GreatSuccessIcon:SetActive(true)
                    end
                else
                    if this.GreatSuccessIcon.activeSelf == true then
                        this.GreatSuccessIcon:SetActive(false)
                    end
                end
                if taskData.resultState == 1 then
                    if this.SuccessIcon.activeSelf == false then
                        this.SuccessIcon:SetActive(true)
                    end
                else
                    if this.SuccessIcon.activeSelf == true then
                        this.SuccessIcon:SetActive(false)
                    end
                end
            end
            this.TimeLabel.text = UnityClassUtils.LanguageString.GetLang("1001551")
        end
        this.TaskScheduleLabel.text = UnityClassUtils.PetTaskMgr.Instance:GetTaskScheduleStr(configId)
        if this.TaskScheduleLabel.height > this.TaskSchedulePanel.finalClipRegion.w then
            local posY = this.TaskScheduleLabel.height - this.TaskSchedulePanel.finalClipRegion.w
            this.TaskSchedulePanel.transform.localPosition = Vector3.New(0, posY, 0)
            this.TaskSchedulePanel.clipOffset = Vector3.New(0, - posY, 0)
        else
            this.TaskSchedulePanel.transform.localPosition = Vector3.zero
            this.TaskSchedulePanel.clipOffset = Vector3.zero
        end
        if state == 0 then
            this.RewardLabel.text = UnityClassUtils.LanguageString.GetLang("1001547")
        else
            this.RewardLabel.text = UnityClassUtils.LanguageString.GetLang("1001548")
        end
        local rewardStr = UnityClassUtils.PetTaskMgr.Instance:GetRewardListStr(configId)
        this.rewardItemData = UnityClassUtils.StrSplit(rewardStr, ";")
        this.InitRewardGrid()
    end

    if state == 1 then
        local leftTime = TimeUtils.GetTimeSymbolDesc(UnityClassUtils.PetTaskMgr.Instance:GetTaskLeftTime(configId))
        this.TimeLabel.text = UnityClassUtils.LanguageString.GetLang("1001569", leftTime)
        this.NeedDiamondCountLbl.text = "X" .. tostring(UnityClassUtils.PetTaskMgr.Instance:GetNeedDiamondCount(configId))
    end
end

function M.SetChoosedPet(choosedPetGo, petId)
    local addIcon = UIUtils.FindChildGo(choosedPetGo, "PetAdd")
    local petIconSprite = UIUtils.FindChildComponent(choosedPetGo, "PetIcon", UISprite)
    if petId > 0 then
        if addIcon.activeSelf == true then
            addIcon:SetActive(false)
        end
        if petIconSprite.gameObject.activeSelf == false then
            petIconSprite.gameObject:SetActive(true)
        end
        local enemyCfg = UnityClassUtils.EnemyConfig.GetConfig(petId)
        if enemyCfg ~= nil then
            petIconSprite.spriteName = enemyCfg.PetIcon
        end
    else
        if addIcon.activeSelf == false then
            addIcon:SetActive(true)
        end
        if petIconSprite.gameObject.activeSelf == true then
            petIconSprite.gameObject:SetActive(false)
        end
    end
end

function M.InitRewardGrid()
    for i = 1, this.DISP_MAX_CELL_NUM do
        if i <= #this.rewardItemData then
            if i ~= this.DISP_MAX_CELL_NUM or #this.rewardItemData == this.DISP_MAX_CELL_NUM then
                this.RewardCellBG[i].color = UnityClassUtils.ColorWhite
                local tempItemID = UnityClassUtils.StrSplit(this.rewardItemData[i], ",")
                local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tonumber(tempItemID[1]))
                UnityClassUtils.SetSprite(this.RewardCellIcon[i], tempItemConfig.Id)
                if tempItemConfig.Categry == 6 then
                    UnityClassUtils.SetSprite(this.RewardCellAboveIcon[i], tempItemConfig.RelatedId)
                else
                    this.RewardCellAboveIcon[i].spriteName = ""
                end

                if tempItemConfig.Categry == 2 then
                    this.RewardCellNumLabel[i].text = "1"
                else
                    this.RewardCellNumLabel[i].text = tempItemID[2]
                end
                this.RewardCellLevelIcon[i].spriteName = ""
                if i == this.DISP_MAX_CELL_NUM then
                    if nil ~= this.RewardCellMoreObj and this.RewardCellMoreObj.activeSelf then
                        this.RewardCellMoreObj:SetActive(false)
                    end
                    this.RewardCellMoreNumLabel.text = ""
                end
            else
                this.RewardCellBG[i].color = UnityClassUtils.ColorBagEmpty
                this.RewardCellIcon[i].spriteName = ""
                this.RewardCellAboveIcon[i].spriteName = ""
                this.RewardCellNumLabel[i].text = ""
                this.RewardCellLevelIcon[i].spriteName = ""
                if nil ~= this.RewardCellMoreObj and not this.RewardCellMoreObj.activeSelf then
                    this.RewardCellMoreObj:SetActive(true)
                end
                this.RewardCellMoreNumLabel.text = #this.rewardItemData - this.DISP_MAX_CELL_NUM + 1
            end
        else
            this.RewardCellBG[i].color = UnityClassUtils.ColorBagEmpty
            this.RewardCellIcon[i].spriteName = ""
            this.RewardCellAboveIcon[i].spriteName = ""
            this.RewardCellNumLabel[i].text = ""
            this.RewardCellLevelIcon[i].spriteName = ""
            if i == this.DISP_MAX_CELL_NUM then
                if nil ~= this.RewardCellMoreObj and this.RewardCellMoreObj.activeSelf then
                    this.RewardCellMoreObj:SetActive(false)
                end
                this.RewardCellMoreNumLabel.text = ""
            end
        end
    end
end

function M.InitPetChoiceGrid()
    this.PetChoiceItemUIMap = {}
    this.AllPetIdListData = UnityClassUtils.PetMgr.Instance:GetAllMyPetId()
    if this.AllPetIdListData.Count <= 0 then
        return
    end

    for i = 0, this.AllPetIdListData.Count - 1 do
        local petItemUI = NGUITools.AddChild(this.PetChoiceGrid.gameObject, this.PetChoiceTemplate)
        this.PetChoiceItemUIMap[this.AllPetIdListData[i]] = petItemUI
        petItemUI.name = tostring(this.AllPetIdListData[i])
        this.RefreshOnePetChoice(this.AllPetIdListData[i], true)
    end
    this.PetChoiceGrid:Reposition()
end

function M.RefreshAllPetChoice(gridIndex)
    if this.AllPetIdListData == nil or this.AllPetIdListData.Count <= 0 then
        return
    end

    if this.PetChoiceGrid.gameObject.activeSelf == false then
        this.PetChoiceGrid.gameObject:SetActive(true)
    end

    this.CurChoosePetGridIndex = gridIndex

    local taskData = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskByConfigId(this.CurPetTaskConfigId)
    for i = 0, this.AllPetIdListData.Count - 1 do
        local petCfgId = this.AllPetIdListData[i]
        local onePetItemUI = this.PetChoiceItemUIMap[petCfgId]
        if onePetItemUI ~= nil then
            if taskData ~= nil and taskData.petConfigIdList:Contains(petCfgId) and taskData.petConfigIdList[gridIndex] ~= petCfgId then
                if onePetItemUI.activeSelf == true then
                    onePetItemUI:SetActive(false)
                end
            else
                if onePetItemUI.activeSelf == false then
                    onePetItemUI:SetActive(true)
                end
                this.RefreshOnePetChoice(petCfgId, false)
            end
        end
    end
    this.PetChoiceGrid:Reposition()
end

function M.RefreshOnePetChoice(petCfgId, isInit)
    local onePetItemUI = this.PetChoiceItemUIMap[petCfgId]
    if onePetItemUI == nil then
        return
    end

    local cfg = UnityClassUtils.EnemyConfig.GetConfig(petCfgId)
    if cfg == nil then
        return
    end

    local petData = UnityClassUtils.PetMgr.Instance:GetMyPet(petCfgId)
    if petData == nil then
        return
    end

    if onePetItemUI.activeSelf == false then
        onePetItemUI:SetActive(true)
    end

    local PetFeaturesGird = UIUtils.FindChildComponent(onePetItemUI, "PetFeatures", UIGrid)
    if isInit then
        local PetIcon = UIUtils.FindChildComponent(onePetItemUI, "PetIcon", UISprite)
        PetIcon.spriteName = cfg.PetIcon
        local PetNameLabel = UIUtils.FindChildComponent(onePetItemUI, "PetNameLabel", UILabel)
        local petTypeStr = UnityClassUtils.LanguageString.GetLang(cfg.Name)
        PetNameLabel.text = UnityClassUtils.LanguageString.GetLang("1001570", petData.name, petTypeStr)
        local petFeatureList = UnityClassUtils.PetTaskMgr.Instance:GetPetFeaturesByCfgId(petCfgId, true)
        for i = 1, this.MaxPetFeatureCount do
            local oneFeatureUI = UIUtils.FindChildGo(PetFeaturesGird.gameObject, tostring(i))
            if petFeatureList:Contains(i) then
                if oneFeatureUI.activeSelf == false then
                    oneFeatureUI:SetActive(true)
                end
            else
                if oneFeatureUI.activeSelf == true then
                    oneFeatureUI:SetActive(false)
                end
            end
        end
        PetFeaturesGird:Reposition()
        local hungryLabel = UIUtils.FindChildComponent(onePetItemUI, "HungerIcon/StarvationLabel", UILabel)
        hungryLabel.text = petData.hunger .. "/" .. petData:getMaxHungry(0)
    else
        local taskFeatureList = UnityClassUtils.PetTaskMgr.Instance:GetTaskFeaturesByCfgId(this.CurPetTaskConfigId)
        for i = 1, this.MaxPetFeatureCount do
            local oneFeatureChooseUI = UIUtils.FindChildGo(PetFeaturesGird.gameObject, tostring(i) .. "/FeaturesChoice")
            if taskFeatureList:Contains(i) then
                if oneFeatureChooseUI.activeSelf == false then
                    oneFeatureChooseUI:SetActive(true)
                end
            else
                if oneFeatureChooseUI.activeSelf == true then
                    oneFeatureChooseUI:SetActive(false)
                end
            end
        end
        local successRateLbl = UIUtils.FindChildComponent(onePetItemUI, "SuccessRateLabel", UILabel)
        local successRate = UnityClassUtils.PetTaskMgr.Instance:GetTaskCompleteRate(this.CurPetTaskConfigId, petCfgId)
        successRateLbl.text = tostring(successRate) .. "%"
        local SuccessRise = UIUtils.FindChildGo(onePetItemUI, "SuccessRateLabel/SuccessRise")
        if successRate > cfg.PetTaskProb / 100 then
            if SuccessRise.activeSelf == false then
                SuccessRise:SetActive(true)
            end
        else
            if SuccessRise.activeSelf == true then
                SuccessRise:SetActive(false)
            end
        end
        local selectBtnLbl = UIUtils.FindChildComponent(onePetItemUI, "SelectBtn/Label", UILabel)
        local taskData = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskByConfigId(this.CurPetTaskConfigId)
        if taskData ~= nil and taskData.petConfigIdList:Contains(petCfgId) then
            selectBtnLbl.text = UnityClassUtils.LanguageString.GetLang("1001572")
        else
            selectBtnLbl.text = UnityClassUtils.LanguageString.GetLang("1001568")
        end
        local selectBtnSprite = UIUtils.FindChildComponent(onePetItemUI, "SelectBtn", UISprite)
        local FightBG = UIUtils.FindChildGo(onePetItemUI, "PetIcon/FightBG")
        local FightLabel = UIUtils.FindChildComponent(onePetItemUI, "PetIcon/FightBG/FightLabel", UILabel)
        if petData.state == 2 then
            selectBtnSprite.spriteName = "Bag_Btn_Grey02"
            if FightBG.activeSelf == false then
                FightBG:SetActive(true)
            end
            FightLabel.text = UnityClassUtils.LanguageString.GetLang("1001585")
        elseif petData.state == 3 then
            selectBtnSprite.spriteName = "Bag_Btn_Grey02"
            if FightBG.activeSelf == false then
                FightBG:SetActive(true)
            end
            FightLabel.text = UnityClassUtils.LanguageString.GetLang("1001584")
        else
            selectBtnSprite.spriteName = "Bag_Btn_Blue"
            if FightBG.activeSelf == true then
                FightBG:SetActive(false)
            end
        end
    end
end

function M.OpenSummonPanel()
    local taskData = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskByConfigId(this.CurPetTaskConfigId)
    if taskData == nil then
        return
    end

    if this.SummonPanel.activeSelf == false then
        this.SummonPanel:SetActive(true)
    end

    local petList = taskData.petConfigIdList
    local petCount = 0
    local petName1 = ""
    local petType1 = ""
    local petName2 = ""
    local petType2 = ""
    if petList.Count >= 1 and petList[0] > 0 then
        local enemyCfg = UnityClassUtils.EnemyConfig.GetConfig(petList[0])
        if enemyCfg ~= nil then
            this.SummonPet01.spriteName = enemyCfg.PetIcon
            local petData = UnityClassUtils.PetMgr.Instance:GetMyPet(enemyCfg.Id)
            if petData ~= nil then
                petCount = petCount + 1
                petName1 = petData.name
                petType1 = UnityClassUtils.LanguageString.GetLang(enemyCfg.Name)
            end
        end
    else
        this.SummonPet01.spriteName = this.DefaulePetIconName
    end
    if petList.Count >= 2 and petList[1] > 0 then
        local enemyCfg = UnityClassUtils.EnemyConfig.GetConfig(petList[1])
        if enemyCfg ~= nil then
            this.SummonPet02.spriteName = enemyCfg.PetIcon
            local petData = UnityClassUtils.PetMgr.Instance:GetMyPet(enemyCfg.Id)
            if petData ~= nil then
                petCount = petCount + 1
                if petCount == 1 then
                    petName1 = petData.name
                    petType1 = UnityClassUtils.LanguageString.GetLang(enemyCfg.Name)
                elseif petCount == 2 then
                    petName2 = petData.name
                    petType2 = UnityClassUtils.LanguageString.GetLang(enemyCfg.Name)
                end
            end
        end
    else
        this.SummonPet02.spriteName = this.DefaulePetIconName
    end

    local needDiamond = UnityClassUtils.PetTaskMgr.Instance:GetNeedDiamondCount(this.CurPetTaskConfigId)
    local leftTimes = UnityClassUtils.PetTaskMgr.Instance.CurDayLeftCallBackTimes
    if petCount == 1 then
        this.SummonLabel.text = UnityClassUtils.LanguageString.GetLang("1001554", tostring(needDiamond), petName1, petType1, tostring(leftTimes))
    elseif petCount == 2 then
        this.SummonLabel.text = UnityClassUtils.LanguageString.GetLang("1001553", tostring(needDiamond), petName1, petType1, petName2, petType2, tostring(leftTimes))
    end
end

function M.OnOneTaskItemClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    this.ChooseOneTaskItem(tonumber(msg.target.name))
end

function M.ChooseOneTaskItem(taskCfgId)
    this.MissionGrid.gameObject:SetActive(false)
    this.ExpeditionPanel:SetActive(true)
    this.RefreshExpeditionPanel(taskCfgId, true)
end

function M.OnReturnBtnClick()
    if this.CurChildPanelIndex == 3 then
        this.PetChoiceGrid.gameObject:SetActive(false)
        this.ExpeditionPanel:SetActive(true)
        this.RefreshExpeditionPanel(this.CurPetTaskConfigId, true)
    elseif this.CurChildPanelIndex == 2 then
        this.MissionGrid.gameObject:SetActive(true)
        this.ExpeditionPanel:SetActive(false)
        this.CurChildPanelIndex = 1
    else
        PanelManager.Close(PanelId.PET_EXPEDITION_PANEL, nil)
        UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL);
    end
end

function M.OnAddPet1BtnClick()
    local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.CurPetTaskConfigId)
    if state ~= 0 then
        return
    end
    
    this.ExpeditionPanel:SetActive(false)
    this.CurChildPanelIndex = 3
    this.RefreshAllPetChoice(0)
end

function M.OnAddPet2BtnClick()
    local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.CurPetTaskConfigId)
    if state ~= 0 then
        return
    end
    
    this.ExpeditionPanel:SetActive(false)
    this.CurChildPanelIndex = 3
    this.RefreshAllPetChoice(1)
end

function M.OnGoToBtnClick()
    local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.CurPetTaskConfigId)
    if state == 0 then
        local gotState = UnityClassUtils.PetTaskMgr.Instance:SendPetTaskRequest(2, this.CurPetTaskConfigId, 0, 0)
        if gotState == 3 then
            local msgContent = UnityClassUtils.LanguageString.GetLang("1001653")
            UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        elseif gotState == 4 then
            local msgContent = UnityClassUtils.LanguageString.GetLang("1001654")
            UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        end
    elseif state == 1 then
        this.OpenSummonPanel()
    elseif state == 2 then
        UnityClassUtils.PetTaskMgr.Instance:SendPetTaskRequest(4, this.CurPetTaskConfigId, 0, 0)
    end
end

function M.OnChoosePetClick(msg)
    local petCfgId = tonumber(msg.target.name)
    local cfg = UnityClassUtils.EnemyConfig.GetConfig(petCfgId)
    if cfg == nil then
        return
    end

    local petData = UnityClassUtils.PetMgr.Instance:GetMyPet(petCfgId)
    if petData == nil then
        return
    end

    if petData.state ~= 1 then
        if petData.state == 2 then
            local msgContent = UnityClassUtils.LanguageString.GetLang("1001651")
            UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        elseif petData.state == 3 then
            local msgContent = UnityClassUtils.LanguageString.GetLang("1001652")
            UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        end
        return
    end

    local isAdd = true
    local taskData = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskByConfigId(this.CurPetTaskConfigId)
    if taskData ~= nil and taskData.petConfigIdList:Contains(petCfgId) then
        isAdd = false
    else
        isAdd = true
    end

    if isAdd == true then
        UnityClassUtils.PetTaskMgr.Instance:SendPetTaskRequest(1, this.CurPetTaskConfigId, this.CurChoosePetGridIndex, petCfgId)
    else
        UnityClassUtils.PetTaskMgr.Instance:SendPetTaskRequest(5, this.CurPetTaskConfigId, this.CurChoosePetGridIndex, petCfgId)
    end
    this.OnReturnBtnClick()
end

function M.OnSummonConfirmClick()
    local state = UnityClassUtils.PetTaskMgr.Instance:SendPetTaskRequest(3, this.CurPetTaskConfigId, 0, 0)
    if state == 1 then  --次数不足
        local msgContent = UnityClassUtils.LanguageString.GetLang("1001650")
        UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
    elseif state == 2 then  --钻石不足
        local msgContent = UnityClassUtils.LanguageString.GetLang("1001012")
        UnityClassUtils.GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
    end
    this.OnSummonCloseClick()
end

function M.OnSummonCloseClick()
    if this.SummonPanel.activeSelf == true then
        this.SummonPanel:SetActive(false)
    end
end

function M.OnRewardClick()
    if this.DISP_MAX_CELL_NUM < #this.rewardItemData then
        local state = UnityClassUtils.PetTaskMgr.Instance:GetPetTaskState(this.CurPetTaskConfigId)
        local rewardStr = UnityClassUtils.PetTaskMgr.Instance:GetRewardListStr(this.CurPetTaskConfigId)
        if state == 0 then
            PanelManager.CheckShow(PanelId.SHOP_MORE, { 1, "1001547", rewardStr })
        else
            PanelManager.CheckShow(PanelId.SHOP_MORE, { 1, "1001548", rewardStr })
        end
    end
end

function M.OnShopMoneyButtonClick()
    if not UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        PanelManager.CheckShow(PanelId.SHOP_MAIN, 3)
        PanelManager.Close(PanelId.PET_EXPEDITION_PANEL, nil)
    end
end

function M.OnFeatureClick(msg)
    if msg == nil or msg.target == nil then
        return
    end

    PanelManager.CheckShow(PanelId.TIPS, { tonumber(msg.target.name), msg.target.transform.position, msg.target:GetComponent(typeof(UIWidget)).width, msg.target:GetComponent(typeof(UIWidget)).height})
end

return PetExpeditionPanel