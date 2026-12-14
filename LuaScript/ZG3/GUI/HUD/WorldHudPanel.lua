local UIUtils = require("ZG3/Utils/UIUtils")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local GuiUtils = ZG3.Utils.GuiUtils
local Utils = require("ZG3/Utils/Utils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local RaidConfig = LTConfig.RaidConfig
local ColorUtils = ZG3.Utils.ColorUtils
local ColorConfig = LTConfig.ColorConfig
local TargetPosition = ZG3.GUI.HUD.TargetPosition
local RaidType = LT.Game.RaidType
local GameObject = UnityEngine.GameObject
local HUDLayout = ZG3.GUI.HUD.HUDLayout
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local WorldCityType = ZG3.World.CITY_TYPE
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance
local GameDataMgr = ZG3.Engine.GameDataMgr.Instance
local LanguageString = ZG3.Language.LanguageString
local TimeUtils = ZG3.Utils.TimeUtils
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local GuiMgr = ZG3.GUI.GuiMgr
local MsgType = ZG3.GUI.BubbleMsg.BubbleMsgPanel.MsgType
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")

--以后世界得循环利用了

local WorldHudPanel = 
{
    --data
    itemDict = {},
    otherPlayerPosDic = {},
    lastShowEnterButtonName = nil,
    scaleAnimDict = {},
    alphaAnimDict = {},
    bossParticleEffect = {},
}
local this = WorldHudPanel

function WorldHudPanel.Awake(go)
    this.transform = go.transform

    this.lastChoosedRaidName = ""

    --模版
    this.MyHomeTemplate = UIUtils.FindChildGo(go, "MyHomeTemplate")
    this.OtherHomeTemplate = UIUtils.FindChildGo(go, "OtherHomeTemplate")
    this.ResourcePointTemplate = UIUtils.FindChildGo(go, "ResourcePointTemplate")
    this.PvpTemplate = UIUtils.FindChildGo(go, "PvpTemplate")
    this.SevenDayCountDownTemplate = UIUtils.FindChildGo(go, "SevenDaysCountDown")
    this.sevenDayHudHaveInit = false
    this.ResourcesCollectionTemplate = UIUtils.FindChildGo(go, "ResourcesCollectionTemplate")
    
    this.MyHome = UIUtils.FindChildGo(go, "MyHome")
    this.MyLocation = UIUtils.FindChildGo(go, "MyLocation")
    this.SevenDay = UIUtils.FindChildGo(go, "SevenDay")

    this.CurrentPos = UIUtils.FindChildGo(go, "CurrentPos")
    this.SpeedButton = UIUtils.FindChildGo(go, "SpeedButton")
    this.MotorSpeedButton = UIUtils.FindChildGo(go, "MotorSpeedButton")
    this.OtherPlayerPosTemplate = UIUtils.FindChildGo(go, "OtherPlayerPos")

    -- 僵尸来袭
    this.ZombieAttackTemplate = UIUtils.FindChildGo(go, "ZombieAttackTemplate")
    this.ZombieHomeTemplate = UIUtils.FindChildGo(go, "ZombieHomeTemplate")

    LuaUIMgr.worldHudPanel = this

    --事件监听,比如到达了某个副本
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_GOTO_SCENE, this.OnEnterSceneClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_MOVE_TO_HOME, this.OnMoveToHomeClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_MOVE_TO_MY_LOCATION, this.OnMoveToMyLocationClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_MOVE_TO_SEVENDAY, this.OnMoveToSevenDayClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_SPPED_MOVE, this.OnSpeedMoveClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_MOTOR_SPPED_MOVE, this.OnMotorSpeedMoveClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FR_WALK, this.OnWalkButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FR_RUN, this.OnRunButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FR_MOTOR, this.OnMotorButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FR_DETAIL, this.OnDetailButtonClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FR_SHOW_BLUEPRINT, this.CheckShowBluePrint)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FR_STOP_ARRIVE, this.OnStopArriveBtnClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_FR_ENTER_CLAN, this.OnEnterClanBtnClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_OPEN_ZOMBIE_TIP, this.OnOpenZombieTipClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHOW_MANDATORY_PANEL, this.OnOpenMandatoryPanel)
    
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_ENTER_CLAN_STATE_UPDATE, this.OnEnterClanStateUpdate)
end

function WorldHudPanel.OnDestroy()
    this.lastChoosedRaidName = ""
    LuaUIMgr.worldHudPanel = nil
end

