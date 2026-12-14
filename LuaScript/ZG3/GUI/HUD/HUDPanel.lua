local UIUtils = require("ZG3/Utils/UIUtils")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local GuiUtils = ZG3.Utils.GuiUtils
local Utils = require("ZG3/Utils/Utils")
local HUDControllerBase = require("ZG3/GUI/HUD/HUDControllerBase")
local PlayerHUDController = require("ZG3/GUI/HUD/PlayerHUDController")
local NpcHUDController = require("ZG3/GUI/HUD/NpcHUDController")
local EnemyHUDController = require("ZG3/GUI/HUD/EnemyHUDController")
local LuaFightConstants = require("ZG3/Constants/LuaFightConstants")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local GeneralModelConfig = LTConfig.GeneralModelConfig
local RaidConfig = LTConfig.RaidConfig
local EnemyConfig = LTConfig.EnemyConfig
local ColorUtils = ZG3.Utils.ColorUtils
local ColorConfig = LTConfig.ColorConfig
local GeneralNpcConfig = LTConfig.GeneralNpcConfig
local ImageConfig = LTConfig.ImageConfig
local NormalNpcConfig = LTConfig.NormalNpcConfig
local TargetPosition = ZG3.GUI.HUD.TargetPosition
local RaidType = LT.Game.RaidType
local TouchNpcEvent = ZG3.GUI.Npc.TouchNpcEvent
local GameObject = UnityEngine.GameObject
local HUDLayout = ZG3.GUI.HUD.HUDLayout
local BuffConfig = LTConfig.BuffConfig
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")

local HUDPanel = 
{
    --ui
    container = nil,
    targetTemplate = nil,
    itemTemplates = {},
    --data
    itemDict = {},
    --const
    NPC_ASSIST_SPRITE_NAME = { "NpcAssist_Dialog", "NpcAssist_Open", "NpcAssist_Solve", "NpcAssist_Use"},
    ITEM_TEMPLATE_INDEX = {
        Text = 1,
        Sprite = 2,
        HPPlayer = 3,
        NpcTopIcon = 4,
        NpcTouchIcon = 5,
        PlayerTopIcon = 6,
        HPNormal = 7,
        GuYongBingIcon = 8,
        HPTriangle = 9,
        HPCircle = 10,
        EP = 11,
        HPOwn = 12,
        EnemyHP = 13,
        FindTip = 14,
    },
}
local this = HUDPanel 

function HUDPanel.Awake(go)
    this.transform = go.transform
    this.container = UIUtils.FindChildGo(go, "Panel")
    this.targetTemplate = UIUtils.FindChildGo(go, "Templates/TargetTemplate")
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/TextTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/SpriteTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/HPTemplatePlayer"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/NpcTopIconTemplate"))
    --table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/ResistSpriteTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/NpcTouchIconTemplate"))
    --table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/MechTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/PlayerTopIconTemplate"))
    --table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/LevelTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/HPTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/GuYongBingIconTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/HPTemplateTriangle"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/HPTemplateCircle"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/EPTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/OwnHPTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/EnemyHPTemplate"))
    table.insert(this.itemTemplates, UIUtils.FindChildGo(go, "Templates/FindTemplate"))
    
    LuaUIMgr.hudPanel = this

    local myUnit = LuaDataMgr.gameDataMgr.myPlayerUnit
    if myUnit ~= nil and myUnit.hudController == nil then
        this.CreatePlayer(myUnit)
    end
end

function HUDPanel.OnDestroy()
    LuaUIMgr.hudPanel = nil
end

function HUDPanel.CreateTarget(unit, controller)
    --TargetTemplate被作为GameObject创建，挂在HUDPanel下的Panel中
    local hudObj = NGUITools.AddChild(this.container, this.targetTemplate)
    hudObj:SetActive(true)
    local tp = hudObj:GetComponent(typeof(TargetPosition))
    tp.target = unit.PlayerObj
    tp.unit = unit
    tp.deadHide = true
    hudObj.name = tostring(unit.Pid)
    this.itemDict[tostring(unit.Pid)] = hudObj
    local hud = UIUtils.GetLuaComponentTable(hudObj)
    if (hud == nil) then
        return nil
    end
    unit.hudController = controller
    hud.pid = unit.Pid
    hud.controller = controller
    hud.gameObject = hudObj
    hud.transform = hudObj.transform
    hud.layout = hudObj:GetComponent(typeof(HUDLayout))
    controller.hud = hud
    controller:OnRefreshHeight()   --计算hud的高度
    return hud
