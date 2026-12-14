local UIUtils = require("ZG3/Utils/UIUtils")
local LogUtils = LTClient.Utils.LogUtils
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local BuildModeMgr = ZG3.Build.BuildModeMgr.Instance
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local GuiUtils = ZG3.Utils.GuiUtils
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local EquipmentMgr = ZG3.Manager.EquipmentMgr.Instance
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local HeroCell = require("ZG3/GUI/HeroUI/HeroCell")
local PlayerItemMgr = ZG3.Game.PlayerItemManager.Instance
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local GameObject = UnityEngine.GameObject
local yield = coroutine.yield
local LayerConstants = LTClient.Constants.LayerConstants
local JobConfig = LTConfig.JobConfig
local GeneralModelConfig = LTConfig.GeneralModelConfig
local BundleConsts = require("ZG3/Constants/BundleConstants")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local LanguageString = ZG3.Language.LanguageString
local BaseUnitUtils = LTClient.Utils.BaseUnitUtils
local ActionConfig = LTConfig.ActionConfig
local EquipConfig = LTConfig.EquipConfig
local ItemConfig = LTConfig.ItemConfig
local SkillConfig = LTConfig.SkillConfig
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local RenderTexture = UnityEngine.RenderTexture
local MessageManager = require("ZG3/Manager/MessageManager")
local RaidConfig = LTConfig.RaidConfig
local GameMgr = ZG3.Engine.GameMgr.Instance
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized
local GameDataMgr = ZG3.Engine.GameDataMgr
local ShareRewardMgr = ZG3.Manager.ShareRewardMgr.Instance

local EQUIPMENT_SORT = 
{
    ONLY_ORDER = 0,     --只看order
    EQUIPED_FIRST = 1,  --已穿戴的显示在第一位
}

local HeroPanel = {

    --scrollview 列表 go-数据(共用,一次只有一处需要)
    equipTable = {},
    openLeftSide = true,    --当前打开了哪边

    openPos = 0,    --当前点击哪个部位展开的
    currentHeroId = ConfigIdConstants.Config_Current_HeroId,

    --8个部件空间table管理
    UIPlayAnimationTable = {},  --点击动画控制(共用)
    equipSlotIconTable = {},    --icon(共用)
    equipSlotDefaultIconTable = {},    --defaultIcon(共用)
    equipSlotDurableProgressTable = {},    --耐久度(共用)
    equipSlotSprSelectedTable = {}, --装备栏选中框(共用)
    equipSlotNameTable = {}, --装备名字(仅右边)

    --其他信息
    DurablePreViewTable = {},   --耐久度预览效果

    CanShowEquipTipTable = {},  --可装备提示

    -- selectEquipCellGo = nil,    --当前选中的cell

    --列表排序规则
    equipSortFun = EQUIPMENT_SORT.ONLY_ORDER,

    HERO_IDLE_WITHOUT_WEAPON_ACTION_ID  = 54310007,     --tushou_ui_idlebattle
    --武器的动作走配置

    heroWeaponModelObj = nil,
    heroWeaponModelTable = {},  --跟人物模型一起的武器模型，非装备栏的

    heroBagModelObj = nil,
    heroBagModelTable = {}, --同上

    allModelLoaded = false,

    --jinpeng:不知道为啥,武器模型按照正常逻辑处理显示后打开面板直接不显示，默认显示一个可以打开，但是感觉卡...
    WEAPON_SPINE_NAME = "wuqi",
    BAG_SPINE_NAME = "beibao",

    currentEquipId = 0, --equipuuid
    delayPlayHeroAniCoroutine = nil,    --延迟播放待机动画携程，需要中断
    playAttackTimes = 0,    --攻击动作还需要播放的次数

    CROSS_FADE_TIME_DEFAULT_ATTACK_TO_IDLE = 0.3,
    CROSS_FADE_TIME_DEFAULT_IDLE_TO_ATTACK = 0.1,
    CROSS_FADE_TIME = 0.3,
}

local M = HeroPanel
local this = HeroPanel

function M.Awake(go)
    this.obj = go

    this.RoleBGObj = UIUtils.FindChildGo(go, "Role_BG")
    this.InterfaceTopObj = UIUtils.FindChildGo(go, "interfacetop")
    this.InterfaceLeftEquipmentObj = UIUtils.FindChildGo(go, "interfaceleftEquipment")
    this.InterfaceRightEquipmentObj = UIUtils.FindChildGo(go, "interfacerightEquipment")
    this.RightWeaponSelectionObj = UIUtils.FindChildGo(go, "RightWeaponselection")
    this.LeftEquipmentSelectionObj = UIUtils.FindChildGo(go, "leftEquipmentSelection")
    ----------------------------------------------------左边
    this.Tex_Model = UIUtils.FindChildComponent(go, "heroModelTexture", UITexture)      
    this.renderTexture = nil