function WorldHudPanel.AddWorldHud(name)
    local worldCity = WorldMapMgr:GetWorldCity(name)
    if (worldCity == nil) then
        return
    end

    local cityType = tonumber(worldCity.cityType)
    local raidConfig = RaidConfig.GetConfig(worldCity.raidId)
    if (raidConfig == nil) then
        return
    end

    local newTemplate
    if (cityType == WorldCityType.CITY_TYPE_PLAYER) then
        local playerId = tostring(worldCity.playerId)
        if (playerId == tostring(LuaDataMgr.gameDataMgr.Instance.myId)) then
            newTemplate = NGUITools.AddChild(this.transform.gameObject, this.MyHomeTemplate)
        else
            newTemplate = NGUITools.AddChild(this.transform.gameObject, this.OtherHomeTemplate)

            local Map_Label = UIUtils.FindChildComponent(newTemplate, "choosed/OtherHome/EnterLabel", UILabel)
            Map_Label.text = WorldMapMgr:GetNeighborName(worldCity.raidId)
        end
    elseif (cityType == WorldCityType.CITY_TYPE_RAID or cityType == WorldCityType.CITY_TYPE_TIMING) then
        if raidConfig.RaidType == RaidType.Pvp then
            newTemplate = NGUITools.AddChild(this.transform.gameObject, this.PvpTemplate)
            local Map_Label_Up = UIUtils.FindChildComponent(newTemplate, "unChoosed/Map_res/PvpLabel", UILabel)
            Map_Label_Up.text = LanguageString.GetLang(raidConfig.Name)
        else
            newTemplate = NGUITools.AddChild(this.transform.gameObject, this.ResourcePointTemplate)
        end
        local Map_Icon = UIUtils.FindChildComponent(newTemplate, "unChoosed/Map_res", UISprite)
        Map_Icon.spriteName = raidConfig.Icon_top
        local Map_Icon_down = UIUtils.FindChildComponent(newTemplate, "choosed/Map_Icon", UISprite)
        Map_Icon_down.spriteName = raidConfig.Icon
        local Map_Label = UIUtils.FindChildComponent(newTemplate, "choosed/Map_Icon/Label", UILabel)
        Map_Label.text = LanguageString.GetLang(raidConfig.Name)

        local BossSprite = UIUtils.FindChildComponent(newTemplate, "choosed/Map_Details/Boss", UISprite)
        if BossSprite.gameObject.activeSelf ~= (raidConfig.IsBoss == true) then
            BossSprite.gameObject:SetActive(raidConfig.IsBoss == true)
        end

        if raidConfig.IsBoss == true then
            this.bossParticleEffect[name] = BossSprite.transform:GetChild(0)
        end
    end

    newTemplate.name = name
    newTemplate:SetActive(true)

    local targetPosition = newTemplate:GetComponent(typeof(TargetPosition))
    targetPosition.target = worldCity.cityTransform
    targetPosition.targetHeight = 0

    this.itemDict[name] = newTemplate

    this.UpdateWorldHud(name)

    local cityType = tonumber(worldCity.cityType)
    if (cityType ~= WorldCityType.CITY_TYPE_PLAYER) then
        if raidConfig.RaidType == RaidType.Pvp then
            this.UpdatePVPRaidTime(name, nil, nil)
        else
            this.OnTickWorldHud(name, nil)
            this.OnPickBodyWorldHudTick(name, nil)
        end
    end

    local currentRaidName = WorldMapMgr:GetCurrentCityName()
    local choosed = UIUtils.FindChildGo(newTemplate, "choosed")
    local unChoosed = UIUtils.FindChildGo(newTemplate, "unChoosed")

    local scaleAnim = choosed:AddComponent(typeof(TweenScale))
    scaleAnim.duration = 0.08
    scaleAnim.delay = 0
    scaleAnim.from = Vector3.zero
    scaleAnim.to = Vector3.one
    scaleAnim.enabled = false
    this.scaleAnimDict[name] = scaleAnim

    local alphaAnim = choosed:AddComponent(typeof(TweenAlpha))
    alphaAnim.duration = 0.08
    alphaAnim.delay = 0
    alphaAnim.from = 0
    alphaAnim.to = 1
    alphaAnim.enabled = false
    this.alphaAnimDict[name] = alphaAnim

    if currentRaidName == name then
--        choosed:SetActive(true)
        scaleAnim:PlayForward()
        if this.bossParticleEffect[name] ~= nil then
            this.bossParticleEffect[name].gameObject:SetActive(true)
        end
        alphaAnim:PlayForward()
        unChoosed:SetActive(false)
        this.lastChoosedRaidName = name

        worldCity:ShowSelectObj()
    else
--        choosed:SetActive(false)
        scaleAnim:PlayReverse()
        if this.bossParticleEffect[name] ~= nil then
            this.bossParticleEffect[name].gameObject:SetActive(false)
        end
        alphaAnim:PlayReverse()
        unChoosed:SetActive(true)

        worldCity:HideSelectObj()
    end

    return newTemplate
end

function WorldHudPanel.UpdateWorldHud(name)

    local worldHud = this.itemDict[name]
    if (worldHud == nil) then
        return
    end
    

    local worldCity = WorldMapMgr:GetWorldCity(name)
    if (worldCity == nil) then
        return
    end

    local CurrentRaid = UIUtils.FindChildGo(worldHud, "choosed/CurrentRaid")
    local OtherRaid = UIUtils.FindChildGo(worldHud, "choosed/OtherRaid")

    local currentCityName = WorldMapMgr:GetCurrentCityName()

--    local cityRaidId = worldCity.raidId

    --TODO:副本有额外信息需要显示
    -- local lastRaidId = LuaDataMgr.gameDataMgr.LastRaidId
    -- local buttonVisible = (lastRaidId == cityRaidId)

    local buttonVisible = (currentCityName == name)

    --自己的显示
--    local cityType = tonumber(worldCity.cityType)
--    if (cityType == WorldCityType.CITY_TYPE_PLAYER) then
--        -- if (cityRaidId == 0 or lastRaidId == 0) then
--        --     local playerId = tostring(worldCity.playerId)
--        --     if (playerId == tostring(LuaDataMgr.gameDataMgr.Instance.myId)) then
--        --         buttonVisible = true
--        --     end
--        -- end

