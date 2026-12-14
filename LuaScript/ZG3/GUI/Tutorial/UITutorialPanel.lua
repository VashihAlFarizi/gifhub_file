local EventConstants = require("ZG3/Constants/EventConstants")
local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local GuiUtils = ZG3.Utils.GuiUtils
local TutorialState = ZG3.Tutorial.TutorialState


local UITutorialPanel = {
    ARRAW_OFFSET_Y = 70,
    ARRAW_SCALE_RATE = 100,
    DESC_BELOW_POS_Y = 0,
    DESC_ABOVE_POS_Y = 150,
    UICAMERA_SIZE = 1,

    m_CurrentObjectName = {},--List<string>
    m_CompleteData = {},--string[]
    m_StepData = nil, --TutorialStepConfig
    m_TutorialStep = nil, --TutorialStep


    deltaHeartBeat = 0,
    HEART_BEAT_STEP = 0.2,
    isHeartBeating = false,
}

local M = UITutorialPanel
local this = UITutorialPanel

--Properties
function M.m_TutorialID()
    if nil == this.m_TutorialStep then
        return -1
    end
    return this.m_TutorialStep:GetTutorialID()
end

function M.m_StepID()
    if nil == this.m_TutorialStep then
        return -1
    end
    return this.m_TutorialStep:GetStepID()
end

function M.m_TutorialState()
    if nil == this.m_TutorialStep then
        return nil
    end
    return this.m_TutorialStep:GetTutorialState()
end
--end


function M.Awake(go)
    this.obj = go

--Mask
    this.m_TutorialMask = UIUtils.FindChildGo(go, "Background", ZG3.Tutorial.TutorialMask)
    this.m_TutorialMask = this.m_TutorialMask:GetComponent(typeof(ZG3.Tutorial.TutorialMask))
--Desc
--[[
    this.LeftDescription = UIUtils.FindChildGo(go, "LabelPage")
    this.LeftDescriptionLabel = UIUtils.FindChildComponent(go, "Background", UILabel)
    this.RightDescription = UIUtils.FindChildGo(go, "LabelPage")
    this.RightDescriptionLabel = UIUtils.FindChildComponent(go, "Background", UILabel)
]] 

--Arraw
    this.FirstArraw = UIUtils.FindChildGo(go, "Arraws/ArrawObject_0")
    this.SecondArraw = UIUtils.FindChildGo(go, "Arraws/ArrawObject_1")

    local luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    --PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLOSE_SHOP_MAIN, this.OnCloseButtonClick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.BC_MESSAGE_TUTORIAL_EVENTTRIGGER, this.OnEventTrigger)
end

function M.Initialize()

end

--msg.Body = TutorialStep
function M.OnShow(msg)
    if UIItemOperationUtils.UIRoot ~= nil then
        this.ARRAW_OFFSET_Y = UIItemOperationUtils.UIRootScale * 70--MYGameEntry.UI.InstanceRoot.parent.localScale.y * 70
    else
        this.ARRAW_OFFSET_Y = 0.002666667 * 70
    end
    --这货是Key！！
    this.m_TutorialStep = msg.Body
    --先不管，之后再说
    --InvokeRepeating("HeartBeatUpdate", 0, 0.2f)
    this.isHeartBeating = true
    this.m_TutorialMask:RegisterEvent(this.OnButtonClicked, this.OnCancleClicked, this.OnDragEnd)
end

function M.Start()

end

function M.Update()
    if this.isHeartBeating then
        if this.deltaHeartBeat < this.HEART_BEAT_STEP then
            this.deltaHeartBeat = this.deltaHeartBeat + Time.deltaTime
        else
            this.deltaHeartBeat = this.deltaHeartBeat - this.HEART_BEAT_STEP
            this.HeartBeatUpdate()
        end
    end
end

function M.OnDestroy()
    --CancelInvoke("HeartBeatUpdate")
    this.isHeartBeating = false
    this.m_TutorialMask:UnRegisterEvent()
    this.m_TutorialStep = nil
    this.m_StepData = nil
end



function M.OnRegistTutorialStep(step)
    this.m_TutorialStep = step
end