--    this.BackGround = UIUtils.FindChildGo(go, "Background")
--    this.BackGroundSprite = this.BackGround:GetComponent(typeof(UnityEngine.SpriteRenderer))
--    local raidCfg = RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.CurrentRaidId)
--    if raidCfg ~= nil and raidCfg.MainBackGround ~= nil and raidCfg.MainBackGround ~= "" then
--        local bgSprite = GameMgr:GetHeroPanelBGSprite(raidCfg.MainBackGround)
--        if bgSprite ~= nil then
--            this.BackGroundSprite.sprite = bgSprite
--        end
--    end

    --左边滚动栏
    this.leftEquipCellTemplate = UIUtils.FindChildGo(go, "leftEquipmentSelection/equipmentSelectionList/equipCellTemplate")
    this.leftEquipGrid = UIUtils.FindChildComponent(go, "leftEquipmentSelection/equipmentSelectionList/equipScrollView/equipGrid", UIGrid)

    this.leftScrollViewUIPanel = UIUtils.FindChildComponent(go, "leftEquipmentSelection/equipmentSelectionList/equipScrollView", UIPanel)
    this.leftUIScrollView = UIUtils.FindChildComponent(go, "leftEquipmentSelection/equipmentSelectionList/equipScrollView", UIScrollView)
    
    for pos=1,5 do
        local pathHead = "interfaceleftEquipment/LeftequipmentBG/equipments_"..pos
        --左边装备栏点击后动画
        this.UIPlayAnimationTable[pos] = UIUtils.FindChildComponent(go, pathHead, UIPlayAnimation)
        --左边5个装备栏信息统一读取管理
        this.equipSlotIconTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/icon", UISprite)
        this.equipSlotDefaultIconTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/defaultIcon", UISprite)

        --左边耐久度进度条,5没有
        if (pos ~= 5) then
            this.equipSlotDurableProgressTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/Durability", UIProgressBar)
        end
        
        --装备栏选中框
        this.equipSlotSprSelectedTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/sprSelected", UISprite)

        this.CanShowEquipTipTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/LightIcon", UISprite)

    end

    ----------------------------------------------------左边


    ----------------------------------------------------右边

    --右边滚动栏
    this.rightEquipCellTemplate = UIUtils.FindChildGo(go, "RightWeaponselection/Weaponselectionlist/equipCellTemplate")
    this.rightEquipGrid = UIUtils.FindChildComponent(go, "RightWeaponselection/Weaponselectionlist/weapond/weapondlist", UIGrid)

    this.rightScrollViewUIPanel = UIUtils.FindChildComponent(go, "RightWeaponselection/Weaponselectionlist/weapond", UIPanel)
    this.rightUIScrollView = UIUtils.FindChildComponent(go, "RightWeaponselection/Weaponselectionlist/weapond", UIScrollView)


    for pos=6,8 do
        local pathHead = "interfacerightEquipment/rightequipmentBG/equipments_"..pos
        --右边装备栏点击后动画
        this.UIPlayAnimationTable[pos] = UIUtils.FindChildComponent(go, pathHead, UIPlayAnimation)
        --右边5个装备栏信息统一读取管理
        this.equipSlotIconTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/icon", UISprite)
        this.equipSlotDefaultIconTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/defaultIcon", UISprite)

        --右边耐久度进度条,8没有
        if (pos ~= 8) then
            this.equipSlotDurableProgressTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/Durability", UIProgressBar)
        end

        --装备栏选中框
        this.equipSlotSprSelectedTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/sprSelected", UISprite)
        
        --名字
        this.equipSlotNameTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/labName", UILabel)

        this.CanShowEquipTipTable[pos] = UIUtils.FindChildComponent(go, pathHead.."/LightIcon", UISprite)
    end

    ----------------------------------------------------右边


    -----------------------------------------------------其他信息

    --主角
    this.heroModel = UIUtils.FindChildGo(go, "heroModel")


    --耐久度预览
    for pos=1,7 do
        if (pos ~= 5) then
            this.DurablePreViewTable[pos] = UIUtils.FindChildComponent(go, "interfaceleftEquipment/EquipmentPreview/"..pos, UISprite)
        end
    end

    --攻击 防御 速度属性
    this.attack_label = UIUtils.FindChildComponent(go, "interfaceleftEquipment/attributepanel/weaponvalue/attack_label", UILabel)
    this.defense_label = UIUtils.FindChildComponent(go, "interfaceleftEquipment/attributepanel/defensevalue/defense_label", UILabel)
    this.movespeed_label = UIUtils.FindChildComponent(go, "interfaceleftEquipment/attributepanel/movespeedvalue/movespeed_label", UILabel)
    this.attackspeed_label = UIUtils.FindChildComponent(go, "interfaceleftEquipment/attributepanel/attackspeedvalue/attackspeed_label", UILabel)
    this.weight_label = UIUtils.FindChildComponent(go, "interfaceleftEquipment/attributepanel/Weightvalue/Weight_label", UILabel)
    

    --名字 hp exp
    this.name = UIUtils.FindChildComponent(go, "interfaceleftEquipment/RolePanelInformation/name", UILabel)
    this.level = UIUtils.FindChildComponent(go, "interfaceleftEquipment/RolePanelInformation/level/levelvaule", UILabel) --属性面板 人物的级数
    this.hp = UIUtils.FindChildComponent(go, "interfaceleftEquipment/RolePanelInformation/hp/hpvaule", UILabel)  --属性面板 人物的hp
    this.thirsty = UIUtils.FindChildComponent(go, "interfaceleftEquipment/RolePanelInformation/ThirstyBG/thirstyValue", UILabel) --属性面板 人物的thirsty
    this.hungry = UIUtils.FindChildComponent(go, "interfaceleftEquipment/RolePanelInformation/HungryBG/hungry", UILabel) --属性面板 人物的hungry

    this.expProgress = UIUtils.FindChildComponent(go, "interfaceleftEquipment/RolePanelInformation/level/expBG", UIProgressBar)
    this.hpProgress = UIUtils.FindChildComponent(go, "interfaceleftEquipment/RolePanelInformation/hp/LifevaluepBG", UIProgressBar)

    --消耗品栏还有个数量显示
    this.consumeCount = UIUtils.FindChildComponent(go, "interfacerightEquipment/rightequipmentBG/equipments_8/labCount", UILabel)
    -----------------------------------------------------其他信息
    --Share
    this.ShareBtnObj = UIUtils.FindChildGo(go, "Share_Btn")
    this.ShareBtnEffectObj1 = UIUtils.FindChildGo(this.ShareBtnObj, "Prb_Effect_Click01")
    this.ShareBtnEffectObj2 = UIUtils.FindChildGo(this.ShareBtnObj, "Prb_Effect_Click02")




    --定义的事件
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_CLOSE, this.OnBackClick)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_EQUIP, this.OnEquipmentSlotClick) --装备的点击事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_WEAPOND, this.OnEquipmentSlotClick) --装备的点击事件
 
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_EQUIP_CLOSE, this.OnLeftScrollViewClose)
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_WEAPOND_CLOSE, this.OnRightScrollViewClose)
     
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_WEAPON_CELL, this.OnWeaponCellClick)
 
    -- PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_CLICK_EQUIP, this.OnPutOnEquipClick) --穿上装备事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_CLICK_UNEQUIP, this.OnTakeOffEquipClick) --卸下装备事件
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_ROLE_CHANGE_NAME, this.OnChangeNameButtonClick)
    --身上装备变化后需要更新显示
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_UPDATE, this.OnEquipUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_UPDATE_FOR_AVATAR, this.OnEquipUpdateForAvatar)
    --hp等信息更新
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.RefreshBaseInfo)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_NAME_CHANGE, this.RefreshPlayerName)


    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_CAN_EQUIO_STATE_UPDATE, this.OnUpdateEquipState)
    --Share
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_SHARE_CAPTURE_SCREEN_OPEN, this.ToCaptureScreenMode)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHARE_FINISH, this.ExitCaptureScreenMode)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SHARE_FINISH, this.ShowShareClickEffect)

    -- this.ToggleUIPlayAnimationEnable(true, false)


    this.leftUIScrollView.onDragStarted = this.onLeftDragStarted
    this.leftUIScrollView.onDragFinished = this.onLeftDragFinished

    this.rightUIScrollView.onDragStarted = this.onRightDragStarted
    this.rightUIScrollView.onDragFinished = this.onRightDragFinished


    --由于添加了boxcollider,只能响应ui层事件
    --旋转模型
    -- EasyTouch.On_TouchStart = EasyTouch.On_TouchStart + this.OnTouchStart
    -- EasyTouch.On_TouchDown = EasyTouch.On_TouchDown + this.OnTouchDown

    EasyTouch.On_OverUIElement = EasyTouch.On_OverUIElement + this.On_OverUIElement
    -- EasyTouch.On_UIElementTouchStart = EasyTouch.On_UIElementTouchStart + this.On_UIElementTouchStart
    -- EasyTouch.On_UIElementTouchUp = EasyTouch.On_UIElementTouchUp + this.On_UIElementTouchUp

end

function M.On_OverUIElement(gesture)
    -- UnityClassUtils.LogUtils.Debug("On_OverUIElement")
    this.OnTouchDown(gesture)
end

-- function M.On_UIElementTouchStart(gesture)
--     UnityClassUtils.LogUtils.Debug("On_UIElementTouchStart")
-- end

-- function M.On_UIElementTouchUp(gesture)
--     UnityClassUtils.LogUtils.Debug("On_UIElementTouchUp")
-- end

function M.OnShow(msg)
    UnityClassUtils.AudioManager.Instance:PlayPlayerAudio("voice_equip")
    this.InitShow()
    this.ShowShareClickEffect()
    
    if nil ~= msg.data then
        --UnityClassUtils.LogUtils.Debug(msg.Body)   为什么，两个都是6，选哪个都可以？
        -- UnityClassUtils.LogUtils.Debug(msg.data)
        this.OnEquipmentSlotClick(msg.data)
    end