--    elseif (cityType == WorldCityType.CITY_TYPE_RAID) then
--        --副本信息...
--    end

    
    CurrentRaid:SetActive(buttonVisible)
    OtherRaid:SetActive(not buttonVisible)

    local locationIconGo = UIUtils.FindChildGo(worldHud, "LocationIcon")
    if not buttonVisible then
        local walkTimeLabel = UIUtils.FindChildComponent(worldHud, "choosed/OtherRaid/Map_Walk/TimeBG/WalkTimeLabel", UILabel)
        local runTimeLabel = UIUtils.FindChildComponent(worldHud, "choosed/OtherRaid/Map_Run/TimeBG/RunTimeLabel", UILabel)
        local useEnergeLabel = UIUtils.FindChildComponent(worldHud, "choosed/OtherRaid/Map_Run/Run_Btn/RunconsumeLabel", UILabel)
        local motorTimeLabel = UIUtils.FindChildComponent(worldHud, "choosed/OtherRaid/Map_Motor/TimeBG/RunTimeLabel", UILabel)
        local useOilLabel = UIUtils.FindChildComponent(worldHud, "choosed/OtherRaid/Map_Motor/Run_Btn/RunconsumeLabel", UILabel)
        local data = WorldMapMgr:GetGotoRaidUseInfo(name)
        local useEnergy = data[0]
        local runTime = data[1]
        local walkTime = data[2]
        local useOil = data[3]
        local motorTime = data[4]
        runTimeLabel.text = TimeUtils.GetTimeDesc(runTime)
        walkTimeLabel.text = TimeUtils.GetTimeDesc(walkTime)
        useEnergeLabel.text = tostring(useEnergy)
        useOilLabel.text = tostring(useOil)
        motorTimeLabel.text = TimeUtils.GetTimeDesc(motorTime)

        local cityType = tonumber(worldCity.cityType)
        local playerId = tostring(worldCity.playerId)
        
        local walkBtnGo = UIUtils.FindChildGo(worldHud, "choosed/OtherRaid/Map_Walk")
        local runBtnGo = UIUtils.FindChildGo(worldHud, "choosed/OtherRaid/Map_Run")
        local motorBtnGo = UIUtils.FindChildGo(worldHud, "choosed/OtherRaid/Map_Motor")

        if (cityType ~= WorldCityType.CITY_TYPE_PLAYER) or (playerId ~= tostring(LuaDataMgr.gameDataMgr.Instance.myId)) then
            local stopRaidType, stopIndex, isOnlyVehicle = this.CheckCondition(name)
            local stopRaidGo = UIUtils.FindChildGo(worldHud, "choosed/OtherRaid/StopRaid")
            local stopRaidStateGo = UIUtils.FindChildGo(worldHud, "choosed/OtherRaid/StopRaid/FiveStates")
            local enterClanGo = UIUtils.FindChildGo(worldHud, "choosed/OtherRaid/EnterClan")
            if stopRaidType == "canGoTo" then
                if WorldMapMgr:CheckIsClanRaid(worldCity.raidId) == true and UnityClassUtils.ClanMgr.Instance.MyClanInfo == nil then
                    walkBtnGo:SetActive(false)
                    runBtnGo:SetActive(false)
                    motorBtnGo:SetActive(false)
                    stopRaidGo:SetActive(false)
                    enterClanGo:SetActive(true)
                else
                    walkBtnGo:SetActive(not isOnlyVehicle)
                    runBtnGo:SetActive(not isOnlyVehicle)
                    motorBtnGo:SetActive(UnityClassUtils.VehicleManager.Instance:CanWorldShowMotor())
                    stopRaidGo:SetActive(false)
                    enterClanGo:SetActive(false)
                end
            elseif stopRaidType == "needLevel" then
                walkBtnGo:SetActive(false)
                runBtnGo:SetActive(false)
                motorBtnGo:SetActive(false)
                stopRaidGo:SetActive(true)
                enterClanGo:SetActive(false)

                for i = 0, stopRaidStateGo.transform.childCount - 1 do
                    local childTrans = stopRaidStateGo.transform:GetChild(i)
                    if childTrans.name == "Level_Go_BG" then
                        childTrans.gameObject:SetActive(true)
                        local needLevelLabel = UIUtils.FindChildComponent(childTrans.gameObject, "Label", UILabel)
                        needLevelLabel.text = LanguageString.GetLang("1000174", tostring(stopIndex))
                    else
                        childTrans.gameObject:SetActive(false)
                    end
                end
            elseif stopRaidType == "needItem" then
                walkBtnGo:SetActive(false)
                runBtnGo:SetActive(false)
                motorBtnGo:SetActive(false)
                stopRaidGo:SetActive(true)
                enterClanGo:SetActive(false)

                for i = 0, stopRaidStateGo.transform.childCount - 1 do
                    local childTrans = stopRaidStateGo.transform:GetChild(i)
                    if childTrans.name == tostring(stopIndex) then
                        childTrans.gameObject:SetActive(true)
                    else
                        childTrans.gameObject:SetActive(false)
                    end
                end
            end
        else
            walkBtnGo:SetActive(true)
            runBtnGo:SetActive(true)
            motorBtnGo:SetActive(UnityClassUtils.VehicleManager.Instance:CanWorldShowMotor())
        end

        locationIconGo:SetActive(false)
    else
        locationIconGo:SetActive(true)
    end

    if (buttonVisible == true) then
        --重置上一个的状态
        if (this.lastShowEnterButtonName ~= nil and this.lastShowEnterButtonName ~= name) then
            this.UpdateWorldHud(this.lastShowEnterButtonName)
        end
        this.lastShowEnterButtonName = name
    end

end

function WorldHudPanel.ChoosedOneWorldHud(name,flag)
    if name == "" and this.lastChoosedRaidName == "" then
        return
    end

    local lastWorldHud = this.itemDict[this.lastChoosedRaidName]
    if (lastWorldHud ~= nil) then
        local choosed = UIUtils.FindChildGo(lastWorldHud, "choosed")
        local unChoosed = UIUtils.FindChildGo(lastWorldHud, "unChoosed")

--        choosed:SetActive(false)
        unChoosed:SetActive(true)

        local scaleAnim = this.scaleAnimDict[this.lastChoosedRaidName]
        if scaleAnim ~= nil then
            scaleAnim:PlayReverse()
        end
        if this.bossParticleEffect[this.lastChoosedRaidName] ~= nil then
            this.bossParticleEffect[this.lastChoosedRaidName].gameObject:SetActive(false)
        end
        local alphaAnim = this.alphaAnimDict[this.lastChoosedRaidName]
        if alphaAnim ~= nil then
            alphaAnim:PlayReverse()
        end     
    end

    local lastWorldCity = WorldMapMgr:GetWorldCity(this.lastChoosedRaidName)
    if lastWorldCity ~= nil then
        lastWorldCity:HideSelectObj()
    end
    this.lastChoosedRaidName = ""
    
    local worldHud = this.itemDict[name]
    if (worldHud ~= nil) then
        local choosed = UIUtils.FindChildGo(worldHud, "choosed")
        local unChoosed = UIUtils.FindChildGo(worldHud, "unChoosed")