end

function HUDPanel.AddFindTip(hud, anchor)
	local findTipObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.FindTip])
    GuiUtils.OffsetDepthRecursively(findTipObj, hud.controller.depthOffset)
    hud.layout:Add(findTipObj:GetComponent(typeof(UIWidget)), anchor)
    return findTipObj
end

function HUDPanel.AddText(hud, text, anchor)
    local nameObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.Text])
    local label = nameObj:GetComponent(typeof(UILabel))
    label.text = text
    GuiUtils.OffsetDepthRecursively(nameObj, hud.controller.depthOffset)
    hud.layout:Add(label, anchor)
    return nameObj
end

function HUDPanel.AddSprite(hud, atlas, spriteName, anchor)
    local spriteObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.Sprite])
    local sprite = spriteObj:GetComponent(typeof(UISprite));

    if atlas ~= nil then sprite.atlas = atlas end
    sprite.spriteName = spriteName
    sprite:MakePixelPerfect()
    GuiUtils.OffsetDepthRecursively(spriteObj, hud.controller.depthOffset)
    hud.layout:Add(sprite, anchor)

    return spriteObj
end

function HUDPanel.AddHp(hud, anchor, isPlayer)
    local hpObj
    if isPlayer then
        hpObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.HPPlayer])
        local table = UIUtils.GetLuaComponentTable(hpObj)
        table:Init(hpObj, table.HP_TYPE.Player)
    elseif LuaDataMgr.gameDataMgr.devProfile.hpType2 == 2 then
        hpObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.HPTriangle])
        local table = UIUtils.GetLuaComponentTable(hpObj)
        table:Init(hpObj, table.HP_TYPE.TriangleHp)
    elseif LuaDataMgr.gameDataMgr.devProfile.hpType2 == 3 then
        hpObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.HPCircle])
        local table = UIUtils.GetLuaComponentTable(hpObj)
        table:Init(hpObj, table.HP_TYPE.Circle)
    else
        hpObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.HPNormal])
        local table = UIUtils.GetLuaComponentTable(hpObj)
        table:Init(hpObj, table.HP_TYPE.Normal)
    end
    GuiUtils.OffsetDepthRecursively(hpObj, hud.controller.depthOffset)
    hud.layout:Add(hpObj:GetComponent(typeof(UIWidget)), anchor)
    return hpObj
end

function HUDPanel.AddSimpleHudTemplate(hud, templateIndex, anchor)
    local widgetObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[templateIndex])
    local widget = widgetObj:GetComponent(typeof(UIWidget))

    GuiUtils.OffsetDepthRecursively(widgetObj, hud.controller.depthOffset)
    hud.layout:Add(widget, anchor)
    return widgetObj
end

function HUDPanel.AddEnemyHPTemplate(hud, name, level, hpRate, anchor)
    local enemyHPObj = NGUITools.AddChild(hud.gameObject, this.itemTemplates[this.ITEM_TEMPLATE_INDEX.EnemyHP])
    local nameLabel = UIUtils.FindChildComponent(enemyHPObj, "NameLabel", UILabel)
    nameLabel.text = name
    local levelLabel = UIUtils.FindChildComponent(enemyHPObj, "HPBG/LevelBG/LevelLabel", UILabel)
    levelLabel.text = level
    local hpSprite = UIUtils.FindChildComponent(enemyHPObj, "HPBG/HP", UISprite)
    hpSprite.fillAmount = hpRate

    GuiUtils.OffsetDepthRecursively(enemyHPObj, hud.controller.depthOffset)
    hud.layout:Add(enemyHPObj:GetComponent(typeof(UIWidget)), anchor)
    return enemyHPObj