end

function M.Start()

    this.RefreshPlayerInfo(nil)
    GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = true
end

function M.OnDestroy()
    -- EasyTouch.On_TouchUp = EasyTouch.On_TouchUp - M.OnMouseUp
    -- EasyTouch.On_UIElementTouchUp = EasyTouch.On_UIElementTouchUp - M.OnMouseUp

    this.leftUIScrollView.onDragStarted = this.leftUIScrollView.onDragStarted - this.onLeftDragStarted
    this.leftUIScrollView.onDragFinished = this.leftUIScrollView.onDragFinished - this.onLeftDragFinished

    this.rightUIScrollView.onDragStarted = this.rightUIScrollView.onDragStarted - this.onRightDragStarted
    this.rightUIScrollView.onDragFinished = this.rightUIScrollView.onDragFinished - this.onRightDragFinished

    -- EasyTouch.On_TouchDown = EasyTouch.On_TouchDown - this.OnTouchDown

    EasyTouch.On_OverUIElement = EasyTouch.On_OverUIElement - this.On_OverUIElement
    if nil ~= this.renderTexture then
        RenderTexture.ReleaseTemporary(this.renderTexture)
        this.renderTexture = nil
        UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.targetTexture = nil
        UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.gameObject:SetActive(false)
    end

    GameDataMgr.Instance.MainCamera.transform:GetComponent(typeof(BlurOptimized)).enabled = false
end

function M.ShowShareClickEffect()
    this.ShareBtnObj:SetActive(false)
    if ShareRewardMgr:CheckRewardTime() then
        if false == this.ShareBtnEffectObj1.activeSelf then
            this.ShareBtnEffectObj1:SetActive(true)
        end
        if false == this.ShareBtnEffectObj2.activeSelf then
            this.ShareBtnEffectObj2:SetActive(true)
        end
    else
        if this.ShareBtnEffectObj1.activeSelf then
            this.ShareBtnEffectObj1:SetActive(false)
        end
        if this.ShareBtnEffectObj2.activeSelf then
            this.ShareBtnEffectObj2:SetActive(false)
        end
    end
end

function M.OnUpdateEquipState(msg)
    for pos=1,8 do
        local state = EquipmentMgr:CanShowTip(pos)
        this.CanShowEquipTipTable[pos].gameObject:SetActive(state == 1)
    end
end

function M.RefreshPlayerName(msg)
    this.name.text = ZG3.Engine.GameDataMgr.Instance.myProfile.name
end

--更新hp\饥渴值\饱食度
function M.RefreshBaseInfo(msg)
    
    local hero = HeroMgr:GetHero(this.currentHeroId)
    if (hero == nil) then
        return
    end

    --名字 hp exp
    this.name.text = ZG3.Engine.GameDataMgr.Instance.myProfile.name
    --LanguageString.GetLang(hero.name)
    
    this.hp.text = tostring(hero.hp)

    this.thirsty.text = tostring(hero.thirst)
    local thirstyColor = ((hero.thirst / hero.thirstMax) > 0.2) and Color.white or Color.New(211/255, 73/255, 74/255)
    this.thirsty.color = thirstyColor
    
    this.hungry.text = tostring(hero.hunger)
    local hungryColor = ((hero.hunger / hero.hungerMax) > 0.2) and Color.white or Color.New(211/255, 73/255, 74/255)
    this.hungry.color = hungryColor

    local nextLvExp = hero.nextLvExp
    if (nextLvExp == 0) then    --满级
        this.level.text = UnityClassUtils.LanguageString.GetLang("1000366")
        this.expProgress.value = 1
    else
        this.level.text = tostring(hero.level)
        --long ??
        -- this.expProgress.value = hero.heroExp / nextLvExp
        this.expProgress.value = hero:GetExpRate()
    end
    
    this.hpProgress.value = hero.hp / hero.hpMax

end

local function TryGetFloatNum(transformNum)
    if transformNum - math.floor(transformNum) ~= 0 then
        return string.format("%.1f", transformNum)
    end
    return transformNum
end

function M.RefreshPlayerInfo(msg)

    -- if (msg ~= nil) then
    --     local targetHeroId = msg.Body
    --     if (targetHeroId ~= this.currentHeroId) then
    --         return
    --     end
    -- end

    if (#this.equipSlotIconTable == 0) then
        return
    end

    local hero = HeroMgr:GetHero(this.currentHeroId)
    if (hero == nil) then
        return
    end

    this.RefreshBaseInfo(nil)

    --攻击 防御 速度属性
    this.attack_label.text = tostring(hero:GetAttack())
    this.defense_label.text = tostring(hero:GetDefense())
    this.movespeed_label.text = TryGetFloatNum(hero:GetMoveSpeed())
    this.attackspeed_label.text = TryGetFloatNum(1 / hero:GetCurSkillCoolDownTime(0))

    this.weight_label.text = tostring(math.floor(hero:getTotalWeight() / UnityClassUtils.GameConfig.StandardWeight))

    --reset 
    for pos=6,8 do
        this.equipSlotNameTable[pos].text = ""
    end

    --reset

    for pos=1,8 do

        --reset first
        this.equipSlotIconTable[pos].gameObject:SetActive(false)
        this.equipSlotDefaultIconTable[pos].gameObject:SetActive(true)

        if (pos ~= 5 and pos ~= 8) then
            this.equipSlotDurableProgressTable[pos].value = 0
        end

        if (pos == 8) then
            this.consumeCount.gameObject:SetActive(false)
        end
        --reset end

        this.UpdateEquipSlotInfo(pos, hero)

        --根据上面的耐久度控制耐久度预览
        if (pos ~= 5 and pos ~= 8) then

            local durable = 1 - this.equipSlotDurableProgressTable[pos].value
            if (durable > 0 and durable <= 0.2) then    --显示红
                this.DurablePreViewTable[pos].color = UnityClassUtils.ColorEquipRed
                --this.DurablePreViewTable[pos].color = Color.New(199/255, 60/255, 60/255)
                -- this.DurablePreViewTable[pos].color = Color.red
            elseif durable > 0.2 and durable <= 0.5 then
                this.DurablePreViewTable[pos].color = UnityClassUtils.ColorEquipYellow
            elseif durable > 0.5 and durable <= 1 
                and hero["equipSlot"..pos] > 0 then    --显示白色
                this.DurablePreViewTable[pos].color = Color.white
                -- this.DurablePreViewTable[pos].color = Color.white
            else
                this.DurablePreViewTable[pos].color = UnityClassUtils.ColorEquipGray
                -- this.DurablePreViewTable[pos].color = Color.gray
            end
        end

    end

    --this.currentEquipId = hero["equipSlot6"]

    this.UpdateHeroAndWeaponModel()

end

 
function M.OnBackClick(msg)
    if (not this.allModelLoaded) then
        return
    end
    --不再使用
     this.ResetPlayerCamera()

    -- java.lang.Exception: LuaException :  [string "ZG3/GUI/HeroUI/HeroPanel"]:476: attempt to index field 'heroModelObj' (a nil value)

    --save
    if (this.heroModelObj ~= nil and this.heroWeaponModelObj ~= nil and this.heroBagModelObj ~= nil) then
        LuaUIMgr.HERO_PANEL_MODEL_TABLE[1] = this.heroModelObj
        LuaUIMgr.HERO_PANEL_MODEL_TABLE[2] = this.heroWeaponModelObj
        LuaUIMgr.HERO_PANEL_MODEL_TABLE[3] = this.heroBagModelObj

        --模型存起来
        if (this.heroModelObj ~= nil) then
            this.heroModelObj.transform.parent = nil
            this.heroModelObj:SetActive(false)
            UnityEngine.GameObject.DontDestroyOnLoad(this.heroModelObj.transform)
        end

        if (this.heroWeaponModelObj ~= nil) then
            this.heroWeaponModelObj.transform.parent = nil
            this.heroWeaponModelObj:SetActive(false)
            UnityEngine.GameObject.DontDestroyOnLoad(this.heroWeaponModelObj.transform)
        end

        if (this.heroBagModelObj ~= nil) then
            this.heroBagModelObj.transform.parent = nil
            this.heroBagModelObj:SetActive(false)
            UnityEngine.GameObject.DontDestroyOnLoad(this.heroBagModelObj.transform)
        end

        local hero = HeroMgr:GetHero(this.currentHeroId)
        --hide atavar
        if (this.heroModelSlot ~= nil) then
            for pos=1,4 do
                local itemId = 0
                local slotId = hero["equipSlot"..pos]
                if (slotId > 0) then
                    local equiptmp = EquipmentMgr:GetEquipById(slotId)
                    if (equiptmp ~= nil) then
                        itemId = equiptmp.itemId
                    end
                end
                local equipMeshName = hero:getEquipMeshNameById(itemId, pos)
                this.heroModelSlot:inactiveSkinnedMeshRenderer(equipMeshName)
            end
        end
        
    end

    if (this.vehicleModelObj ~= nil) then
        this.vehicleModelObj.transform.parent = nil
        this.vehicleModelObj:SetActive(false)
        UnityEngine.GameObject.DontDestroyOnLoad(this.vehicleModelObj.transform)
        LuaUIMgr.HERO_PANEL_MODEL_TABLE[4] = this.vehicleModelObj
    end

    this.heroModelObj = nil
    this.heroWeaponModelObj = nil
    this.heroBagModelObj = nil
    this.vehicleModelObj = nil

    PanelManager.Close(PanelId.HERO_EQUIPMENT, nil)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.ALL)