--        choosed:SetActive(true)
        unChoosed:SetActive(false)

        local scaleAnim = this.scaleAnimDict[name]
        if scaleAnim ~= nil then
            scaleAnim:PlayForward()
        end
        if this.bossParticleEffect[name] ~= nil then
            this.bossParticleEffect[name].gameObject:SetActive(true)
        end
        local alphaAnim = this.alphaAnimDict[name]
        if alphaAnim ~= nil then
            alphaAnim:PlayForward()
        end
        if choosed~=nil and flag=="OnlySeeDetail" then
            choosed.transform:Find("OtherRaid/Map_Walk").gameObject:SetActive(false)
            choosed.transform:Find("OtherRaid/Map_Run").gameObject:SetActive(false)
            choosed.transform:Find("OtherRaid/Map_Motor").gameObject:SetActive(false)
        end

        this.lastChoosedRaidName = name
    end

    local worldCity = WorldMapMgr:GetWorldCity(name)
    if worldCity ~= nil then
        worldCity:ShowSelectObj()
    end
end

function WorldHudPanel.OnPickBodyWorldHudTick(name, timeStr)
    local worldHud = this.itemDict[name]
    if (worldHud == nil) then
        return
    end

    local Map_BodyCountDown = UIUtils.FindChildGo(worldHud, "Map_BodyCountDown")
    if (timeStr == nil) then
        if (Map_BodyCountDown.activeSelf) then
            Map_BodyCountDown:SetActive(false)
        end
        return
    end
    
    if (not Map_BodyCountDown.activeSelf) then
        Map_BodyCountDown:SetActive(true)
    end

    local timeLabel = UIUtils.FindChildComponent(Map_BodyCountDown, "Label", UILabel)
    timeLabel.text = timeStr
end

function WorldHudPanel.OnTickWorldHud(name, timeStr)
    local worldHud = this.itemDict[name]
    if (worldHud == nil) then
        return
    end

    local Map_CountDown = UIUtils.FindChildGo(worldHud, "Map_CountDown")
    if (timeStr == nil) then
        if (Map_CountDown.activeSelf) then
            Map_CountDown:SetActive(false)
        end
        return
    end
    
    if (not Map_CountDown.activeSelf) then
        Map_CountDown:SetActive(true)
    end

    local timeLabel = UIUtils.FindChildComponent(Map_CountDown, "Label", UILabel)
    timeLabel.text = timeStr
end

--隐藏当前所在的位置信息，可能显示加速按钮
function WorldHudPanel.HideCurrentRaidInfo(toCityTransform)

    local currentCityName = WorldMapMgr:GetCurrentCityName()
    if (currentCityName == nil) then
        UnityClassUtils.LogUtils.Debug("currentCityName == nil")
        return
    end

    local worldHud = this.itemDict[currentCityName]
    if (worldHud == nil) then
        UnityClassUtils.LogUtils.Debug("worldHud == nil")
        return
    end

    this.ChoosedOneWorldHud("")
    local locationIconGo = UIUtils.FindChildGo(worldHud, "LocationIcon")
    locationIconGo:SetActive(false)

    this.lastShowEnterButtonName = nil


    --设置加速按钮
    if (toCityTransform ~= nil) then
        this.SpeedButton:SetActive(true)
        local targetPosition = this.SpeedButton:GetComponent(typeof(TargetPosition))
        targetPosition.target = toCityTransform
        targetPosition.targetHeight = 0
        
        this.MotorSpeedButton:SetActive(UnityClassUtils.VehicleManager.Instance:CanWorldShowMotor())
        local motorTargetPosition = this.MotorSpeedButton:GetComponent(typeof(TargetPosition))
        motorTargetPosition.target = toCityTransform
        motorTargetPosition.targetHeight = -5
    else
        this.SpeedButton:SetActive(false)
        this.MotorSpeedButton:SetActive(false)
    end
end

function WorldHudPanel.RemoveWorldHud(name)
    local worldHud = this.itemDict[name]
    if (worldHud == nil) then
        return
    end

    GameObject.Destroy(worldHud)

    this.itemDict[name] = nil
    this.scaleAnimDict[name] = nil
    this.bossParticleEffect[name] = nil
    this.alphaAnimDict[name] = nil
end

function WorldHudPanel.OnEnterSceneClick(msg)

    local name = msg.target.name
    UnityClassUtils.LogUtils.Debug("OnEnterSceneClick:"..name)

    local worldHud = this.itemDict[name]
    if (worldHud == nil) then
        return
    end

    local worldCity = WorldMapMgr:GetWorldCity(name)
    if (worldCity == nil) then
        return
    end

    --副本和自己的肯定都可以对上，其他玩家逻辑还没定
    local cityRaidId = worldCity.raidId

    --副本为公会副本 且玩家已不在任何公会时
    if cityRaidId == UnityClassUtils.GameConfig.ClanRaidId and UnityClassUtils.ClanMgr.Instance.MyClanInfo == nil then
        this.OnEnterClanBtnClick()
        return
    end

    ZG3.Manager.RaidManager.Instance:TryEnterRaid(cityRaidId)
end

function WorldHudPanel.OnMoveToHomeClick(msg)
    --快速回家
    UnityClassUtils.LogUtils.Debug("OnMoveToHomeClick HUD")
    WorldMapMgr:QuickMoveToHome()
end

function WorldHudPanel.OnMoveToMyLocationClick(msg)
    --快速定位自己的当前位置
    UnityClassUtils.LogUtils.Debug("OnMoveToMyLocationClick HUD")
    WorldMapMgr:QuickMoveToCurrentPos()