function M.OnInitTutorial()
    this.m_StepData = UnityClassUtils.TutorialStepConfig.GetConfig(this.m_StepID())
    this.m_CompleteData = UnityClassUtils.StrSplit(this.m_StepData.CompleteModel, ';')
    if nil ~= this.m_TutorialStep then
        this.m_TutorialStep:OnInit()
    end
    this.m_CurrentObjectName = {}

    if nil ~= this.m_StepData.ControlName and "" ~= this.m_StepData.ControlName then
        this.m_CurrentObjectName = UnityClassUtils.StrSplit(this.m_StepData.ControlName, ';')
    end
    --m_LeftDescription.SetActive(false);
    --m_RightDescription.SetActive(false);

    
    this.m_TutorialMask:OnCancleEvent()
    if this.FirstArraw.activeSelf then
        this.FirstArraw:SetActive(false)
    end
    if this.SecondArraw.activeSelf then
        this.SecondArraw:SetActive(false)
    end
end

--MaskEvent
function M.OnButtonClicked()
--[[
//假设null != m_StepData。虽然代码逻辑确实不可能为null
            eClickModel completeModel = (eClickModel)int.Parse(m_CompleteData[0]);

            if (completeModel == eClickModel.Unlock)
            {
                InvokeRepeating("QueryUnlockCompleteMode", 0, 0.2f);
            }
            else if (completeModel == eClickModel.Buy)
            {
                InvokeRepeating("QueryBuyCompleteMode", 0, 0.2f);
            }
            else
]]
    this.TutorialStepFinished()
end

function M.OnCancleClicked()

end

function M.OnDragEnd()

end

function M.OnEventTrigger()
    this.OnButtonClicked()
end
--end

function M.TutorialStepFinished()
    this.m_TutorialState().State = TutorialState.eTutorialState.OnStepFinished
--[[
m_LeftDescription.SetActive(false);
            m_RightDescription.SetActive(false);
            m_TutorialMask.OnCancleEvent();
            for (int i = 0; i < m_Arraws.Count; i++)
            {
                if (m_Arraws[i].activeSelf)
                    m_Arraws[i].SetActive(false);
            }
]]
    this.m_StepData = nil
    UnityClassUtils.LogUtils.Debug("!!!!!!!!!!!!!!!!!")
    UnityClassUtils.LogUtils.Debug(this.m_TutorialStep)
    if nil ~= this.m_TutorialStep then
        this.m_TutorialStep:OnFinished()
    end
end

function M.HeartBeatUpdate()
    if nil == this.m_TutorialState() 
        or this.m_TutorialState().State ~= TutorialState.eTutorialState.OnStepWating then
        return
    end

    if 0 <= this.m_TutorialID() and 0 <= this.m_StepID() and nil == this.m_StepData then
        this.OnInitTutorial()
    end

    if nil ~= this.m_StepData then
        if #this.m_CurrentObjectName ~= 0 then
            if nil ~= UnityClassUtils.GameObject.Find(this.m_CurrentObjectName[1]) then
                this.OnButtonTutorial()
            else
                UnityClassUtils.LogUtils.Debug("[UITutorial] Waiting to find obj : "..this.m_StepData.ControlName)
            end
        else
            this.OnDescTutorial()
        end
    end
end