end


--[[
        EQUIP_POS_HAT       = 1,    //帽子
        EQUIP_POS_CLOTHES   = 2,    //衣服
        EQUIP_POS_TROUSERS  = 3,    //裤子
        EQUIP_POS_SHOES     = 4,    //鞋子
        EQUIP_POS_BAG       = 5,    //背包
        EQUIP_POS_WEAPON    = 6,    //武器
        EQUIP_POS_FUSHOU    = 7,    //副手-实际装备的还是type为6的，7只是逻辑区分
        EQUIP_POS_FOOD      = 8,    //食物栏
--]]


function M.RefreshScrollView()

    if (this.openPos == 0) then
        return
    end

    local isLeft = (this.openPos >= 1 and this.openPos <= 5)

    local changedSide = (this.openLeftSide ~= isLeft)
    this.openLeftSide = isLeft

    local equipGrid
    local equipCellTemplate

    if (isLeft == true) then
        equipGrid = this.leftEquipGrid
        equipCellTemplate = this.leftEquipCellTemplate

        NGUITools.DestroyChildren(this.rightEquipGrid.gameObject.transform)
    else
        equipGrid = this.rightEquipGrid
        equipCellTemplate = this.rightEquipCellTemplate

        NGUITools.DestroyChildren(this.leftEquipGrid.gameObject.transform)
    end

    if (equipGrid == nil) then
        return
    end

--    NGUITools.DestroyChildren(equipGrid.gameObject.transform)
    if (changedSide) then
        this.equipTable = {}
        if equipGrid.gameObject.transform.childCount > 0 then
            for i = equipGrid.gameObject.transform.childCount - 1, 0, -1 do
                NGUITools.DestroyImmediate(equipGrid.gameObject.transform:GetChild(i).gameObject)
            end
        end
    end
    

    local hero = HeroMgr:GetHero(this.currentHeroId)
    if (hero == nil) then
        UnityClassUtils.LogUtils.Debug("hero is nil : "..tostring(this.currentHeroId))
        return
    end

    ----2种取法都可以的
    -- local slotId = hero:GetEquipSlotId(this.openPos)
    -- UnityClassUtils.LogUtils.Debug("slotId:"..tostring(slotId))

    local slotId = hero["equipSlot"..this.openPos]

    local childCount = equipGrid.gameObject.transform.childCount

    --8取的消耗品
    local equipList
    if (this.openPos == 8) then
        equipList = PlayerItemMgr:GetAllCommonItemsForRolePanel(slotId, this.equipSortFun)
    else
        equipList = PlayerItemMgr:GetEquipmentsForRolePanel(this.openPos, this.equipSortFun)
    end

    for i=0,equipList.Count-1 do
        local equip = equipList[i]

        local CellGO = nil
        if (i <= childCount -1) then
            --之前有，直接复用
            CellGO = equipGrid.gameObject.transform:GetChild(i).gameObject
        else
            CellGO = NGUITools.AddChild(equipGrid.gameObject, equipCellTemplate)
        end
        
        if (not CellGO.activeSelf) then
            CellGO:SetActive(true)
        end
        CellGO.name = "equipCellTemplate" .. tostring(i + 1)

        local equipCell = this.equipTable[CellGO]
        if (equipCell == nil) then
            equipCell = HeroCell.New(CellGO, equip, slotId, (this.openPos == 8))
            this.equipTable[CellGO] = equipCell
        else
            equipCell:SetData(equip, slotId, (this.openPos == 8))
        end

    end

    if (equipList.Count < childCount) then
        --需要把多余的隐藏
        for j=equipList.Count,childCount-1 do
            local CellGO = equipGrid.gameObject.transform:GetChild(j).gameObject
            if (CellGO.activeSelf) then
                CellGO:SetActive(false)
            end
            CellGO.name = "equipCellTemplate"
        end
    end
    
    equipGrid.enabled = true

end