end

function WorldHudPanel.OnMoveToSevenDayClick(msg)
    --快速定位7日位置
    UnityClassUtils.LogUtils.Debug("OnMoveToSevenDayClick HUD")
    WorldMapMgr:QuickMoveToSevenDay()
end

function WorldHudPanel.OnOpenZombieTipClick(msg)
    -- 弹出僵尸来袭tip
    -- GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    local str = UnityClassUtils.LanguageString.GetLang("1001200", tostring(WorldMapMgr.HomeEnemyNextCount))
    PanelManager.CheckShow(PanelId.MESSAGE_ZOMBIE_PANEL, { "1001124", str })
end


function WorldHudPanel.UpdateMyHomeArrow(showArrow, angle, crossPoint)

    if (this.MyHome.activeSelf ~= showArrow) then
        this.MyHome:SetActive(showArrow)
    end

    if (showArrow) then
        this.MyHome.transform.localPosition = crossPoint

        local rotation = Vector3.New(0,180,angle)
        this.MyHome.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)

        local myLocationIcon = UIUtils.FindChildGo(this.MyHome, "MyLocationIcon")
        myLocationIcon.transform.rotation = UnityEngine.Quaternion.identity
    end

end

function WorldHudPanel.UpdateMyLocationArrow(showArrow, angle, crossPoint)

    if (this.MyLocation.activeSelf ~= showArrow) then
        this.MyLocation:SetActive(showArrow)
    end

    if (showArrow) then
        this.MyLocation.transform.localPosition = crossPoint

        local rotation = Vector3.New(0,180,angle)
        this.MyLocation.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)

        local myLocationIcon = UIUtils.FindChildGo(this.MyLocation, "MyLocationIcon")
        myLocationIcon.transform.rotation = UnityEngine.Quaternion.identity
    end

end

function WorldHudPanel.UpdateSevenDayArrow(showArrow, angle, crossPoint)

    if (this.SevenDay.activeSelf ~= showArrow) then
        this.SevenDay:SetActive(showArrow)
    end

    if (showArrow) then
        this.SevenDay.transform.localPosition = crossPoint

        local rotation = Vector3.New(0,180,angle)
        this.SevenDay.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)

        local myLocationIcon = UIUtils.FindChildGo(this.SevenDay, "MyLocationIcon")
        myLocationIcon.transform.rotation = UnityEngine.Quaternion.identity
    end

end

function WorldHudPanel.UpdateCurrentPos(show, target, timeStr, walk2runEnergy, walk2motorOil)
    if (show) then
        local targetPosition = this.CurrentPos:GetComponent(typeof(TargetPosition))
        if targetPosition.target == nil then
            targetPosition.target = target
            targetPosition.targetHeight = 0
        end

        local runTimeLbl = UIUtils.FindChildComponent(this.CurrentPos, "RunTimeLbl", UILabel)
        runTimeLbl.text = timeStr

        this.walk2runCostVitality = walk2runEnergy
        this.walk2motorCostVitality = walk2motorOil

        if (walk2runEnergy > 0) then
            local runTimeLbl = UIUtils.FindChildComponent(this.SpeedButton, "SpeedButton/EnergyCost", UILabel)
            runTimeLbl.text = tostring(walk2runEnergy)
        else
            this.SpeedButton:SetActive(false)
        end

        if walk2motorOil ~= nil and walk2motorOil > 0 then
            local motorTimeLbl = UIUtils.FindChildComponent(this.MotorSpeedButton, "SpeedButton/EnergyCost", UILabel)
            motorTimeLbl.text = tostring(walk2motorOil)
        else
            this.MotorSpeedButton:SetActive(false)
        end
    else
        this.SpeedButton:SetActive(false)
        this.MotorSpeedButton:SetActive(false)
    end
    
    this.CurrentPos:SetActive(show)

end

function WorldHudPanel.OnSpeedMoveClick(msg)
    local currentEnergy = GameDataMgr.energyInfo.CurEnergy
    if this.walk2runCostVitality == nil or this.walk2runCostVitality <= 0 then
        return
    end
    if currentEnergy < this.walk2runCostVitality then
        PanelManager.CheckShow(PanelId.BUY_VITALITY)
        return
    end
    --walk 变成 run
    this.SpeedButton:SetActive(false)
    WorldMapMgr:ChangeGoToRaid(1)
end

function WorldHudPanel.OnMotorSpeedMoveClick(msg)
    local currentOil = UnityClassUtils.VehicleManager.Instance:GetVehicleOilByDBId(UnityClassUtils.VehicleManager.Instance.MyCurrentVehicleDBId)
    if this.walk2motorCostVitality == nil or this.walk2motorCostVitality <= 0 then
        return
    end
    if currentOil < this.walk2motorCostVitality then
        local msgContent = LanguageString.GetLang("1000376", LanguageString.GetLang("1001264"))
        GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        return
    end
    --walk 变成 motor
    this.MotorSpeedButton:SetActive(false)
    WorldMapMgr:ChangeGoToRaid(3)
end

function WorldHudPanel.OnWalkButtonClick(msg)
    local name = msg.target.name
    local worldCity = WorldMapMgr:GetWorldCity(name)
    if (worldCity == nil) then
        return
    end

--    local cityType = tonumber(worldCity.cityType)
--    if cityType == WorldCityType.CITY_TYPE_PLAYER then
--        local playerId = tostring(worldCity.playerId)
--        if (playerId ~= tostring(LuaDataMgr.gameDataMgr.Instance.myId)) then
--            local msgContent = LanguageString.GetLang("1000707")
--            GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
--            return
--        end
--    end

    WorldMapMgr:BeginGoToRaid(name, 2)
end