end

function HUDPanel.DestroyTarget(pid)
    local pidStr = tostring(pid)
    local go = this.itemDict[pidStr]
    if go ~= nil then
        local tempCoroutine = go:GetComponent(typeof(TargetPosition)).unit.hudController.HideHpCoroutine
        if nil ~= tempCoroutine then
            CoroutineMgr.CancelCoroutine(tempCoroutine)
        end
        GameObject.Destroy(go)
        this.itemDict[pidStr] = nil
    end

end

function HUDPanel.CreateRobot(unit)
    local hud = this.CreateTarget(unit, HUDControllerBase.New(unit))
    hud.gameObject:GetComponent(typeof(TargetPosition)).deadHide = false

    local name = unit.ClientData.Name
    local nameObj = this.AddText(hud, name, 4)
    hud.controller.nb = nameObj:GetComponent(typeof(UILabel))
    hud.controller:ShowName(true)

    hud.controller:OnCampChange()
    hud.controller:RefreshHudDepth()
    hud.layout:AutoLayout()
end

function HUDPanel.CreateOtherPlayer(unit)
    local hero = UnityClassUtils.HeroMgr.Instance:GetOtherHero(tostring(unit.Pid))
    if (hero == nil) then return end
    
    local hud = this.CreateTarget(unit, HUDControllerBase.New(unit))
    hud.gameObject:GetComponent(typeof(TargetPosition)).deadHide = false
    hud.controller.playerHero = hero
    local name = unit.ClientData.Name
    local level = tostring(hud.controller.playerHero.level)
    local hpRate = hud.controller.playerHero.hp / hud.controller.playerHero.hpMax
    local enemyHPObj = this.AddEnemyHPTemplate(hud, name, level, hpRate, 7)
    hud.controller.EnemyHP = enemyHPObj
    hud.controller.nb = enemyHPObj:GetComponent(typeof(UILabel))
    hud.controller:ShowName(true)
    enemyHPObj:SetActive(true)

    hud.controller:OnCampChange()
    hud.controller:RefreshHudDepth()
    hud.layout:AutoLayout()
end

function HUDPanel.CreatePet(unit)
    local hud = this.CreateTarget(unit, HUDControllerBase.New(unit))
    local targetPosition = hud.gameObject:GetComponent(typeof(TargetPosition))
    targetPosition.deadHide = false

    -- local name = unit.ClientData.Name
    -- name = "tetsPetName"
    -- local nameObj = this.AddText(hud, name, 4)
    -- hud.controller.nb = nameObj:GetComponent(typeof(UILabel))
    -- hud.controller:ShowName(true)

    local topIconObj = this.AddSimpleHudTemplate(hud, this.ITEM_TEMPLATE_INDEX.PlayerTopIcon, 7)
    hud.controller.playerTopIcon = topIconObj:GetComponent(typeof(UIWidget))
    hud.controller.playerHungry1 = topIconObj.transform:Find("Hungry1")
    hud.controller.playerHungry2 = topIconObj.transform:Find("Hungry2")

    --饱食度
    hud.controller:RefreshPetHud()
    hud.controller:OnCampChange()
    hud.controller:RefreshHudDepth()
    hud.layout:AutoLayout()
end


function HUDPanel.CreatePlayer(unit)
    local hud = this.CreateTarget(unit, PlayerHUDController.New(unit))
    hud.gameObject:GetComponent(typeof(TargetPosition)).deadHide = false

--    local hpObj = this.AddHp(hud, 1, true)
--    hud.controller.hp = UIUtils.GetLuaComponentTable(hpObj)

--    local modelCfg = GeneralModelConfig.GetConfig(unit.ClientData.ModelId)
--    hud.controller.hp:SetUISize(modelCfg ~= nil and modelCfg.BloodPanelSize or 4)