---装备栏点击
function M.OnEquipmentSlotClick(msg)
  
    --TODO:判定是否已经点开
    --所有部位点击go名字都是
    local clickPos = 0
    if type(msg) == "number" then
        clickPos = msg
        this.UIPlayAnimationTable[clickPos]:Play(true, false)
    else
        local goNameArr = UnityClassUtils.StrSplit(msg.target.name, "_")
        if (#goNameArr < 2) then
            return
        end
        clickPos = tonumber(goNameArr[2])
    end

    --再点同样的位置，不做处理
    if (clickPos == this.openPos) then
        return
    end

    this.openPos = clickPos
    --装备选中框
    for pos=1,8 do
        this.equipSlotSprSelectedTable[pos].gameObject:SetActive(this.openPos == pos)
    end

    EquipmentMgr:OnEquipSlotClick(this.openPos)

    this.RefreshScrollView()

end

function M.OnWeaponCellClick(msg)

    --点击武器就是装备,展开后默认选中已装备的

    if (msg.target ~= nil) then

        local equipCell = this.equipTable[msg.target]
        if (equipCell == nil) then
            return
        end

        equipCell:OnClick(this.currentHeroId, this.openPos)

    end
   
end

function M.OnTakeOffEquipClick(msg)

    local euqipCellClick = this.equipTable[msg.target]
    if (euqipCellClick ~= nil) then
        euqipCellClick:TakeOffEquip(this.currentHeroId, this.openPos)
    end

end

function M.OnChangeNameButtonClick(msg)
    PanelManager.CheckShow(PanelId.CHANGE_NAME, nil)
end

function M.OnLeftScrollViewClose(msg)
    this.ToggleUIPlayAnimationEnable(true, true)

    this.equipTable = {}

    NGUITools.DestroyChildren(this.leftEquipGrid.gameObject.transform)

    this.openPos = 0

    --装备选中框
    for pos=1,8 do
        this.equipSlotSprSelectedTable[pos].gameObject:SetActive(false)
    end

end

function M.OnRightScrollViewClose(msg)
    this.ToggleUIPlayAnimationEnable(false, true)

    this.equipTable = {}

    NGUITools.DestroyChildren(this.rightEquipGrid.gameObject.transform)

    this.openPos = 0

    --装备选中框
    for pos=1,8 do
        this.equipSlotSprSelectedTable[pos].gameObject:SetActive(false)
    end

end

function M.ToggleUIPlayAnimationEnable(isLeft, enable)

    -- UnityClassUtils.LogUtils.Debug("ToggleUIPlayAnimationEnable isLeft:"..tostring(isLeft)..", enable:"..tostring(enable))

    if (isLeft == true) then
        for pos=1,5 do
            this.UIPlayAnimationTable[pos].enabled = enable
        end
    else 
        for pos=6,8 do
            this.UIPlayAnimationTable[pos].enabled = enable
        end
    end
    
end

function M.OnClose(msg)
    
end

function M.OnSendMessage(go)
    -- UnityClassUtils.LogUtils.Debug("SendMessage:"..go.name)

    --TODO:关闭按钮

    if (string.find(go.name, "equipments_") ~= nil) then

        local goNameArr = UnityClassUtils.StrSplit(go.name, "_")

        if (#goNameArr < 2) then
            return
        end

        local clickPos = tonumber(goNameArr[2])

        local isLeft = (clickPos >= 1 and clickPos <= 5)

        --eg.如果是左边的展开后左边点击后不再播放动画,右边的重置
        this.ToggleUIPlayAnimationEnable(isLeft, false)
        this.ToggleUIPlayAnimationEnable(not isLeft, true)

    end

end

function M.OnEquipUpdateForAvatar(msg)
    local obj = msg.Body
    local newEquipModelStr = obj[0]
    local oldEquipModelStr = obj[1]
    local newEquipModelMaterialStr = obj[2]

    -- UnityClassUtils.LogUtils.Debug("newEquipModelStr:"..newEquipModelStr)
    -- UnityClassUtils.LogUtils.Debug("oldEquipModelStr:"..oldEquipModelStr)

    if (this.heroModelSlot == nil) then
        return
    end

    this.heroModelSlot:changeSkinnedMeshRenderer(newEquipModelStr, oldEquipModelStr, newEquipModelMaterialStr)

end

function M.OnEquipUpdate(msg)

    --哪个英雄需要更新
    local targetHeroId = msg.Body
    -- UnityClassUtils.LogUtils.Debug("targetHeroId:"..targetHeroId)
    if (targetHeroId ~= this.currentHeroId) then
        return
    end

    -- 基本属性
    this.RefreshPlayerInfo(nil)
    -- 装备列表
    this.RefreshScrollView()

end

local function LoadHeroModel(modelID)
    local modelCfg = GeneralModelConfig.GetConfig(modelID)
    if modelCfg then
        local path = string.format(BundleConsts.CHARACTER_BUNDLE_PATH_FORMATTER, modelCfg.Model)
        local wait = ResourceMgr.LoadResource(path, typeof(GameObject), true)
        yield(wait)
        
        if (this.heroModelObj == nil) then

            NGUITools.DestroyChildren(this.heroModel.transform)

            local obj = ResourceMgr.Instantiate(wait)
            this.heroModelObj = obj

            this.heroModelObj.name = "heropanel_hero"

            local capsuleCollider = this.heroModelObj:GetComponent(typeof(UnityEngine.CapsuleCollider))
            UnityEngine.GameObject.Destroy(capsuleCollider)

            this.heroModelSlot = this.heroModelObj:GetComponent(typeof(ZG3.Share.ModelSlot))
            if (this.heroModelSlot ~= nil) then
                this.heroModelSlot:UpdateReviewRenderList(this.currentHeroId)
            end

            --save
            LuaUIMgr.HERO_PANEL_MODEL_TABLE[1] = this.heroModelObj
            LuaUIMgr.HERO_PANEL_MODEL_TABLE[2] = this.heroWeaponModelObj
            LuaUIMgr.HERO_PANEL_MODEL_TABLE[3] = this.heroBagModelObj

            this.InitModelTable()

        end

    end
end



local function LoadHeroWeaponModel(prefabUrl)

    local wait = ResourceMgr.LoadResource(prefabUrl, typeof(GameObject), true)
    yield(wait)

    if (this.heroWeaponModelObj == nil) then
        this.heroWeaponModelObj = GameObject.Instantiate(wait.Resource)
    end

    --紧接着加载主角模型
    if (this.heroModelObj == nil) then
        local jobConfig = JobConfig.GetConfig(this.currentHeroId)
        if (jobConfig ~= nil) then
            CoroutineMgr.StartCoroutine(LoadHeroModel, jobConfig.ModelId)
        end
    end

end

local function LoadHeroBagModel(prefabUrl)

    local wait = ResourceMgr.LoadResource(prefabUrl, typeof(GameObject), true)
    yield(wait)

    if (this.heroBagModelObj == nil) then
        this.heroBagModelObj = GameObject.Instantiate(wait.Resource)
    end

    if (this.heroWeaponModelObj == nil) then
        if LuaDataMgr.useBundle then
            CoroutineMgr.StartCoroutine(LoadHeroWeaponModel, BundleConsts.WEAPON_PREFAB_URL_BUNDLE)
        else
            CoroutineMgr.StartCoroutine(LoadHeroWeaponModel, BundleConsts.WEAPON_PREFAB_URL)
        end
    end

end

function M.PlayHeroIdleAniWithItemId(itemId)

    local actionId = 0

    if (itemId == 0) then
        actionId = this.HERO_IDLE_WITHOUT_WEAPON_ACTION_ID
    else

        local itemConfig = ItemConfig.GetConfig(itemId)
        local equipConfig = EquipConfig.GetConfig(itemConfig.RelatedId)
        if (equipConfig == nil) then
            return
        end
        actionId = equipConfig.UIActionId
    end

    local actionConfig = ActionConfig.GetConfig(actionId)
    if (actionConfig == nil) then
        return
    end
    this.PlayHeroAni(actionConfig.AniName, actionConfig.WrapMode)

end

function M.PlayHeroAni(aniName, wrapMode)
    if (this.heroAnimation == nil) then
        return 0
    end
    this.heroAnimation.clip = this.heroAnimation:GetClip(aniName)
    this.heroAnimation.clip.wrapMode = wrapMode
    -- this.heroAnimation:Play()

    this.heroAnimation:Stop(aniName)
    this.heroAnimation:CrossFade(aniName, this.CROSS_FADE_TIME)

    return this.heroAnimation.clip.length
end

function M.InitShow()

    for pos=1,8 do
        if this.openPos ~= nil then
            this.equipSlotSprSelectedTable[pos].gameObject:SetActive(pos == this.openPos)
        else
            this.equipSlotSprSelectedTable[pos].gameObject:SetActive(false)
        end
    end
    --创建人物模型
    local hero = HeroMgr:GetHero(this.currentHeroId)
    if (hero == nil) then
        UnityClassUtils.LogUtils.Debug("hero is nil : "..tostring(this.currentHeroId))
        return
    end

    --先加载武器模型,再加载主角的,因现在逻辑必须在设置主角rotation之前把武器绑定到主角右手

    if (#LuaUIMgr.HERO_PANEL_MODEL_TABLE == 0) then --new
        if LuaDataMgr.useBundle then
            CoroutineMgr.StartCoroutine(LoadHeroBagModel, BundleConsts.BAG_PREFAB_URL_BUNDLE)
        else
            CoroutineMgr.StartCoroutine(LoadHeroBagModel, BundleConsts.BAG_PREFAB_URL)
        end
    else
        this.heroModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[1]
        this.heroWeaponModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[2]
        this.heroBagModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[3]

        this.vehicleModelObj = LuaUIMgr.HERO_PANEL_MODEL_TABLE[4]   --加个引用

        this.InitModelTable()

    end

    this.OnUpdateEquipState(nil)

end

function M.InitModelTable()

    if (this.heroModelObj == nil) then
        UnityClassUtils.LogUtils.Debug("InitModelTable but heroModelObj is nil")
        return
    end

    LuaUIMgr.HERO_PANEL_MODEL_TABLE = {}

    local jobConfig = JobConfig.GetConfig(this.currentHeroId)
    local modelCfg = GeneralModelConfig.GetConfig(jobConfig.ModelId)

    this.heroModelSlot = this.heroModelObj:GetComponent(typeof(ZG3.Share.ModelSlot))

    -- 关闭投影
    local rendererList = this.heroModelSlot.rendererList
    for i=1, rendererList.Count do
        local renderer = rendererList[i - 1]:GetComponent(typeof(UnityEngine.SkinnedMeshRenderer))
        if nil ~= renderer then
            renderer.shadowCastingMode = 0 -- off
            renderer.receiveShadows = false
            renderer.lightProbeUsage = 0
            renderer.reflectionProbeUsage = 0
        end
    end

    this.heroAnimation = this.heroModelSlot.action


    ----------绑定模型到一起
    --先设置武器模型参数
    this.heroWeaponModelObj.transform:SetParent(this.heroModelSlot.handr, true)
    this.heroWeaponModelObj.transform.localPosition = Vector3.zero
    -- local rotation = Vector3.New(-6.34,4.61,-133.45)
    -- this.heroWeaponModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)

    --weaponModelAngle table x y z
    local weaponModelAngle = modelCfg.WeaponModelAngle
    local Vector3Rotation = Vector3.New(weaponModelAngle.x,weaponModelAngle.y,weaponModelAngle.z)
    this.heroWeaponModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(Vector3Rotation)

    this.heroBagModelObj.transform:SetParent(this.heroModelSlot.back, true)
    this.heroBagModelObj.transform.localPosition = Vector3.zero
    local bagModelAngle = modelCfg.BagModelAngle
    Vector3Rotation = Vector3.New(bagModelAngle.x,bagModelAngle.y,bagModelAngle.z)
    this.heroBagModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(Vector3Rotation)
    ---62.001,90,0 BagModelAngle
    -- local rotation = Vector3.New(62.001,90,0)
    -- this.heroBagModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)

    --主角模型设置 TODO
    this.heroModelObj.transform.parent = this.heroModel.transform
    NGUITools.SetChildLayer(this.heroModel.transform, LayerConstants.Player)
    this.heroModelObj.transform.localScale = Vector3.New(600,600,600)
    this.heroModelObj.transform.localPosition = Vector3.New(-35,-551,622)
    local rotation = Vector3.New(0,180,0)
    this.heroModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(rotation)
    this.heroModelObj:SetActive(true)


    --初始化显示
    local hero = HeroMgr:GetHero(this.currentHeroId)

    --武器显示初始化
    local weaponSlotId = hero.equipSlot6
    local equip = EquipmentMgr:GetEquipById(weaponSlotId)
    if (not this.heroWeaponModelObj.activeSelf) then
        this.heroWeaponModelObj:SetActive(true)
    end

    --init heroWeaponModelTable
    local heroWeaponModelTransform = this.heroWeaponModelObj.transform
    for i=0,heroWeaponModelTransform.childCount-1 do
        local child = heroWeaponModelTransform:GetChild(i)
        this.heroWeaponModelTable[child.name] = child.gameObject
        -- 关闭投影
        local renderer = child:GetComponent(typeof(UnityEngine.SkinnedMeshRenderer))
        if nil ~= renderer then
            renderer.shadowCastingMode = 0 -- off
            renderer.receiveShadows = false
            renderer.lightProbeUsage = 0
            renderer.reflectionProbeUsage = 0
        end

        for i=0,child.childCount-1 do
            local childInner = child:GetChild(i)
            -- 关闭投影
            local rendererInner = childInner:GetComponent(typeof(UnityEngine.SkinnedMeshRenderer))
            if nil ~= rendererInner then
                rendererInner.shadowCastingMode = 0 -- off
                rendererInner.receiveShadows = false
                rendererInner.lightProbeUsage = 0
                rendererInner.reflectionProbeUsage = 0
            end
        end

        if (this.WEAPON_SPINE_NAME == child.name) then
            if (not child.gameObject.activeSelf) then
                child.gameObject:SetActive(true)
            end
        else 
            local show = (equip ~= nil and child.name == equip.modelName)
            if (child.gameObject.activeSelf ~= show) then
                child.gameObject:SetActive(show)
            end
        end
    end

    --背包init
    local slotIdBag = hero.equipSlot5
    local equipBag = EquipmentMgr:GetEquipById(slotIdBag)
    if (not this.heroBagModelObj.activeSelf) then
        this.heroBagModelObj:SetActive(true)
    end

    --init heroBagModelTable
    local heroBagModelTransform = this.heroBagModelObj.transform
    for i=0,heroBagModelTransform.childCount-1 do
        local child = heroBagModelTransform:GetChild(i)
        this.heroBagModelTable[child.name] = child.gameObject
        -- 关闭投影
        local renderer = child:GetComponent(typeof(UnityEngine.SkinnedMeshRenderer))
        if nil ~= renderer then
            renderer.shadowCastingMode = 0 -- off
            renderer.receiveShadows = false
            renderer.lightProbeUsage = 0
            renderer.reflectionProbeUsage = 0
        end

        for i=0,child.childCount-1 do
            local childInner = child:GetChild(i)
            -- 关闭投影
            local rendererInner = childInner:GetComponent(typeof(UnityEngine.SkinnedMeshRenderer))
            if nil ~= rendererInner then
                rendererInner.shadowCastingMode = 0 -- off
                rendererInner.receiveShadows = false
                rendererInner.lightProbeUsage = 0
                rendererInner.reflectionProbeUsage = 0
            end
        end
        
        if (this.BAG_SPINE_NAME == child.name) then
            if (not child.gameObject.activeSelf) then
                child.gameObject:SetActive(true)
            end
        else 
            local show = (equipBag ~= nil and child.name == equipBag.modelName)
            if (child.gameObject.activeSelf ~= show) then
                child.gameObject:SetActive(show)
            end
        end
    end

    --根据是否有武器显示武器模型及动画
    --init atavar show
    for pos=1,4 do

        local itemId = 0
        local slotId = hero["equipSlot"..pos]
        if (slotId > 0) then
            local equiptmp = EquipmentMgr:GetEquipById(slotId)
            if (equiptmp ~= nil) then
                itemId = equiptmp.itemId
            end
        end
        local equipMeshName = hero:getEquipMeshNameById(itemId, pos)
        local equipModelMaterialStr = hero:getEquipMeshMaterialNameById(itemId)
        this.heroModelSlot:activeSkinnedMeshRenderer(equipMeshName, equipModelMaterialStr)

    end

    if (weaponSlotId > 0) then
        this.PlayHeroIdleAniWithItemId(equip.itemId)
    else
        this.PlayHeroIdleAniWithItemId(0)
    end

    this.currentEquipId = weaponSlotId

    this.allModelLoaded = true
    --不再使用
     this.SetPlayerCamera()
end

function M.UpdateEquipSlotInfo(pos, hero)
    
    if (hero == nil) then
        hero = HeroMgr:GetHero(this.currentHeroId)
    end
    
    if (hero == nil) then
        UnityClassUtils.LogUtils.Debug("hero is nil : "..tostring(this.currentHeroId))
        return
    end

    local slotId = hero["equipSlot"..pos]

    if (slotId > 0) then

        ----消耗品的特殊处理
        if (pos == 8) then

            local packItem = PlayerItemMgr:GetItem(slotId)
            if (packItem == nil) then
                return
            end

            this.consumeCount.gameObject:SetActive(true)

            this.consumeCount.text = tostring(packItem.m_ItemTotalCount)

            this.equipSlotNameTable[pos].text = LanguageString.GetLang(packItem.m_ItemName)

            this.equipSlotIconTable[pos].gameObject:SetActive(true)
            UnityClassUtils.SetSprite(this.equipSlotIconTable[pos], packItem.m_ItemID)
            this.equipSlotDefaultIconTable[pos].gameObject:SetActive(false)

            return  --逻辑处理完return    if else 难看
        end

        -- ~= 8 (1-7)

        local equip = EquipmentMgr:GetEquipById(slotId)
        if (equip ~= nil) then

            --icon
            this.equipSlotIconTable[pos].gameObject:SetActive(true)
            UnityClassUtils.SetSprite(this.equipSlotIconTable[pos], equip.itemId)

            this.equipSlotDefaultIconTable[pos].gameObject:SetActive(false)
            --SlotDurableProgress
            if (pos ~= 5) then
                this.equipSlotDurableProgressTable[pos].value = 1 - equip.durability / equip.durableMax
            end

            if (pos >= 6 and pos <= 7) then
                this.equipSlotNameTable[pos].text = LanguageString.GetLang(equip.name)
            end

        end

        return

    end

end

function M.onLeftDragStarted()
    this.startPos = this.leftUIScrollView.gameObject.transform.localPosition;
end

function M.onLeftDragFinished()
    --纵向
    if (this.leftUIScrollView.shouldMoveVertically == false) then
        --UIScrollView.DragEffect.MomentumAndSpring 2
        if (this.leftUIScrollView.dragEffect == 2) then

            --往上拽的不需要处理.
            local endPos = this.leftScrollViewUIPanel.gameObject.transform.localPosition
            if (endPos.y - this.startPos.y > 0) then
                return
            end
            --Spring back into place
            --先让立即恢复原来的逻辑位置，再开始走SpringPanel 回到顶部
            this.leftUIScrollView:RestrictWithinBounds(true, false, true)

            SpringPanel.Begin(this.leftScrollViewUIPanel.gameObject, this.startPos, 10)

        end
    end
end

function M.onRightDragStarted()
    this.startPos = this.rightUIScrollView.gameObject.transform.localPosition;
end

function M.onRightDragFinished()
    --纵向
    if (this.rightUIScrollView.shouldMoveVertically == false) then
        --UIScrollView.DragEffect.MomentumAndSpring 2
        if (this.rightUIScrollView.dragEffect == 2) then

            --往上拽的不需要处理.
            local endPos = this.rightUIScrollView.gameObject.transform.localPosition
            if (endPos.y - this.startPos.y > 0) then
                return
            end

            --Spring back into place
            --先让立即恢复原来的逻辑位置，再开始走SpringPanel 回到顶部
            this.rightUIScrollView:RestrictWithinBounds(true, false, true)

            SpringPanel.Begin(this.rightScrollViewUIPanel.gameObject, this.startPos, 10)

        end
    end
end

-- function M.OnTouchStart(gesture)
--     this.OnTouchStartPt = gesture.startPosition
-- end

function M.OnTouchDown(gesture)

    if (this.heroModelObj == nil or UICamera.currentCamera == nil) then
        return
    end

    local currentPt = gesture.position
    --300/500
    --35里面模型的偏移

--    local screenPoint = UICamera.currentCamera:WorldToScreenPoint(this.heroModelObj.transform.position)
    local screenPoint = Vector3.New(UnityEngine.Screen.width / 2, UnityEngine.Screen.height / 2, 0)
    local rectLeftPt = screenPoint.x - 180
--    local rectBottomPt = screenPoint.y - 30
    if (currentPt.x >= rectLeftPt 
        and currentPt.x <= rectLeftPt + 360) then
--        and currentPt.y >= rectBottomPt 
--        and currentPt.y <= rectBottomPt + 600) then

        local deltaPt = gesture.deltaPosition
        -- UnityClassUtils.LogUtils.Debug("deltaPt.x:"..deltaPt.x)

        local eulerAngles = this.heroModelObj.transform.eulerAngles
        eulerAngles.x = 0
        eulerAngles.y = eulerAngles.y - deltaPt.x / 2
        eulerAngles.z = 0
        --hero模型旋转
        this.heroModelObj.transform.localRotation = UnityEngine.Quaternion.Euler(eulerAngles)

    end