function WorldHudPanel.OnRunButtonClick(msg)
    local name = msg.target.name
    local worldCity = WorldMapMgr:GetWorldCity(name)
    if (worldCity == nil) then
        return
    end

--    local cityType = tonumber(worldCity.cityType)
--    if cityType == WorldCityType.CITY_TYPE_PLAYER then
--        local playerId = tostring(worldCity.playerId)
--        if (playerId ~= tostring(LuaDataMgr.gameDataMgr.Instance.myId)) then
--            local msgContent = LanguageString.GetLang("1000707")
--            GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
--            return
--        end
--    end

    local data = WorldMapMgr:GetGotoRaidUseInfo(name)
    local useEnerge = data[0]

    local energyInfo = GameDataMgr.energyInfo
    local currentEnergy = energyInfo.CurEnergy

    if (useEnerge > currentEnergy) then
        UnityClassUtils.LogUtils.Debug("Energe not enough.........")
        --todo  根据判定条件显示需要提示的面板
        
        --新手礼包可领取的次数
        local freeTime=UnityClassUtils.GameConfig.ManualFreeEnergyTimes
        --print("freeTime"..freeTime.."_"..GameDataMgr.GetEnergyByTutorialTime)
        if GameDataMgr.GetEnergyByTutorialTime<freeTime  then
            --可以观看教学领取奖励
            --并且没有点过取消按钮
            local cancel =UnityEngine.PlayerPrefs.GetInt(ZG3.Constants.PlayerPrefsKeyConstants.CANCEL_ENERGY_MANDATORY,0)
            if(cancel == 1) then
                PanelManager.CheckShow(PanelId.BUY_VITALITY)
            else
                PanelManager.CheckShow(PanelId.MANDATORY_PANEL,1)
            end
        else
            PanelManager.CheckShow(PanelId.BUY_VITALITY)
        end        
        return
    end

    WorldMapMgr:BeginGoToRaid(name, 1)
end

function WorldHudPanel.OnMotorButtonClick(msg)
    local name = msg.target.name
    local worldCity = WorldMapMgr:GetWorldCity(name)
    if (worldCity == nil) then
        return
    end

    local data = WorldMapMgr:GetGotoRaidUseInfo(name)
    local useOil = data[3]

    local currentOil = UnityClassUtils.VehicleManager.Instance:GetVehicleOilByDBId(UnityClassUtils.VehicleManager.Instance.MyCurrentVehicleDBId)

    if (useOil > currentOil) then
        local msgContent = LanguageString.GetLang("1000376", LanguageString.GetLang("1001264"))
        GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        return
    end

    WorldMapMgr:BeginGoToRaid(name, 3)
end

function WorldHudPanel.OnDetailButtonClick(msg)
    local name = msg.target.name
    local worldCity = WorldMapMgr:GetWorldCity(name)
    if (worldCity == nil) then
        return
    end

    local cityType = tonumber(worldCity.cityType)
    if cityType == WorldCityType.CITY_TYPE_PLAYER then
        local playerId = tostring(worldCity.playerId)
        if (playerId ~= tostring(LuaDataMgr.gameDataMgr.Instance.myId)) then
            PanelManager.CheckShow(PanelId.MYHOME, name)
        end
    else
        PanelManager.CheckShow(PanelId.FIELD_RESOURCE, name)
    end
end

function WorldHudPanel.CheckCondition(name)
    local tempWorldCity = WorldMapMgr:GetWorldCity(name)
    if tempWorldCity == nil then
        return "needLevel", 0, false
    end

    local tempRaidConfig = UnityClassUtils.RaidConfig.GetConfig(tempWorldCity.raidId)
    if tempRaidConfig == nil then
        UnityClassUtils.LogUtils.Debug("[FieldResourcesPanel] error raidID : "..tempWorldCity.raidId)
        return "needLevel", 0, false
    end

    -- special handle: clan raid need
    if WorldMapMgr:CheckIsClanRaid(tempWorldCity.raidId) == true then
        if UnityClassUtils.ClanMgr.Instance.IsUnlockClan == true then
            return "canGoTo", 0, false
        else
            local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(UnityClassUtils.GameConfig.ClanUnlockCondition)
            if nil == tempItemConfig then
                return "needLevel", 0, false
            end
            if nil == tempItemConfig.BluePrintId then
                return "needLevel", 0, false
            end
            return "needItem", tonumber(tempItemConfig.BluePrintId), false
        end
    end

    if tempRaidConfig.RequireLevel ~= nil and tempRaidConfig.RequireLevel ~= 0 then
        local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
        if hero == nil then
            return "needLevel", 0, false
        end
        local myLevel = hero.level
        if tonumber(tempRaidConfig.RequireLevel) > tonumber(myLevel) then
            return "needLevel", tonumber(tempRaidConfig.RequireLevel), false
        end
    end

    if tempRaidConfig.RequireItem ~= nil and tempRaidConfig.RequireItem ~= 0 then
        local tempRequestItem = UnityClassUtils.PlayerItemMgr.Instance:GetItem(tempRaidConfig.RequireItem)
        if nil == tempRequestItem then
            local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tempRaidConfig.RequireItem)
            if nil == tempItemConfig then
                UnityClassUtils.LogUtils.Debug("[FieldResourcesPanel] error RequireItem ID : "..tempRaidConfig.RequireItem)
                return "needLevel", 0, false
            end
            if nil == tempItemConfig.BluePrintId then
                UnityClassUtils.LogUtils.Debug("[FieldResourcesPanel] error BluePrintId : "..tempRaidConfig.RequireItem)
                return "needLevel", 0, false
            end