--    local name = unit.ClientData.Name
--    local nameObj = this.AddText(hud, name, 4)
--    hud.controller.nb = nameObj:GetComponent(typeof(UILabel))
--    hud.controller.nb.effectStyle = UILabel.Effect.Outline
--    hud.controller.nb.effectDistance = Vector2.New(2, 2)
--    if unit.State.IsMe then
--        hud.controller:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.PlayNameColor))
--        hud.controller.nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.PlayNameOutline)
--        hud.controller:SetHpColor(ColorUtils.GetConfigColor(ColorConfig.PVPMyHPColor))
--    end

    local topIconObj = this.AddSimpleHudTemplate(hud, this.ITEM_TEMPLATE_INDEX.PlayerTopIcon, 7)
    hud.controller.playerTopIcon = topIconObj:GetComponent(typeof(UIWidget))
    hud.controller.playerHungry1 = topIconObj.transform:Find("Hungry1")
    hud.controller.playerThirsty1 = topIconObj.transform:Find("Thirsty1")
    hud.controller.playerHungry2 = topIconObj.transform:Find("Hungry2")
    hud.controller.playerThirsty2 = topIconObj.transform:Find("Thirsty2")
    hud.controller.dirty1 = topIconObj.transform:Find("dirty1")
    hud.controller.Nooil1 = topIconObj.transform:Find("Nooil1")
    hud.controller.hpOwnObj = this.AddSimpleHudTemplate(hud, this.ITEM_TEMPLATE_INDEX.HPOwn, 7)
    hud.controller.hpOwn = hud.controller.hpOwnObj.transform:Find("HPBG/HP").gameObject:GetComponent(typeof(UISprite))
    -- 先这么写吧  反正只有自己有
    hud.controller.playerHero = UnityClassUtils.HeroMgr.Instance:GetHero(ConfigIdConstants.Config_Current_HeroId)
    hud.controller:RefreshHAndTHUD()
    --hud.controller:OnTeamChange()
--    hud.controller:RefreshTeamState()

    local raidId = LuaDataMgr.gameDataMgr.CurrentRaidId
    local raidCfg = RaidConfig.GetConfig(raidId)
--    hud.controller:ShowName(true)

--    local isShowHp = false
--    if Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
--        if raidCfg.Type == RaidType.PveShare then
--            if not LuaDataMgr.isInPeaceArea and (hud.controller.isInTeam or unit.Pid == LuaDataMgr.gameDataMgr.myId) then
--                isShowHp = true
--            end
--        else
--            isShowHp = true
--        end
--    end
--    hud.controller:ShowHp(isShowHp)
    --关宁校场需要加称谓
--    if raidCfg.Type == RaidType.Pvp then
--        local aimedObj = this.AddSprite(hud, nil, LuaFightConstants.PVP_CAMP_Huxiao, 3)
--        hud.controller.guanningIcon = aimedObj:GetComponent(typeof(UISprite))
--        hud.controller.guanningIcon.width = 38
--        hud.controller.guanningIcon.height = 38
--        hud.controller.guanningIcon.gameObject:SetActive(true)
--        hud.controller.nb.fontSize = 25
--        --关宁内角色头顶的组队标志不显示
--        hud.controller.playerTopIcon.gameObject:SetActive(false)
--    end
    hud.controller:OnCampChange()
--    hud.controller:OnHpChange()
--    hud.controller:OnShieldChange()
    hud.controller:RefreshHudDepth()
    hud.layout:AutoLayout()
end

function HUDPanel.CreateEnemy(unit)
    -- local cfg = EnemyConfig.GetConfig(unit.ClientData.SubType)

    local hud = this.CreateTarget(unit, EnemyHUDController.New(unit))
    hud.gameObject:GetComponent(typeof(TargetPosition)).deadHide = false
	
	local findTipObj = this.AddFindTip(hud, 4)
	hud.controller.findTipObj = findTipObj
	hud.controller.findTipAnimArr = findTipObj.transform:GetComponentsInChildren(typeof(UITweener))
	findTipObj:SetActive(false)
	
    -- local hpObj = this.AddHp(hud, 1, false)
    -- hud.controller.hp = UIUtils.GetLuaComponentTable(hpObj)

    --local modelCfg = GeneralModelConfig.GetConfig(unit.ClientData.ModelId)
    -- hud.controller.hp:SetUISize(cfg.UnitCost)