end

local function DelayPlayHeroIdleAniWithItemId(delayTime, itemId, actionConfig)
    yield(WaitableUtils.WaitTime(delayTime))

    if (this.playAttackTimes > 0) then
        this.PlayAttackAction(itemId, actionConfig)
        return
    end

    this.PlayHeroIdleAniWithItemId(itemId)
    this.delayPlayHeroAniCoroutine = nil
end

function M.PlayAttackAction(itemId, actionConfig)

    if (this.heroAnimation == nil) then
        return
    end

    local itemConfig = ItemConfig.GetConfig(itemId)
    local equipConfig = EquipConfig.GetConfig(itemConfig.RelatedId)
    local skillConfig = SkillConfig.GetConfig(equipConfig.SkillId)
    local onceAniTime = skillConfig.ActionTime --配表一次的动作时间
    this.playAttackTimes = this.playAttackTimes - 1
    UnityClassUtils.AudioManager.Instance:PlayActionAudio(equipConfig.AttackAudios, "ui_attack_"..itemId, false)
    --攻击强制循环，现在可以播放多次

    --速度控制
    local animationClip = this.heroAnimation:GetClip(actionConfig.AniName)
    local speed = animationClip.length / onceAniTime
    this.heroAnimation:get_Item(actionConfig.AniName).speed = speed

    this.PlayHeroAni(actionConfig.AniName, actionConfig.WrapMode)
    
    this.CROSS_FADE_TIME = this.CROSS_FADE_TIME_DEFAULT_ATTACK_TO_IDLE
    if (onceAniTime * 0.3 <= this.CROSS_FADE_TIME) then
        this.CROSS_FADE_TIME = onceAniTime * 0.3
    end

    local thisDelayTime = onceAniTime
    if (this.playAttackTimes <= 0) then --最后一次
        thisDelayTime = onceAniTime - this.CROSS_FADE_TIME
    end
    -- thisDelayTime = math.max(0.01, thisDelayTime)

    this.delayPlayHeroAniCoroutine = CoroutineMgr.StartCoroutine(DelayPlayHeroIdleAniWithItemId, thisDelayTime, itemId, actionConfig)