--          local tempData = 
--          {
--              "1000266", 
--              tempItemConfig.Icon, 改成ItemConfig.Id了
--              "1000696", 
--              "1000161", 
--              EventConstants.MESSAGE_CHAT_EJECT_CHECK_ENTER_RAID,
--              UnityClassUtils.LanguageString.GetLang(tempItemConfig.Name),
--              tempItemConfig.BluePrintId,
--          }
--          PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
            return "needItem", tonumber(tempItemConfig.BluePrintId), false
        end
    end

    if tempRaidConfig.RequireVehicle ~= nil and tempRaidConfig.RequireVehicle ~= 0 then
        local tempVehicleCfg = UnityClassUtils.VehicleConfig.GetConfig(tempRaidConfig.RequireVehicle)
        if tempVehicleCfg == nil then
            return "needLevel", 0, false
        end
        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tempVehicleCfg.ItemID)
        if nil == tempItemConfig then
            return "needLevel", 0, false
        end
        if nil == tempItemConfig.BluePrintId then
            return "needLevel", 0, false
        end
        if WorldMapMgr:CheckOwnVehicle(tempRaidConfig.RequireVehicle) ~= true then
            return "needItem", tonumber(tempItemConfig.BluePrintId), false
        else
            if tempRaidConfig.NeedVehicle == true then
                if UnityClassUtils.VehicleManager.Instance:CanWorldShowMotor() == true then
                    return "canGoTo", 0, true
                else
                    return "needItem", tonumber(tempItemConfig.BluePrintId), true
                end
            else
                return "canGoTo", 0, false
            end
        end
    end

    return "canGoTo", 0, false
end

function WorldHudPanel.CheckShowBluePrint(msg)
    local name = msg.target.name
    local stopRaidType, stopIndex, isOnlyVehicle = this.CheckCondition(this.lastChoosedRaidName)
    if stopRaidType == "needItem" and isOnlyVehicle == true then
        local tempBluePrintConfig = UnityClassUtils.BlueprintConfig.GetConfig(tonumber(stopIndex))
        if tempBluePrintConfig == nil then
            return
        end

        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tonumber(tempBluePrintConfig.ProductId))
        if tempItemConfig == nil then
            return
        end

        local vehicleName = LanguageString.GetLang(tempItemConfig.Name)
        local msgContent = LanguageString.GetLang("1001521", vehicleName)
        GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
    else
        GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
        PanelManager.CheckShow(PanelId.BLUEPRINT, tonumber(name))
    end
end

function WorldHudPanel.OnStopArriveBtnClick(msg)
    if msg == nil or msg.target == nil then
        return
    end
    
    local name = msg.target.name
    local tempWorldCity = WorldMapMgr:GetWorldCity(name)
    if tempWorldCity == nil then
        return
    end

    local stopRaidType, stopIndex, isOnlyVehicle = this.CheckCondition(name)

    if stopRaidType == "needLevel" and tonumber(stopIndex) > 0 and GuiMgr.Instance.bubbleMsgPanel ~= nil then
        local msgContent = LanguageString.GetLang("1000174", tostring(stopIndex))
        GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
    elseif stopRaidType == "needItem" then
        local tempBluePrintConfig = UnityClassUtils.BlueprintConfig.GetConfig(tonumber(stopIndex))
        if tempBluePrintConfig == nil then
            return
        end

        local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(tonumber(tempBluePrintConfig.ProductId))
        if tempItemConfig == nil then
            return
        end

        if isOnlyVehicle == false then
            if WorldMapMgr:CheckIsClanRaid(tempWorldCity.raidId) == true then
                local tempData = 
                {
                    "1000266", 
                    tempItemConfig.Id, 
                    "1002527", 
                    "1000161",
                    EventConstants.MESSAGE_CHAT_EJECT_CHECK_ENTER_RAID,
                    nil,
                    tempItemConfig.BluePrintId,
                }
                PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
            else
                local tempData = 
                {
                    "1000266", 
                    tempItemConfig.Id, 
                    "1000696", 
                    "1000161",
                    EventConstants.MESSAGE_CHAT_EJECT_CHECK_ENTER_RAID,
                    UnityClassUtils.LanguageString.GetLang(tempItemConfig.Name),
                    tempItemConfig.BluePrintId,
                }
                PanelManager.CheckShow(PanelId.CHAT_MESSAGE, tempData)
            end
        else
            local vehicleName = LanguageString.GetLang(tempItemConfig.Name)
            local msgContent = LanguageString.GetLang("1001521", vehicleName)
            GuiMgr.Instance.bubbleMsgPanel:AddBubbleMsg(MsgType.BILLBOARD, nil, msgContent)
        end
    end
end

function WorldHudPanel.UpdateOtherPlayerPos(raidId, playerId, target, timeStr, playerName, playerLevel)
    if this.otherPlayerPosDic[raidId] == nil then
        this.otherPlayerPosDic[raidId] = {}
    end

    local otherPlayerPos = this.otherPlayerPosDic[raidId][tostring(playerId)]
    local isInit = false
    if otherPlayerPos == nil then
        isInit = true
        otherPlayerPos = NGUITools.AddChild(this.transform.gameObject, this.OtherPlayerPosTemplate)
        this.otherPlayerPosDic[raidId][tostring(playerId)] = otherPlayerPos

        local targetPosition = otherPlayerPos:GetComponent(typeof(TargetPosition))
        targetPosition.target = target
        targetPosition.targetHeight = 0
    end

    local runTimeLbl = UIUtils.FindChildComponent(otherPlayerPos, "RunTimeLbl", UILabel)
    runTimeLbl.text = timeStr

    if isInit then
        local nameLbl = UIUtils.FindChildComponent(otherPlayerPos, "PlayerNameLabel", UILabel)
        nameLbl.text = playerName
        local levelLabel = UIUtils.FindChildComponent(otherPlayerPos, "LocationIcon/LevelBG/Label", UILabel)
        levelLabel.text = tostring(playerLevel)
    end

    if not otherPlayerPos.activeSelf then
        otherPlayerPos:SetActive(true)
    end
end