--    if cfg.ShowNameBar then
--        local nameObj = this.AddText(hud, cfg.Name, 4)
--        hud.controller.nb = nameObj:GetComponent(typeof(UILabel))
--        hud.controller:ShowName(true)
--    end
    --添加可被魅惑图标
    -- local aimedObj = this.AddSprite(hud, nil, LuaFightConstants.Meihuo_Icon, 7)
    -- hud.controller.meihuoIcon = aimedObj:GetComponent(typeof(UISprite))
    -- hud.controller.meihuoIcon.width = 32
    -- hud.controller.meihuoIcon.height = 34
    -- hud.controller.meihuoIcon.gameObject:SetActive(false)
    -- if unit.Buffs:ContainsKey(BuffConfig.ZhongNuZhuZha) then
        -- hud.controller:OnShowZhuZha(true)
    -- end
    -- hud.controller:OnHpChange()
    -- hud.controller:OnShieldChange()
	-- hud.controller:OnCampChange()
	hud.controller:RefreshHudDepth()
    hud.layout:AutoLayout()
end

function HUDPanel.CreateNpc(unit)
    local hud = this.CreateTarget(unit, NpcHUDController.New(unit))
    local npcHudController = hud.controller
    local npcCfg = GeneralNpcConfig.GetConfig(unit.ClientData.SubType)
    if npcCfg ~= nil then
        if npcCfg.NameDiaplay > 0 then
            local nameObj = this.AddText(hud, unit.ClientData.Name, 4)
            npcHudController.nb = nameObj:GetComponent(typeof(UILabel))
            npcHudController.nb.effectStyle = UILabel.Effect.Outline
            npcHudController:SetNameColor(ColorUtils.GetConfigColor(ColorConfig.NpcNameColor))
            npcHudController.nb.effectColor = ColorUtils.GetConfigColor(ColorConfig.NpcNameOutline)
            npcHudController.nb.effectDistance = Vector2.New(2, 2)
--            npcHudController:ShowName(true)

            if npcCfg.Type == LT.Game.NpcType.Common then
                local normalNpcCfg = NormalNpcConfig.GetConfig(unit.ClientData.SubType)
                if normalNpcCfg ~= nil and normalNpcCfg.TopIcon > 0 then
                    local cfg = ImageConfig.GetConfig(normalNpcCfg.TopIcon)
                    if cfg ~= nil then
                        local go = this.AddSprite(hud, itemTemplates[this.ITEM_TEMPLATE_INDEX.NpcTopIcon]:GetComponent(typeof(UISprite)).atlas, cfg.ImgName, 7)
                        go:SetActive(true)
                    end
                end
            end
        end
        --灵头顶上要显示种类名称
        if unit.ClientData.SubType == NormalNpcConfig.LingNpc then
            local spirits = LuaDataMgr.gameDataMgr.myPlayerInfo.InfoSpirit.Spirits
            for i = 0,spirits.Count do
                if spirits[i].SpiritInstanceId == unit.lingInstanceId then
                    hud.controller:OnLingNpcNameRefresh(spirits[i].SpiritState)
                    break
                end
            end
        end
        hud.layout:AutoLayout()
        if npcCfg.CanChoose and npcCfg.ButtonType > 0 then
            local touchSpriteName = this.NPC_ASSIST_SPRITE_NAME[npcCfg.ButtonType];
            local touchButton = this.AddSimpleHudTemplate(hud, this.ITEM_TEMPLATE_INDEX.NpcTouchIcon, npcCfg.NameDiaplay > 0 and 5 or 7);
            npcHudController.npcTouchIcon = touchButton:GetComponent(typeof(UISprite))
            npcHudController.npcTouchIcon.spriteName = touchSpriteName
            touchButton:GetComponent(typeof(TouchNpcEvent)).npcPId = unit.Pid
            hud.layout:AutoLayout()
            if npcCfg.NameDiaplay == 0 then
                npcHudController.npcTouchIcon.pivot = UIWidget.Pivot.Center
                npcHudController.npcTouchIcon.transform.localPosition = Vector3.New(0, 50, 0)
            end
        end
    end
end

return HUDPanel