end

--面板中心角色和武器模型控制
function M.UpdateHeroAndWeaponModel()

    local hero = HeroMgr:GetHero(this.currentHeroId)
    if (hero == nil) then
        return
    end

    --武器显示控制
    local slotId = hero.equipSlot6
    if (slotId > 0) then

        local equip = EquipmentMgr:GetEquipById(slotId)

        if (this.heroWeaponModelObj ~= nil) then

            if (not this.heroWeaponModelObj.activeSelf) then
                this.heroWeaponModelObj:SetActive(true)
            end
            
            if (equip ~= nil) then
                local show = false
                for key, value in pairs(this.heroWeaponModelTable) do
                    show = (key == equip.modelName)
                    if (value.activeSelf ~= show) then
                        value:SetActive(show)
                    end
                end
            end

        end


        if (slotId ~= this.currentEquipId and equip ~= nil) then --换武器了
            
            --play attack ani
            local itemConfig = ItemConfig.GetConfig(equip.itemId)
            local equipConfig = EquipConfig.GetConfig(itemConfig.RelatedId)
            if (equipConfig ~= nil) then
                local skillConfig = SkillConfig.GetConfig(equipConfig.SkillId)
                if (skillConfig ~= nil) then
                    -- local actionTypeArr = skillConfig.ActionId
                    -- if (#actionTypeArr > 0) then
                        -- local actionId = UnityClassUtils.GameDataMgr.Instance.myPlayerUnit:GetActionIdByActionType(actionTypeArr[1])
                        local actionId = equipConfig.UIAttackActionId[math.random(1, #equipConfig.UIAttackActionId)]
                        local actionConfig = ActionConfig.GetConfig(actionId)
                        if (actionConfig ~= nil) then
                            if (this.delayPlayHeroAniCoroutine ~= nil) then
                                this.playAttackTimes = 0
                                CoroutineMgr.CancelCoroutine(this.delayPlayHeroAniCoroutine)
                            end
                            this.CROSS_FADE_TIME = this.CROSS_FADE_TIME_DEFAULT_IDLE_TO_ATTACK
                            this.playAttackTimes = equipConfig.ShowActionTimes
                            this.PlayAttackAction(equip.itemId, actionConfig)
                            -- UnityClassUtils.LogUtils.Debug(">>>>>>>aniTime:"..aniTime..", equipConfig.ShowActionTimes:"..equipConfig.ShowActionTimes)
                        end
                    -- end
                end
            end

        end
        
    else

        if (slotId ~= this.currentEquipId) then --换武器了
            this.PlayHeroIdleAniWithItemId(0)
        end

        if (this.heroWeaponModelObj ~= nil) then
            if (this.heroWeaponModelObj.activeSelf) then
                this.heroWeaponModelObj:SetActive(false)
            end
        end

    end

    this.currentEquipId = slotId

    --背包显示控制
    local slotIdBag = hero.equipSlot5
    if (slotIdBag > 0) then
        if (this.heroBagModelObj ~= nil) then

            if (not this.heroBagModelObj.activeSelf) then
                this.heroBagModelObj:SetActive(true)
            end

            local equip = EquipmentMgr:GetEquipById(slotIdBag)
            if (equip ~= nil) then
                local show = false
                for key, value in pairs(this.heroBagModelTable) do
                    show = (key == equip.modelName)
                    if (value.activeSelf ~= show) then
                        value:SetActive(show)
                    end
                end
            end

        end
        
    else

        if (this.heroBagModelObj ~= nil) then
            if (this.heroBagModelObj.activeSelf) then
                this.heroBagModelObj:SetActive(false)
            end
        end

    end



end

function M.ToCaptureScreenMode(msg)
    if this.RoleBGObj.activeSelf then
        this.RoleBGObj:SetActive(false)
    end
    if this.InterfaceTopObj.activeSelf then
        this.InterfaceTopObj:SetActive(false)
    end
    if this.InterfaceLeftEquipmentObj.activeSelf then
        this.InterfaceLeftEquipmentObj:SetActive(false)
    end
    if this.InterfaceRightEquipmentObj.activeSelf then
        this.InterfaceRightEquipmentObj:SetActive(false)
    end
    if this.RightWeaponSelectionObj.activeSelf then
        this.RightWeaponSelectionObj:SetActive(false)
    end
    if this.LeftEquipmentSelectionObj.activeSelf then
        this.LeftEquipmentSelectionObj:SetActive(false)
    end
    if this.ShareBtnObj.activeSelf then
        this.ShareBtnObj:SetActive(false)
    end
    PanelManager.CheckShow(PanelId.INSTAGRAM_PANEL, nil)
end

function M.ExitCaptureScreenMode(msg)
    if false == this.RoleBGObj.activeSelf then
        this.RoleBGObj:SetActive(true)
    end
    if false == this.InterfaceTopObj.activeSelf then
        this.InterfaceTopObj:SetActive(true)
    end
    if false == this.InterfaceLeftEquipmentObj.activeSelf then
        this.InterfaceLeftEquipmentObj:SetActive(true)
    end
    if false == this.InterfaceRightEquipmentObj.activeSelf then
        this.InterfaceRightEquipmentObj:SetActive(true)
    end
    if false == this.RightWeaponSelectionObj.activeSelf then
        this.RightWeaponSelectionObj:SetActive(true)
    end
    if false == this.LeftEquipmentSelectionObj.activeSelf then
        this.LeftEquipmentSelectionObj:SetActive(true)
    end
    if false == this.ShareBtnObj.activeSelf then
        this.ShareBtnObj:SetActive(true)
    end
end

function M.SetPlayerCamera()
    if not this.allModelLoaded then
        return
    end
    if nil == UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera then
        return
    end
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform:SetParent(this.obj.transform, false)
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localPosition = Vector3.New(-5000, 226, -797)
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localEulerAngles = Vector3.New(9, 0, 0)
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localScale = Vector3.New(1,1,1)
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.fieldOfView = 67
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.nearClipPlane = 1
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.farClipPlane = 11.46
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.backgroundColor = Color.New(0, 0, 0, 0)
--    this.BackGround.layer = LayerConstants.Player
    if nil == this.renderTexture then  
        this.renderTexture = RenderTexture.GetTemporary(this.Tex_Model.width, this.Tex_Model.height, 16, 0)--RenderTextureFormat.ARGB32
        this.renderTexture.antiAliasing = 4
    end
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.gameObject:SetActive(true)
    this.Tex_Model.mainTexture = this.renderTexture
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.targetTexture = this.renderTexture
end

function M.ResetPlayerCamera()
    if nil == UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera then
        return
    end
    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform:SetParent(UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.ModelSlot.headUICamera, false)
    MessageManager.SendMessage(EventConstants.PLAYER_HEAD_VIEW_UPDATE);
end

return HeroPanel