function WorldHudPanel.RemoveOtherPlayerPos(raidId, playerId)
    if this.otherPlayerPosDic[raidId] == nil or this.otherPlayerPosDic[raidId][tostring(playerId)] == nil then
        return
    end

    local otherPlayerPos = this.otherPlayerPosDic[raidId][tostring(playerId)]
    GameObject.Destroy(otherPlayerPos)
    this.otherPlayerPosDic[raidId][tostring(playerId)] = nil
end

function WorldHudPanel.UpdatePVPRaidTime(name, playerCountStr, timeStr)
    local worldHud = this.itemDict[name]
    if (worldHud == nil) then
        return
    end

    local PlayerCount_Up = UIUtils.FindChildGo(worldHud, "unChoosed/PlayerCount")
    local PlayerCount_Down = UIUtils.FindChildGo(worldHud, "choosed/PlayerCount")
    if (playerCountStr == nil) then
        if (PlayerCount_Up.activeSelf) then
            PlayerCount_Up:SetActive(false)
        end
        if (PlayerCount_Down.activeSelf) then
            PlayerCount_Down:SetActive(false)
        end
    end

    local Map_CountDown_Up = UIUtils.FindChildGo(worldHud, "unChoosed/CountDown")
    local Map_CountDown_Down = UIUtils.FindChildGo(worldHud, "choosed/CountDown")
    if (timeStr == nil) then
        if (Map_CountDown_Up.activeSelf) then
            Map_CountDown_Up:SetActive(false)
        end
        if (Map_CountDown_Down.activeSelf) then
            Map_CountDown_Down:SetActive(false)
        end
        return
    end

    if (not PlayerCount_Up.activeSelf) then
        PlayerCount_Up:SetActive(true)
    end
    if (not PlayerCount_Down.activeSelf) then
        PlayerCount_Down:SetActive(true)
    end
    
    if (not Map_CountDown_Up.activeSelf) then
        Map_CountDown_Up:SetActive(true)
    end
    if (not Map_CountDown_Down.activeSelf) then
        Map_CountDown_Down:SetActive(true)
    end

    local playerCountLabel_Up = UIUtils.FindChildComponent(PlayerCount_Up, "countLabel", UILabel)
    playerCountLabel_Up.text = playerCountStr
    local playerCountLabel_Down = UIUtils.FindChildComponent(PlayerCount_Down, "countLabel", UILabel)
    playerCountLabel_Down.text = playerCountStr

    local timeLabel_Up = UIUtils.FindChildComponent(Map_CountDown_Up, "Label", UILabel)
    timeLabel_Up.text = timeStr
    local timeLabel_Down = UIUtils.FindChildComponent(Map_CountDown_Down, "Label", UILabel)
    timeLabel_Down.text = timeStr
end

function WorldHudPanel.UpdateSevenDayCountDown(canShow, target, timeStr)
    if target ~= nil then
        if this.sevenDayHudHaveInit == false then
            this.sevenDayHudHaveInit = true
            local targetPosition = this.SevenDayCountDownTemplate:GetComponent(typeof(TargetPosition))
            targetPosition.target = target
            targetPosition.targetHeight = 0
        end
    end

    if canShow == true and timeStr ~= nil then
        if this.SevenDayCountDownTemplate.activeSelf == false then
            this.SevenDayCountDownTemplate:SetActive(true)
        end
        local countDownLabel = UIUtils.FindChildComponent(this.SevenDayCountDownTemplate, "CountDownBG/TimeLabel", UILabel)
        countDownLabel.text = timeStr
    else
        if this.SevenDayCountDownTemplate.activeSelf == true then
            this.SevenDayCountDownTemplate:SetActive(false)
        end
    end
end

function WorldHudPanel.RefreshGuideTip(target)
    if target ~= nil then
        if this.ResourcesCollectionTemplate.activeSelf == false then
            this.ResourcesCollectionTemplate:SetActive(true)
        end
        local targetPosition = this.ResourcesCollectionTemplate:GetComponent(typeof(TargetPosition))
        targetPosition.target = target
        targetPosition.targetHeight = 0
    else
        if this.ResourcesCollectionTemplate.activeSelf == true then
            this.ResourcesCollectionTemplate:SetActive(false)
        end
    end
end

function WorldHudPanel.RefreshZombieComing(show, target, timeStr)
    if (show) then
        if (not this.ZombieAttackTemplate.activeSelf) then
            local targetPosition = this.ZombieAttackTemplate:GetComponent(typeof(TargetPosition))
            targetPosition.target = target
            targetPosition.targetHeight = 0
        end

        local CountDownLbl = UIUtils.FindChildComponent(this.ZombieAttackTemplate, "ZombieIcon/ZombieBG/CountDown", UILabel)
        CountDownLbl.text = timeStr
    end
    this.ZombieAttackTemplate:SetActive(show)
end

function WorldHudPanel.RefreshZombieHome(show, target)
    local targetPosition = this.ZombieHomeTemplate:GetComponent(typeof(TargetPosition))
    if targetPosition.target == nil and target ~= nil then
        targetPosition.target = target
        targetPosition.targetHeight = 11
    end

    if show == true then
        if this.ZombieHomeTemplate.activeSelf ~= true then
            this.ZombieHomeTemplate:SetActive(true)
        end
    else
        if this.ZombieHomeTemplate.activeSelf ~= false then
            this.ZombieHomeTemplate:SetActive(false)
        end
    end
end
function WorldHudPanel.OnOpenMandatoryPanel()
    PanelManager.CheckShow(PanelId.MANDATORY_PANEL,2)
end

function WorldHudPanel.OnEnterClanBtnClick()
    PanelManager.CheckShow(PanelId.UNION_ESTABLISH_PANEL)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
end

function WorldHudPanel.OnEnterClanStateUpdate()
    local clanRaid = WorldMapMgr:GetClanRaid()
    if clanRaid == nil then
        return
    end

    this.UpdateWorldHud(clanRaid.Name)
end

return WorldHudPanel