function M.OnButtonTutorial()
    local tempList = {}
    local tempFirst = nil --RectTransform

    for i = 1, #this.m_CurrentObjectName do
        while true do
            if not UnityClassUtils.GameObject.Find(this.m_CurrentObjectName[i]) then
                break
            end
            local tempObj = UnityClassUtils.GameObject.Find(this.m_CurrentObjectName[i]).transform
            if nil == tempObj then
                UnityClassUtils.LogUtils.Debug("[UITutorialPanel]Fail to find obj by name"..this.m_CurrentObjectName[i])
                break
            end
            if i == 1 then
                tempFirst = tempObj
            end
            table.insert(tempList, i, tempObj)
            local tempComponent = tempObj:GetComponent(typeof(UISprite))
            local tempOffSize = nil
            --默认距离0.1倍吧
            --暂时箭头大小是82, 122
            local tempMultiplying = 1.1 * UIItemOperationUtils.UIRootScale / 2
            if nil ~= tempComponent then
                tempOffSize = Vector2.New((tempComponent.width + 82) * tempMultiplying, 
                    (tempComponent.height + 122) * tempMultiplying)
            else
                tempComponent = tempObj:GetComponent(typeof(UnityEngine.BoxCollider))
                if nil ~= tempComponent then
                    tempOffSize = Vector2.New((tempComponent.size.x + 82) * tempMultiplying, 
                        (tempComponent.size.y + 122) * tempMultiplying)
                end
            end
            if nil ~= tempOffSize then
                if i == 1 then
                    this.FirstArraw.transform.position = 
                        Vector3.New(tempObj.position.x, tempObj.position.y + tempOffSize.y, tempObj.position.z)
                    --this.FirstArraw.transform:SetPositionX(tempObj.position.x)
                    --this.FirstArraw.transform:SetPositionY(tempObj.position.y + tempOffSize.y)
                    this.FirstArraw:SetActive(true)
                elseif i == 2 then
                    this.SecondArraw.transform.position = 
                        Vector3.New(tempObj.position.x, tempObj.position.y + tempOffSize.y, tempObj.position.z)
                    --this.SecondArraw.transform:SetPositionX(tempObj.position.x)
                    --this.SecondArraw.transform:SetPositionY(tempObj.position.y + tempOffSize.y)
                    this.SecondArraw:SetActive(true)
                end
            end
            --可以对部分步骤做额外处理
            --if m_StepID == 1111 then
            --end

            break
        end
    end
    this.m_CompleteData = UnityClassUtils.StrSplit(this.m_StepData.CompleteModel, ';')
    if #this.m_CompleteData <= 0 then
        UnityClassUtils.LogUtils.Debug("[UITutorial] error tutorial step data : "..this.m_StepData.Id)
        return
    end

    --报错，说没有实例化，看不懂
    this.m_TutorialMask:InitMasks(tonumber(this.m_CompleteData[1]), tempList)
    if not this.m_StepData.HasMask then
        this.m_TutorialMask:HideMask()
    end

    --这里缺个Description
    --[[
    if (!string.IsNullOrEmpty(m_StepData.Description))
            {
                if (null != first)
                {
                    GameObject currentDesc = null;
                    if (first.position.x < 0)
                    {
                        m_RightDescription.SetActive(true);
                        currentDesc = m_RightDescription;
                        m_RightDescriptionText.text = "2";//MYGameEntry.Localization.GetString(m_StepData.Description);
                    }
                    else
                    {
                        m_LeftDescription.SetActive(true);
                        currentDesc = m_LeftDescription;
                        m_LeftDescriptionText.text = "2";//MYGameEntry.Localization.GetString(m_StepData.Description);
                    }

                    if (first.position.y > -0.3f && first.position.y < 0.5f && m_StepID != 12)
                        currentDesc.transform.SetLocalPositionY(DESC_ABOVE_POS_Y);
                    else
                        currentDesc.transform.SetLocalPositionY(DESC_BELOW_POS_Y);
                }
                else
                    return;
            }
            ]]

    this.m_TutorialState().State = TutorialState.eTutorialState.OnStepProcessing
    if null ~= this.m_TutorialStep then
        this.m_TutorialStep:OnStart()
    end
end

function M.OnDescTutorial()
    this.m_TutorialMask:InitMask(null, 2)
    --这里却个Description位置和内容
    --[[
    local tempCurrentText --Text
            switch (m_StepData.character_location)
            {
                case 1:
                    m_LeftDescription.gameObject.SetActive(true);
                    m_LeftDescription.transform.SetLocalPositionY(DESC_BELOW_POS_Y);
                    currentText = m_LeftDescriptionText;
                    break;
                case 2:
                    m_RightDescription.gameObject.SetActive(true);
                    m_RightDescription.transform.SetLocalPositionY(DESC_BELOW_POS_Y);
                    currentText = m_RightDescriptionText;
                    break;
                case 3:
                    m_LeftDescription.gameObject.SetActive(true);
                    m_LeftDescription.transform.SetLocalPositionY(DESC_ABOVE_POS_Y);
                    currentText = m_LeftDescriptionText;
                    break;
                case 4:
                    m_RightDescription.gameObject.SetActive(true);
                    m_RightDescription.transform.SetLocalPositionY(DESC_ABOVE_POS_Y);
                    currentText = m_RightDescriptionText;
                    break;
            }
            currentText.text = "3";// MYGameEntry.Localization.GetString(m_StepData.Description);
]]
    this.m_TutorialState().State = TutorialState.eTutorialState.OnStepProcessing
    if null ~= this.m_TutorialStep then
        this.m_TutorialStep:OnStart()
    end
end

return UITutorialPanel