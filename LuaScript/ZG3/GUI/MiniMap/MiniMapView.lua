local UIUtils = require("ZG3/Utils/UIUtils")
local LuaComponent = ZG3.Lua.LuaComponent
local EventConstants = require("ZG3/Constants/EventConstants")
local LuaUtils = ZG3.Utils.LuaUtils
local GuiUtils = ZG3.Utils.GuiUtils
local PanelId = require("ZG3/GUI/Engine/PanelId")
local GameConfig = LTConfig.GameConfig
local RaidConfig = LTConfig.RaidConfig
local SceneConfig = LTConfig.SceneConfig
local ImageConfig = LTConfig.ImageConfig
local EnemyConfig = LTConfig.EnemyConfig
local GeneralItemConfig = LTConfig.GeneralItemConfig
local UnitSelectConfig = LTConfig.UnitSelectConfig
local EntityType = LT.Game.EntityType
local UnitState = LT.Game.UnitState
local Quaternion = UnityEngine.Quaternion
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local LogUtils = LTClient.Utils.LogUtils
local UnitSelectorImp = ZG3.Engine.UnitSelectorImp
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
--local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local LanguageString = ZG3.Language.LanguageString
local GatherConfig = LTConfig.GatherConfig
local MessageManager = require("ZG3/Manager/MessageManager")
local ZG3Main = ZG3.ZG3Main
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local BaseUnitUtils = LTClient.Utils.BaseUnitUtils
local GameDataMgr = LuaDataMgr.gameDataMgr.Instance
local CameraManager = LuaDataMgr.gameDataMgr.cameraManager
local ShopConfig = LTConfig.ShopConfig
local TrapConfig = LTConfig.TrapConfig
local AdsMgr = ZG3.GUI.GoogleMobileAds.GoogleMobileAdsScript.Instance

MiniMapView = {
--ping 插一脚
    --1 Green, 2 Yellow, 3 Red
    presentPingType = 1,
    PingSpriteTable = {},
    pingDeltaTime = 0,
    PING_STIP_TIME = 1,
--end
    open = 1,
    zoomX = 7.5, --10 视野10米, 5 视野20米 ? 100/??
    zoomY = 7.5,
    width = 212,
    height = 212,
    maskWidth = 208,
    maskHeight = 208,
    -- terrainWidth = 300,
    -- terrainHeight = 300,
    textureWidth = 684,
    textureHeight = 684,
    textureScale = 1,
    blurRadiusMin = 2.0,
    blurRadiusMax = 2.0,

    ----14,69,28,48,54,237,133,108
            -- this.anchorPointX = sceneCfg.MiniMapPos[1]
            -- this.anchorPointZ = sceneCfg.MiniMapPos[2]
            -- local anchorPoint2X = sceneCfg.MiniMapPos[3]
            -- local anchorPoint2Z = sceneCfg.MiniMapPos[4]
            -- this.textureAnchorPointX = sceneCfg.MiniMapPos[5]
            -- this.textureAnchorPointY = sceneCfg.MiniMapPos[6]

    anchorPointX = 0,
    anchorPointZ = 0,
    textureAnchorPointX = 16,
    textureAnchorPointZ = 16,

    --采集物种类较多，直接走配置，key对应配置
    gatherResTemplateTable = {},

    --人物+怪物
    mapUnitTable = {},
    friendTable = {},
    mapSpriteTable = {},

    --建筑 家具
    buildingBaseTable = {},
    buildingBaseSpriteTable = {},

    --采集物
    gatherResTable = {},
    gatherResSpriteTable = {},

    mapItemTable = {},
    mapItemSpriteTable = {},
    cameraAngle = 0,
    MAP_PATH_FORMATTER = "Res/Textures/UI/Content/MiniMap/Map/%s.png",
    MAP_PATH_FORMATTER_BUNDLE = "Res/Textures/UI/Content/MiniMap/Map/%s.tex",
    MAP_SHADER_PATH = "Unlit/Transparent ColoredRing",
    aliveSpriteName = "map_friend",
    mySpriteName = "map_myself",
    deadSpriteName = "map_dead",
    myDeadSpriteName = "map_myself_dead",

    enermySpriteName = "map_enemy", --敌人和带攻击性怪物
    enermy2SpriteName = "map_enemy2",   --没有攻击性怪物,小鹿

    showOutRangeUnit = false,
    rangeDistance = 7,  --配表吧
}

local this = MiniMapView

function MiniMapView.Awake(go)

--LuaTemplate Start
    this.gameObject = go
    local transform = go.transform
    this.LuaComponent = go:GetComponent(typeof(LuaComponent))
    this.MiniMapViewPanel = go:GetComponent(typeof(UIPanel))
    this.UnitContainerObject = transform:Find('UnitContainer').gameObject
    --敌人,带攻击性
    this.UnitSprite = transform:Find('UnitContainer/Unit').gameObject:GetComponent(typeof(UISprite))
    --敌人，不带攻击性,中立
    this.Enermy2Sprite = transform:Find('UnitContainer/Enermy2').gameObject:GetComponent(typeof(UISprite))
    --camp4 如宠物
    this.Camp4Spr = transform:Find('UnitContainer/Camp4Spr').gameObject:GetComponent(typeof(UISprite))
    -- 载具
    this.MountSprite = transform:Find('UnitContainer/Mount').gameObject:GetComponent(typeof(UISprite))
    --trap
    this.TrapSprite = transform:Find('UnitContainer/Trap').gameObject:GetComponent(typeof(UISprite))
	this.GraveSprite = transform:Find('UnitContainer/Grave').gameObject:GetComponent(typeof(UISprite))
	this.HomeSprite = transform:Find('UnitContainer/HomeBox').gameObject:GetComponent(typeof(UISprite))
    this.PlayerObject = transform:Find('UnitContainer/Player').gameObject
    this.PlayerSprite = this.PlayerObject:GetComponent(typeof(UISprite))
    this.PlayerWidget = this.PlayerObject:GetComponent(typeof(UIWidget))
    this.OtherPlayerObject = transform:Find('UnitContainer/OtherPlayer').gameObject
    this.OtherPlayerSprite = this.OtherPlayerObject:GetComponent(typeof(UISprite))
    this.OtherPlayerWidget = this.OtherPlayerObject:GetComponent(typeof(UIWidget))
    this.NpcObject = transform:Find('UnitContainer/Npc').gameObject
    this.NpcSprite = this.NpcObject:GetComponent(typeof(UISprite))
    this.NpcWidget = this.NpcObject:GetComponent(typeof(UIWidget))
    this.FriendObject = transform:Find('UnitContainer/Friend').gameObject
    this.FriendSprite = this.FriendObject:GetComponent(typeof(UISprite))
    this.FriendWidget = this.FriendObject:GetComponent(typeof(UIWidget))

    this.buildingBaseSprite = transform:Find('UnitContainer/Furniture').gameObject:GetComponent(typeof(UISprite))

    this.BtnGridsGo = go.transform:Find("BtnGrids")
    this.BtnGrids = this.BtnGridsGo.gameObject:GetComponent(typeof(UIGrid))
    this.NoviceGift = this.BtnGridsGo.transform:Find("NoviceGift")
    this.NoviceGiftTitleLabel = this.BtnGridsGo.transform:Find("NoviceGift/NoviceGiftBG/Title"):GetComponent(typeof(UILabel))
    this.NoviceGiftLabel = this.BtnGridsGo.transform:Find("NoviceGift/NoviceGiftBG/CountDownLabel"):GetComponent(typeof(UILabel))
    this.NoviceGiftIcon = this.BtnGridsGo.transform:Find("NoviceGift/NoviceGiftBG/NoviceGiftIcon"):GetComponent(typeof(UISprite))
    this.NoviceGift.name = "Gift1"

    this.PushGift = this.BtnGridsGo.transform:Find("PushGift")
    this.PushGiftTitleLabel = this.BtnGridsGo.transform:Find("PushGift/NoviceGiftBG/Title"):GetComponent(typeof(UILabel))
    this.PushGiftLabel = this.BtnGridsGo.transform:Find("PushGift/NoviceGiftBG/CountDownLabel"):GetComponent(typeof(UILabel))
    this.PushGiftIcon = this.BtnGridsGo.transform:Find("PushGift/NoviceGiftBG/NoviceGiftIcon"):GetComponent(typeof(UISprite))
    this.PushGift.name = "Gift0"
    
    this.PushGift.gameObject:SetActive(false)


    -- ads btn
    this.AdsBtnNode = go.transform:Find("AdsBtnNode")  --按钮主节点
    this.AdsCdLabel = this.AdsBtnNode.transform:Find("AdsCdLabel"):GetComponent(typeof(UILabel))    --cd文本
    this.AdsBtn = this.AdsBtnNode.transform:Find("AdsBtn")  --正常状态
    this.AdsBtnGray = this.AdsBtnNode.transform:Find("AdsBtnGray")  --灰色状态
    -- 默认隐藏
    this.AdsBtnNode.gameObject:SetActive(false)
    -- ads btn end

    this.StoreBtn = go.transform:Find("Store_Btn").gameObject

    this.ClanBtn = go.transform:Find("Clan_Btn").gameObject
    this.ClanBtnGetTipGo = go.transform:Find("Clan_Btn/PromptIcon").gameObject
    --GatherRes
    local GatherResTransform = transform:Find("UnitContainer/GatherRes")
    for i=0,GatherResTransform.childCount-1 do
        local child = GatherResTransform:GetChild(i)
        this.gatherResTemplateTable[child.name] = child
    end

    this.SwitchContainerObject = transform:Find('SwitchContainer').gameObject
    this.MapMaskObject = transform:Find('SwitchContainer/MapMask').gameObject
    this.MapMaskPanel = this.MapMaskObject:GetComponent(typeof(UIPanel))
    this.MapBgObject = transform:Find('SwitchContainer/MapMask/MapBg').gameObject
    this.MapBgSprite = this.MapBgObject:GetComponent(typeof(UISprite))
    this.MapBgWidget = this.MapBgObject:GetComponent(typeof(UIWidget))
    this.MapTextureMaskObject = transform:Find('SwitchContainer/MapMask/MapTextureMask').gameObject
    this.UnitContainerLiveTransform = transform:Find('SwitchContainer/MapMask/MapTextureMask/UnitContainerLive')
    this.UnitContainerPanelObject = transform:Find('SwitchContainer/MapMask/MapTextureMask/UnitContainerLive/UnitContainerPanel').gameObject
    this.UnitContainerPanel = this.UnitContainerPanelObject:GetComponent(typeof(UIPanel))
    this.UnitContainerInnerObject = transform:Find('SwitchContainer/MapMask/MapTextureMask/UnitContainerLive/UnitContainerPanel/UnitContainerInner').gameObject
    this.ObjectContainerLiveTransform = transform:Find('SwitchContainer/MapMask/MapTextureMask/ObjectContainerLive')
    this.ObjectContainerPanelObject = transform:Find('SwitchContainer/MapMask/MapTextureMask/ObjectContainerLive/ObjectContainerPanel').gameObject
    this.ObjectContainerPanel = this.ObjectContainerPanelObject:GetComponent(typeof(UIPanel))
    this.ObjectContainerInnerObject = transform:Find('SwitchContainer/MapMask/MapTextureMask/ObjectContainerLive/ObjectContainerPanel/ObjectContainerInner').gameObject
    this.MapContainerPanelObject = transform:Find('SwitchContainer/MapMask/MapTextureMask/MapContainer/MapContainerPanel').gameObject
    this.MapContainerPanel = this.MapContainerPanelObject:GetComponent(typeof(UIPanel))
    this.MapObject = transform:Find('SwitchContainer/MapMask/MapTextureMask/MapContainer/MapContainerPanel/Map').gameObject
    this.MapTexture = this.MapObject:GetComponent(typeof(UITexture))

    this.Map_all_Transform = transform:Find('SwitchContainer/MapMask/MapTextureMask/MapContainer/MapContainerPanel/Map_all')
    this.MapSprite = this.Map_all_Transform.gameObject:GetComponent(typeof(UISprite))

    --OtherIcons
    this.PingGreenSingle = UIUtils.FindChildGo(go, "SignalIntensity/SignalBG/Green")
    this.PingYellowSingle = UIUtils.FindChildGo(go, "SignalIntensity/SignalBG/Yellow")
    this.PingRedSingle = UIUtils.FindChildGo(go, "SignalIntensity/SignalBG/Red")
    table.insert(this.PingSpriteTable, 1, this.PingGreenSingle)
    table.insert(this.PingSpriteTable, 2, this.PingYellowSingle)
    table.insert(this.PingSpriteTable, 3, this.PingRedSingle)
    this.CurrentMapNameLabel = UIUtils.FindChildComponent(go, "Location/LocationLabel", UILabel)
--LuaTemplate End
    this.LuaComponent = go:GetComponent(typeof(LuaComponent))
    --PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.PLAYER_AND_SCENE_LOADED, this.InitMap)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.MESSAGE_START_LOAD_GATHER_GRASS, this.InitMap)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.SYNC_ENTER_SCENE, this.RemoveObjects)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.ADD_MAP_UNIT, this.AddMapUnit)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.ADD_NPC, this.AddMapUnit)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.REMOVE_MAP_UNIT, this.RemoveMapUnit)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.REMOVE_NPC, this.RemoveNpc)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.RAID_CAMP_CHANGE, this.RaidCampChange)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.RUNE_ADD, this.AddItem)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.RUNE_REMOVE, this.RemoveItem)
    --team
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.TEAM_MATCH_DELETE_MENBER, this.UpdateTeam)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.TEAM_DISMISS, this.UpdateTeam)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.TEAM_MENBER_JOIN, this.UpdateTeam)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.LEAVE_TEAM, this.UpdateTeam)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.KICK_TEAM_BY_LEADER, this.UpdateTeam)

    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.MESSAGE_REFRESH_PING, this.RefreshPing)

    --建筑相关
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.ADD_FURNITURE, this.AddBuildingBase)
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.SHOW_NEXT_HOME, this.AddNextBuildingGo)
    -- PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.UPDATE_FURNITURE, this.UpdateBuildingBase)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.REMOVE_FURNITURE, this.RemoveBuildingBase)
    --采集物
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.ADD_GATHER_RES, this.AddGatherRes)
    -- PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.UPDATE_GATHER_RES, this.UpdateGatherRes)
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.REMOVE_GATHER_RES, this.RemoveGatherRes)

    PanelMsgManager.RegisterButtonHandler(this.LuaComponent,EventConstants.SWITCH_MINI_MAP, this.OnSwitchClick)
    PanelMsgManager.RegisterButtonHandler(this.LuaComponent,EventConstants.OPEN_BIG_MAP, this.OnOpenMapClick)

    PanelMsgManager.RegisterButtonHandler(this.LuaComponent,EventConstants.BC_MESSAGE_GAMESETTING_SHOW_CLICK, this.OnOpemSettingClick)

    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_MESSAGE_CLICK_HELP, this.OnHelpClick)
    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_MESSAGE_CLICK_ADS, this.OnAdsClick)
    PanelMsgManager.RegisterHandler(this.LuaComponent, EventConstants.MESSAGE_REFRESH_ADS_STATE, this.RefreshAdsCountDown)

    PanelMsgManager.RegisterHandler(this.LuaComponent, EventConstants.MESSAGE_NEWER_GIFT_STATE, this.RefreshNewerCountDown)
    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_MESSAGE_MINIMAP_VIEW_NEWER_CLICK, this.OnNewerClick)
    
    PanelMsgManager.RegisterHandler(this.LuaComponent, EventConstants.MESSAGE_PUSH_GIFT_STATE, this.RefreshPushGiftCountDown)
    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_PUSH_GIFT_TICK, this.OnPushGift)

    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_MESSAGE_CLAN_SCENE_CLAN_BTN_CLICK, this.OnClanBtnClick)
    PanelMsgManager.RegisterHandler(this.LuaComponent, EventConstants.MESSAGE_GET_CLAN_REWARD_STATE, this.RefreshClanRewardCanGet)

    this.RefreshNewerCountDown(nil)
    this.RefreshAdsCountDown(nil)

    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_MESSAGE_EXCHANGE_STORE_CLICK_LAB, this.OnShowExchangeStore)
    
    this.myPidString = tostring(GameDataMgr.myPlayerInfo.Pid)

    LuaUIMgr.miniMapView = this
	this.haveOneHomeBox=false
end

function MiniMapView.OnDestroy()
    LuaUIMgr.miniMapView = nil
end

function MiniMapView.GetMapUnitTable()
    return this.mapUnitTable
end

function MiniMapView.OnSwitchClick(msg)
    if 1 == this.open then
        this.gameObject.transform:Find("SwitchContainer"):GetComponent(typeof(TweenScale)):PlayForward()
        this.gameObject.transform:Find("SwitchContainer"):GetComponent(typeof(TweenPosition)):PlayForward()
        this.gameObject.transform:Find("SwitchContainer"):GetComponent(typeof(TweenAlpha)):PlayForward()
        this.gameObject.transform:Find('SwitchButton/arrowContainer'):GetComponent(typeof(TweenRotation)):PlayForward()
        this.open = 0
    else
        this.gameObject.transform:Find("SwitchContainer"):GetComponent(typeof(TweenScale)):PlayReverse()
        this.gameObject.transform:Find("SwitchContainer"):GetComponent(typeof(TweenPosition)):PlayReverse()
        this.gameObject.transform:Find("SwitchContainer"):GetComponent(typeof(TweenAlpha)):PlayReverse()
        this.gameObject.transform:Find('SwitchButton/arrowContainer'):GetComponent(typeof(TweenRotation)):PlayReverse()
        this.open = 1
    end
end

function MiniMapView.OnOpenMapClick(msg)
    PanelManager.CheckShow(PanelId.MAP_VIEW, nil)
end

function MiniMapView.OnOpemSettingClick()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.SYSTEMSETTING, nil)
end

local function CheckActive(rangeX, rangeY)

    if rangeX < -this.maskWidth/2 then--/this.textureScale then
        rangeX = -this.maskWidth/2--/this.textureScale
        return false
    end
    if rangeX > this.maskWidth/2 then--/this.textureScale then
        rangeX = this.maskWidth/2--/this.textureScale
        return false
    end
    if rangeY < -this.maskHeight/2 then--/this.textureScale then
        rangeY = -this.maskHeight/2--/this.textureScale
        return false
    end
    if rangeY > this.maskHeight/2 then--/this.textureScale then
        rangeY = this.maskHeight/2--/this.textureScale
        return false
    end

    return true

end

function MiniMapView.InitMap(msg)

    --clear first
    local msg2 = {}
    msg2.Body = false
    this.RemoveObjects(msg2)

    this.showOutRangeUnit = false
    local raidCfg = RaidConfig.GetConfig(GameDataMgr.CurrentRaidId);
    if nil ~= raidCfg and nil ~= raidCfg.Name then

        -- this.SceneNameLabelLabel.text = LanguageString.GetLang(raidCfg.Name)
        this.CurrentMapNameLabel.text = LanguageString.GetLang(raidCfg.Name)
        if UnityClassUtils.GameDataMgr.CurrentRaidId == UnityClassUtils.RaidConfig.Home
            or UnityClassUtils.GameDataMgr.CurrentRaidId == UnityClassUtils.GameConfig.ClanRaidId then
            this.CurrentMapNameLabel.color = UnityClassUtils.ColorGreen_BluePrintPanel
        else
            this.CurrentMapNameLabel.color = UnityClassUtils.ColorRed_Location
        end
        --设置旋转角度
        this.RaidCampChange(nil)

        local sceneCfg = SceneConfig.GetConfig(raidCfg.SceneId)
        if nil ~= sceneCfg and nil ~= sceneCfg.MiniMapPic and nil ~= sceneCfg.MiniMapPos then
            if sceneCfg.MapEnemyDisplay ~= nil and sceneCfg.MapEnemyDisplay == true then
                this.showOutRangeUnit = true
            end

            if nil ~= GameConfig.MiniMapBlur and nil ~= GameConfig.MiniMapBlur[1] and nil ~= GameConfig.MiniMapBlur[2] then
                this.blurRadiusMin = GameConfig.MiniMapBlur[1]
                this.blurRadiusMax = GameConfig.MiniMapBlur[2]
            else
                this.blurRadiusMin = 2.0
                this.blurRadiusMax = 2.0
            end
            if nil ~= sceneCfg.MiniMapScale and sceneCfg.MiniMapScale > 0 then
                this.textureScale = sceneCfg.MiniMapScale
            else
                this.textureScale = 1
            end
            -- local imageCfg = ImageConfig.GetConfig(sceneCfg.MiniMapPic[1])
            -- if nil ~= imageCfg then
            --     this.textureWidth = sceneCfg.MiniMapPic[2]
            --     this.textureHeight = sceneCfg.MiniMapPic[3]
            -- end

            --14,69,28,48,54,237,133,108
            this.anchorPointX = sceneCfg.MiniMapPos[1]
            this.anchorPointZ = sceneCfg.MiniMapPos[2]
            local anchorPoint2X = sceneCfg.MiniMapPos[3]
            local anchorPoint2Z = sceneCfg.MiniMapPos[4]
            this.textureAnchorPointX = sceneCfg.MiniMapPos[5]
            this.textureAnchorPointY = sceneCfg.MiniMapPos[6]
            local textureAnchorPoint2X = sceneCfg.MiniMapPos[7]
            local textureAnchorPoint2Y = sceneCfg.MiniMapPos[8]

            -- this.anchorPointX = -20
            -- this.anchorPointZ = -20
            -- local anchorPoint2X = 20
            -- local anchorPoint2Z = 20
            -- this.textureAnchorPointX = 62
            -- this.textureAnchorPointY = 62
            -- local textureAnchorPoint2X = 560
            -- local textureAnchorPoint2Y = 560

            if nil ~= anchorPoint2X and nil ~= anchorPoint2Z and nil ~= textureAnchorPoint2X and nil ~= textureAnchorPoint2Y then
                this.zoomX = (textureAnchorPoint2X - this.textureAnchorPointX)/(anchorPoint2X - this.anchorPointX)
                this.zoomY = (textureAnchorPoint2Y - this.textureAnchorPointY)/(anchorPoint2Z - this.anchorPointZ)
            end

            this.SetTexture(nil)
        end

        --兑换商店入口
        local isCanShowExchange = false
        local shopConfig = ShopConfig.GetConfig(14500002)
        --print(shopConfig)
        if shopConfig ~= nil then
            for i = 1, #shopConfig.RelatedId do
                --print("关联场景:"..shopConfig.RelatedId[i])
                --print("当前场景:"..raidCfg.SceneId)
                if shopConfig.RelatedId[i] == raidCfg.SceneId then
                    isCanShowExchange = true
                end
            end
        end
        this.StoreBtn:SetActive(isCanShowExchange)

        this.ClanBtn:SetActive(raidCfg.Id == GameConfig.ClanRaidId)
        if raidCfg.Id == GameConfig.ClanRaidId then
            this.RefreshClanRewardCanGet()
        end
    end

    this.mapUnitTable[this.myPidString] = GameDataMgr.myPlayerUnit
    local playerSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.PlayerSprite.gameObject)
    playerSpr:SetActive(true);
    playerSpr.transform.localPosition = Vector3.New(0, 0, 0)
    this.mapSpriteTable[this.myPidString] = playerSpr:GetComponent(typeof(UISprite))
    -- this.mapSpriteTable[this.myPidString].transform.localScale = Vector3(1.0/this.textureScale, 1.0/this.textureScale, 0)

    --AFTER_MINI_MAP_INITED
    MessageManager.SendMessage(EventConstants.AFTER_MINI_MAP_INITED, nil)
end

function MiniMapView.RemoveObjects(msg)
    local isreconnect = msg.Body
    if not isreconnect then
        this.mapUnitTable = {}
        --LogUtils.Debug("clear mapSpriteTable")
        for key, value in pairs(this.mapSpriteTable) do
            UnityEngine.Object.Destroy(value.gameObject)
        end
        this.mapSpriteTable = {}

        this.mapItemTable = {}
        for key, value in pairs(this.mapItemSpriteTable) do
            UnityEngine.Object.Destroy(value)
        end
        this.mapItemSpriteTable = {}
    end
end

function MiniMapView.RaidCampChange(msg)
    --map texture rotate
    -- Debugger.Log("CameraManager.cameraHorizonAngle")
    -- Debugger.Log(CameraManager.cameraHorizonAngle)
    this.cameraAngle = -90 - CameraManager.cameraHorizonAngle
    this.MapContainerPanelObject.transform.localEulerAngles = Vector3.New(0, 0, this.cameraAngle)
    --this.MapContainerPanelObject.transform.localEulerAngles = Vector3.New(0, 0, this.cameraAngle)
    this.UnitContainerLiveTransform.localEulerAngles = Vector3.New(0, 0, this.cameraAngle)
    this.ObjectContainerLiveTransform.localEulerAngles = Vector3.New(0, 0, this.cameraAngle)
    --this.UnitContainerPanelObject.transform.localEulerAngles = Vector3.New(0, 0, this.cameraAngle)
    for key, value in pairs(this.mapSpriteTable) do
        value.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
    end
end

function MiniMapView.SetTexture(texture)
    this.MapSprite.material.shader.SetGlobalFloat("_RadiusMin", this.blurRadiusMin)
    this.MapSprite.material.shader.SetGlobalFloat("_RadiusMax", this.blurRadiusMax)
    this.width = this.textureWidth
    this.height = this.textureHeight
    this.MapTexture.width = this.width
    this.MapTexture.height = this.height

    --this.maskWidth = this.MapMaskPanel.width
    --this.maskHeight = this.MapMaskPanel.height
    -- this.terrain = GameObject.Find("Terrain").gameObject--:GetComponent(typeof(Terrain))
    -- --this.terrain = LuaDataMgr.guiMgr.terrain
    -- if nil ~= this.terrain then
    --     Debugger.Log("terrain")
    --     this.terrainWidth = this.terrain.collider.bounds.size.x;
    --     this.terrainHeight = this.terrain.collider.bounds.size.z
    --     --this.terrainWidth = this.terrain.terrainData.size.x;
    --     --this.terrainHeight = this.terrain.terrainData.size.z;
    -- end

    -- this.zoomX = this.width/this.terrainWidth
    -- this.zoomY = this.height/this.terrainHeight
    -- this.UnitContainerPanelObject.transform.localScale = Vector3(this.textureScale, this.textureScale, 0)
    -- this.ObjectContainerPanelObject.transform.localScale = Vector3(this.textureScale, this.textureScale, 0)
    -- this.MapContainerPanelObject.transform.localScale = Vector3(this.textureScale, this.textureScale, 0)
end

function MiniMapView.RemoveNpc(msg)
    local removeUnitId = tostring(msg.Body.Pid)
    if nil ~= removeUnitId then
        this.mapUnitTable[removeUnitId] = nil
        if nil ~= this.mapSpriteTable[removeUnitId] then
            UnityEngine.Object.Destroy(this.mapSpriteTable[removeUnitId].gameObject)
        end
        this.mapSpriteTable[removeUnitId] = nil
    else
        LogUtils.Debug("MiniMapUnit Remove nil")
    end
end




function MiniMapView.AddGrave(msg)
	if msg~=nil then
		 local addedUnitPidString = tostring(msg.resource.globalId)
		if addedUnitPidString == this.myPidString then
            return
        end
		 this.friendTable[addedUnitPidString] = false
		local tabc={}
		tabc.ttype="grave"
		tabc.Pid=nil
		tabc.data=msg
        this.mapUnitTable[addedUnitPidString] = tabc
		local unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.HomeSprite.gameObject)
		if nil == unitSpr then
            --LogUtils.Debug("MapUnit Skip")
            return
        end
        
        unitSpr:SetActive(true);
        -- LogUtils.Debug("this.cameraAngle:", this.cameraAngle)
        unitSpr.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
        this.mapSpriteTable[addedUnitPidString] = unitSpr:GetComponent(typeof(UISprite))
        unitSpr.transform.localPosition = Vector3.New(0, 0, 0)
	end

end


function MiniMapView.removeGrave(msg)
	local removeUnitId = tostring(msg)
    if nil ~= removeUnitId then
        this.mapUnitTable[removeUnitId] = nil
        if nil ~= this.mapSpriteTable[removeUnitId] then
            UnityEngine.Object.Destroy(this.mapSpriteTable[removeUnitId].gameObject)
        end
        this.mapSpriteTable[removeUnitId] = nil 
    else
        LogUtils.Debug("MiniMapUnit Remove nil")
    end
end



function MiniMapView.AddMapUnit(msg)
    local addedUnit = msg.Body
    if nil ~= addedUnit then
        local addedUnitPidString = tostring(addedUnit.Pid)
        if addedUnitPidString == this.myPidString then
            return
        end
        this.friendTable[addedUnitPidString] = false
        this.mapUnitTable[addedUnitPidString] = addedUnit
        local playerCamp = GameDataMgr.myPlayerUnit.ClientData.Camp
        local unitCamp = addedUnit.ClientData.Camp
        local teamMenberData = GameDataMgr.teamMenberData
        local sameTeam = false
        if teamMenberData ~= nil then
            for i = 1, teamMenberData.Length do
                if teamMenberData[i - 1].Pid == addedUnit.Pid then
                    sameTeam = true
                end
            end
        end
        local unitType = addedUnit.ClientData.Type
        local unitSpr = nil;
        if unitType == EntityType.Enemy then
            local enemyCfg = EnemyConfig.GetConfig(addedUnit.ClientData.SubType)
            if nil ~= enemyCfg and nil ~= enemyCfg.Camp then
                if (enemyCfg.Camp == 3) then
                    unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.Enermy2Sprite.gameObject)
                elseif (enemyCfg.Camp == 4) then
                    unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.Camp4Spr.gameObject)
                else
                    unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.UnitSprite.gameObject)
                end
                
            else
                unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.UnitSprite.gameObject)
            end
        elseif unitType == EntityType.Robot then   --机器人
            unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.Enermy2Sprite.gameObject)
        elseif unitType == EntityType.Npc then
            unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.FriendSprite.gameObject)
        elseif unitType == EntityType.Pet then
            unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.Camp4Spr.gameObject)
        elseif unitType == EntityType.Player then
            if sameTeam then
                unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.FriendSprite.gameObject)
                this.friendTable[addedUnitPidString] = true
            else
                if playerCamp == unitCamp then
                    local raidCfg = RaidConfig.GetConfig(GameDataMgr.myPlayerInfo.InfoLogin.RaidId)
                    if nil ~= raidCfg and nil ~= raidCfg.Type and (raidCfg.Type == 2 or raidCfg.Type == 6) then
                        unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.FriendSprite.gameObject)
                        this.friendTable[addedUnitPidString] = true
                    else
                        unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.OtherPlayerSprite.gameObject)
                    end
                else
                    unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.UnitSprite.gameObject)
                end
            end
        elseif unitType == EntityType.Vehicle then
            unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.MountSprite.gameObject)
		elseif unitType == EntityType.Grave then
			unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.GraveSprite.gameObject)
        elseif unitType == EntityType.Trap then
            unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.TrapSprite.gameObject)
            local tempSprite = unitSpr.transform:GetComponent(typeof(UISprite))
            local trapCfg = TrapConfig.GetConfig(addedUnit.ClientData.SubType)
            tempSprite.spriteName = trapCfg.MiniMapIcon
            tempSprite:MakePixelPerfect()
        else
            unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.UnitSprite.gameObject)
        end
        if nil == unitSpr then
            --LogUtils.Debug("MapUnit Skip")
            return
        end
        
        unitSpr:SetActive(true);
        -- LogUtils.Debug("this.cameraAngle:", this.cameraAngle)
        unitSpr.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
        this.mapSpriteTable[addedUnitPidString] = unitSpr:GetComponent(typeof(UISprite))
        unitSpr.transform.localPosition = Vector3.New(0, 0, 0)
    else
        LogUtils.Debug("MiniMapUnit Add nil")
    end
end

function MiniMapView.RemoveMapUnit(msg)
    local removeUnitId = tostring(msg.Body)
    if nil ~= removeUnitId then
        this.mapUnitTable[removeUnitId] = nil
        if nil ~= this.mapSpriteTable[removeUnitId] then
            UnityEngine.Object.Destroy(this.mapSpriteTable[removeUnitId].gameObject)
        end
        this.mapSpriteTable[removeUnitId] = nil 
    else
        LogUtils.Debug("MiniMapUnit Remove nil")
    end
end

function MiniMapView.UpdateTeam(msg)   
    for key, value in pairs(this.mapSpriteTable) do 
        if key ~= this.myPidString then
            local unit = this.mapUnitTable[key]
            if nil ~= unit then    
                local unitPidString = tostring(unit.Pid)
                this.friendTable[unitPidString] = false
                local playerCamp = GameDataMgr.myPlayerUnit.ClientData.Camp
                local unitCamp = unit.ClientData.Camp
                local teamMenberData = GameDataMgr.teamMenberData
                local sameTeam = false
                if teamMenberData ~= nil then
                    for i = 1, teamMenberData.Length do
                        if teamMenberData[i - 1].Pid == unit.Pid then
                            sameTeam = true
                        end
                    end
                end
                local unitType = unit.ClientData.Type
                if unitType == EntityType.Player then
                    if sameTeam then
                        if nil ~= this.mapSpriteTable[key] then
                            UnityEngine.Object.Destroy(this.mapSpriteTable[key].gameObject)
                        end
                        this.mapSpriteTable[key] = nil
                        this.mapSpriteTable[key] = NGUITools.AddChild(this.UnitContainerInnerObject, this.FriendSprite.gameObject):GetComponent(typeof(UISprite))
                        this.friendTable[unitPidString] = true
                        this.mapSpriteTable[key].gameObject:SetActive(true)
                    else
                        if playerCamp == unitCamp then
                            local raidCfg = RaidConfig.GetConfig(GameDataMgr.myPlayerInfo.InfoLogin.RaidId)
                            if nil ~= raidCfg and nil ~= raidCfg.Type and (raidCfg.Type == 2 or raidCfg.Type == 6) then
                                if nil ~= this.mapSpriteTable[key] then
                                    UnityEngine.Object.Destroy(this.mapSpriteTable[key].gameObject)
                                end
                                this.mapSpriteTable[key] = nil
                                this.mapSpriteTable[key] = NGUITools.AddChild(this.UnitContainerInnerObject, this.FriendSprite.gameObject):GetComponent(typeof(UISprite))
                                this.friendTable[unitPidString] = true
                                this.mapSpriteTable[key].gameObject:SetActive(true)
                            else
                                if nil ~= this.mapSpriteTable[key] then
                                    UnityEngine.Object.Destroy(this.mapSpriteTable[key].gameObject)
                                end
                                this.mapSpriteTable[key] = nil
                                this.mapSpriteTable[key] = NGUITools.AddChild(this.UnitContainerInnerObject, this.OtherPlayerSprite.gameObject):GetComponent(typeof(UISprite))
                                this.mapSpriteTable[key].gameObject:SetActive(true)
                            end
                        else
                            if nil ~= this.mapSpriteTable[key] then
                                UnityEngine.Object.Destroy(this.mapSpriteTable[key].gameObject)
                            end
                            this.mapSpriteTable[key] = nil
                            this.mapSpriteTable[key] = NGUITools.AddChild(this.UnitContainerInnerObject, this.UnitSprite.gameObject):GetComponent(typeof(UISprite))
                            this.mapSpriteTable[key].gameObject:SetActive(true)
                        end
                    end
                end
            end
        end
    end
end

function MiniMapView.RefreshPing(msg)
    if nil == msg.Body then
        return
    end
    local tempPing  = tonumber(msg.Body)
    local tempPingType = 0
    --[[
    local tempSpriteName = "Main_Icon_wifi_"
    if tempPing < 100 then
        tempSpriteName = tempSpriteName.."1"
    elseif tempPing < 300 then
        tempSpriteName = tempSpriteName.."2"
    else
        tempSpriteName = tempSpriteName.."3"
    end
    if this.PingSingle.spriteName ~= tempSpriteName then
        this.PingSingle.spriteName = tempSpriteName
    end
    ]]
    if tempPing < 75  then
        tempPingType = 1
    elseif tempPing < 200 then
        tempPingType = 2
    else
        tempPingType = 3
    end
    if tempPingType ~= this.presentPingType then
        this.PingSpriteTable[this.presentPingType]:SetActive(false)
        this.presentPingType = tempPingType
        this.PingSpriteTable[this.presentPingType]:SetActive(true)
    end
end

function MiniMapView.Update()
    local playerPosition = GameDataMgr.myPlayerUnit.LocalPosition
    if CameraManager ~= nil then
        local viewTarget = CameraManager.viewTarget
        if viewTarget ~= nil then
            playerPosition = viewTarget.position
        end
    end
    for key, value in pairs(this.mapSpriteTable) do
        local unit = this.mapUnitTable[key]
        -- this.CheckObjectActive(value, playerPosition)
        this.UpdateUnit(unit, playerPosition, key, value)
    end
    --map texture move
    -- use '-this.maskWidth/2 + this.maskHeight/2', because the minimap's center-point has changed
    local containerX = playerPosition.x*this.zoomX
    local containerY = playerPosition.z*this.zoomY
    this.centerX = (-this.maskWidth/2 + this.maskHeight/2)*math.sin(math.rad(this.cameraAngle))
    this.centerY = (-this.maskWidth/2 + this.maskHeight/2)*math.cos(math.rad(this.cameraAngle))
    local mapX = containerX - this.width/2 + this.centerX
    local mapY = containerY - this.height/2 + this.centerY
    if nil ~= this.anchorPointX and nil ~= this.anchorPointZ and this.textureAnchorPointX and this.textureAnchorPointY then
        mapX = (playerPosition.x - this.anchorPointX)*this.zoomX - this.width/2 + this.textureAnchorPointX + this.centerX
        mapY = (playerPosition.z - this.anchorPointZ)*this.zoomY - this.height/2 + this.textureAnchorPointY + this.centerY
    end
    this.Map_all_Transform.localPosition = Vector3.New(-mapX, -mapY, 0)
    this.UnitContainerInnerObject.transform.localPosition = Vector3.New(-containerX, -containerY, 0)
    this.ObjectContainerInnerObject.transform.localPosition = Vector3.New(-containerX, -containerY, 0)
    --this.MapTexture.transform.localPosition = Vector3.New(-mapX, -mapY, 0)
    if this.pingDeltaTime <= this.PING_STIP_TIME then
        this.pingDeltaTime = this.pingDeltaTime + Time.deltaTime
    else
        ZG3Main.Instance:SendPing()
        this.pingDeltaTime = 0
    end
end

function MiniMapView.CheckObjectActive(object, playerPosition)
    object:SetActive(true)
    local x = (object.transform.localPosition.x/this.zoomX - playerPosition.x)*this.zoomX
    local y = (object.transform.localPosition.y/this.zoomY - playerPosition.z)*this.zoomY
    local rangeX = y*math.cos(math.rad(-this.cameraAngle)) + x*math.sin(math.rad(-this.cameraAngle))
    local rangeY = -y*math.sin(math.rad(-this.cameraAngle)) + x*math.cos(math.rad(-this.cameraAngle))
    local active = CheckActive(rangeX, rangeY)
    if (not active) then
        object:SetActive(active)
    end
end

function MiniMapView.UpdateUnit(unit, playerPosition, key, value)
    if nil ~= unit then
        while true do
            local pos = Vector3.New(0, 0, 0)
			local unitPosition =nil
			if unit.Pid==nil then
				if unit.data~=nil then
					if unit.ttype=="grave" then
						unitPosition=unit.data._objTransform.localPosition
					elseif unit.ttype=="homebox" and unit.data:GetBuildingGO()~=nil and unit.data:GetBuildingGO().transform~=nil then
						unitPosition=unit.data:GetBuildingGO().transform.localPosition
					end
					--这里还得区分坟墓和箱子
				end
			else
				unitPosition = unit.LocalPosition
			end
			if unitPosition~=nil then
				pos.x = unitPosition.x-- - playerPosition.x
				pos.z = unitPosition.z-- - playerPosition.z
				local x = pos.x*this.zoomX
				local y = pos.z*this.zoomY
				-- local rangeX = y*math.cos(math.rad(-this.cameraAngle)) + x*math.sin(math.rad(-this.cameraAngle))
				-- local rangeY = -y*math.sin(math.rad(-this.cameraAngle)) + x*math.cos(math.rad(-this.cameraAngle))
				-- value.gameObject:SetActive(true)
				if unit.Pid~=nil then
					if not tolua.isnull(unit.PlayerObj) then
						local angle = - unit.LocalEulerAngles.y
						local sprite = value
						if key ~= this.myPidString and this.friendTable[tostring(unit.Pid)] then
							if unit.IsDead then
								if sprite.spriteName ~= this.deadSpriteName then
									sprite.spriteName = this.deadSpriteName
								end
								value.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
							else
								if sprite.spriteName ~= this.aliveSpriteName then
									sprite.spriteName = this.aliveSpriteName
								end
								value.transform.localEulerAngles = Vector3.New(0, 0, angle)
							end
							value.transform.localPosition = Vector3.New(x, y, 0)
						elseif key == this.myPidString then --自己
							if unit.IsDead then
								if sprite.spriteName ~= this.myDeadSpriteName then
									sprite.spriteName = this.myDeadSpriteName
								end
								value.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
							else
								if sprite.spriteName ~= this.mySpriteName then
									sprite.spriteName = this.mySpriteName
								end
								value.transform.localEulerAngles = Vector3.New(0, 0, angle)
							end
							value.transform.localPosition = Vector3.New(x, y, 0)
						else
							if unit.IsDead then
								if value.gameObject.activeSelf == true then
									value.gameObject:SetActive(false)
								end
							else
								local showOutUnit = this.showOutRangeUnit
								if unit.ClientData.Type == EntityType.Vehicle then
									showOutUnit = true
								end
								if showOutUnit ~= true or this.IsUnitOutRange(unit, unitPosition) ~= true or value.transform.childCount <= 0 then
									if sprite.enabled == false then
										sprite.enabled = true
									end
									if value.transform.childCount > 0 then
										local child = value.transform:GetChild(0).gameObject
										if child.activeSelf == true then
											child:SetActive(false)
										end
									end
									if unit.ClientData.Type == EntityType.Vehicle or unit.ClientData.Type == EntityType.Trap then
										value.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
									else
										value.transform.localEulerAngles = Vector3.New(0, 0, angle)
									end
									value.transform.localPosition = Vector3.New(x, y, 0)
								else
									if sprite.enabled == true then
										sprite.enabled = false
									end
									if value.transform.childCount > 0 then
										local child0 = value.transform:GetChild(0).gameObject
										if child0.activeSelf == false then
											child0:SetActive(true)
										end
									end
									if GameDataMgr.myPlayerUnit ~= nil and unit ~= nil then
										local dir = unit.LocalPosition - GameDataMgr.myPlayerUnit.LocalPosition
										angle = - BaseUnitUtils.GetAngleYByDirection(dir)
									end
									value.transform.localEulerAngles = Vector3.New(0, 0, angle)
									if unit.ClientData.Type == EntityType.Vehicle then
										if value.transform.childCount > 0 then
											local child0 = value.transform:GetChild(0)
											if child0.childCount > 0 then
												child0:GetChild(0).localEulerAngles = Vector3.New(0, 0, -this.cameraAngle - angle)
											end
										end
									end
									x, y = this.GetUnitRangeEdgePos(unit, unitPosition, x, y)
									value.transform.localPosition = Vector3.New(x, y, 0)
								end
								if unit.ClientData.Type==EntityType.Npc then
									if unit.VisibleUnit==true then
										value.gameObject:SetActive(true)
									else
										value.gameObject:SetActive(false)
									end
								end
							end
						end
					else
						
					end
				else
					if unit.ttype=="grave" then
						--garve
						local showOutUnit = true
						local sprite = value
						local angle = - unit.data._objTransform.localEulerAngles.y
						if  this.IsUnitOutRange(unit.data._objTransform, unitPosition) ~= true or value.transform.childCount <= 0 then
							
							if sprite.enabled == true then
								sprite.enabled = false
							end
							if value.transform.childCount > 0 then
								local child = value.transform:GetChild(0).gameObject
								if child.activeSelf == true then
									child:SetActive(false)
								end
							end
							--value.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
							--value.transform.localPosition = Vector3.New(x, y, 0)
							
						else
							if sprite.enabled == true then
								sprite.enabled = false
							end
							if value.transform.childCount > 0 then
								local child0 = value.transform:GetChild(0).gameObject
								if child0.activeSelf == false then
									child0:SetActive(true)
								end
							end
							if GameDataMgr.myPlayerUnit ~= nil and unit ~= nil then
								local dir = unit.data._objTransform.localPosition - GameDataMgr.myPlayerUnit.LocalPosition
								angle = - BaseUnitUtils.GetAngleYByDirection(dir)
							end
							value.transform.localEulerAngles = Vector3.New(0, 0, angle)
							if value.transform.childCount > 0 then
								local child0 = value.transform:GetChild(0)
								if child0.childCount > 0 then
									child0:GetChild(0).localEulerAngles = Vector3.New(0, 0, -this.cameraAngle - angle)
								end
							end
							x, y = this.GetUnitRangeEdgePos(unit.data, unitPosition, x, y)
							value.transform.localPosition = Vector3.New(x, y, 0)
						end
					else
						--homebox
						local showOutUnit = true
						local sprite = value
						local angle = - unit.data:GetBuildingGO().transform.localEulerAngles.y
						if  this.IsUnitOutRange(unit.data:GetBuildingGO().transform.localPosition, unitPosition) ~= true or value.transform.childCount <= 0 then
							
							if sprite.enabled == true then
								sprite.enabled = false
							end
							if value.transform.childCount > 0 then
								local child = value.transform:GetChild(0).gameObject
								if child.activeSelf == true then
									child:SetActive(false)
								end
							end
							--value.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
							--value.transform.localPosition = Vector3.New(x, y, 0)
							
						else
							if sprite.enabled == true then
								sprite.enabled = false
							end
							if value.transform.childCount > 0 then
								local child0 = value.transform:GetChild(0).gameObject
								if child0.activeSelf == false then
									child0:SetActive(true)
								end
							end
							if GameDataMgr.myPlayerUnit ~= nil and unit ~= nil then
								local dir = unit.data:GetBuildingGO().transform.localPosition - GameDataMgr.myPlayerUnit.LocalPosition
								angle = - BaseUnitUtils.GetAngleYByDirection(dir)
							end
							value.transform.localEulerAngles = Vector3.New(0, 0, angle)
							if value.transform.childCount > 0 then
								local child0 = value.transform:GetChild(0)
								if child0.childCount > 0 then
									child0:GetChild(0).localEulerAngles = Vector3.New(0, 0, -this.cameraAngle - angle)
								end
							end
							x, y = this.GetUnitRangeEdgePos(unit.data, unitPosition, x, y)
							value.transform.localPosition = Vector3.New(x, y, 0)
						end
					end
				end
			end
			
            break
        end
    end
end

function MiniMapView.IsUnitOutRange(unit, unitPosition)
    if unit == nil or GameDataMgr.myPlayerUnit == nil then
        return false
    end

    local myPos = GameDataMgr.myPlayerUnit.LocalPosition
    local disX = myPos.x - unitPosition.x
    local disZ = myPos.z - unitPosition.z
    -- if Vector3.Distance(myPos, unitPosition) > this.rangeDistance then
    if disX*disX + disZ*disZ > this.rangeDistance*this.rangeDistance then
        return true
    else
        return false
    end
end

function MiniMapView.GetUnitRangeEdgePos(unit, unitPosition, oriX, oriY)
    if unit == nil or GameDataMgr.myPlayerUnit == nil then
        return oriX, oriY
    end

    local myPos = GameDataMgr.myPlayerUnit.LocalPosition
    local dis = Vector3.Distance(myPos, unitPosition)
    return (myPos.x + (unitPosition.x - myPos.x) * this.rangeDistance / dis) * this.zoomX, (myPos.z + (unitPosition.z - myPos.z) * this.rangeDistance / dis) * this.zoomY
end

function MiniMapView.AddNextBuildingGo(msg)
    local addBuildingBase = msg.Body
    if nil ~= addBuildingBase then
        local key = tostring(addBuildingBase:GetGlobalId())
		local itemCfg = UnityClassUtils.ItemConfig.GetConfig(addBuildingBase:GetItemId())
		if itemCfg ~= nil then
			local buildingBaseCfg = UnityClassUtils.GeneralBuildingConfig.GetConfig(itemCfg.RelatedId)
			if buildingBaseCfg ~= nil then
				
				if buildingBaseCfg.MiniMapIcon ~= nil and buildingBaseCfg.MiniMapIcon ~= "" then
					--在这里处理箱子的问题
					if (itemCfg.Categry==3 or itemCfg.Categry==4)and this.haveOneHomeBox==false then
						--这个是个箱子
						this.AddHomeBox(addBuildingBase)
						this.haveOneHomeBox=true
					end
				end
			end
		end
    end


end

function MiniMapView.AddBuildingBase(msg)
    local addBuildingBase = msg.Body
    if nil ~= addBuildingBase then
        local key = tostring(addBuildingBase:GetGlobalId())
        if (this.buildingBaseTable[key] ~= nil) then
            if this.buildingBaseSpriteTable[key] ~= nil then
                this.UpdateBuildingBase(this.buildingBaseTable[key], this.buildingBaseSpriteTable[key])
            end
            return
        end

        local buildingBaseSpr = NGUITools.AddChild(this.ObjectContainerInnerObject, this.buildingBaseSprite.gameObject)
        if nil == buildingBaseSpr then
            return
        end

        local tempSprite = buildingBaseSpr:GetComponent(typeof(UISprite))
        if tempSprite ~= nil then
            local itemCfg = UnityClassUtils.ItemConfig.GetConfig(addBuildingBase:GetItemId())
            if itemCfg ~= nil then
                local buildingBaseCfg = UnityClassUtils.GeneralBuildingConfig.GetConfig(itemCfg.RelatedId)
                if buildingBaseCfg ~= nil then
                    tempSprite.depth = tempSprite.depth + buildingBaseCfg.MiniMapIconOrder
                    if buildingBaseCfg.MiniMapIcon ~= nil and buildingBaseCfg.MiniMapIcon ~= "" then
                        tempSprite.spriteName = buildingBaseCfg.MiniMapIcon
                        tempSprite:MakePixelPerfect()
						--在这里处理箱子的问题
						if (itemCfg.Categry==3 or itemCfg.Categry==4)and this.haveOneHomeBox==false then
							--这个是个箱子
							this.AddHomeBox(addBuildingBase)
							this.haveOneHomeBox=true
						end
                    end
                end
            end
        end
        
        buildingBaseSpr:SetActive(true)
        this.buildingBaseTable[key] = addBuildingBase
        this.buildingBaseSpriteTable[key] = buildingBaseSpr
        this.UpdateBuildingBase(this.buildingBaseTable[key], this.buildingBaseSpriteTable[key])
    end
end

function MiniMapView.AddHomeBox(msg)
	if msg~=nil then
		 local addedUnitPidString = tostring(msg:GetGlobalId())
		if addedUnitPidString == this.myPidString then
            return
        end
		 this.friendTable[addedUnitPidString] = false
		local tabc={}
		tabc.ttype="homebox"
		tabc.Pid=nil
		tabc.data=msg
        this.mapUnitTable[addedUnitPidString] = tabc
		local unitSpr = NGUITools.AddChild(this.UnitContainerInnerObject, this.GraveSprite.gameObject)
		if nil == unitSpr then
            --LogUtils.Debug("MapUnit Skip")
            return
        end
        
        unitSpr:SetActive(true);
        -- LogUtils.Debug("this.cameraAngle:", this.cameraAngle)
        unitSpr.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
        this.mapSpriteTable[addedUnitPidString] = unitSpr:GetComponent(typeof(UISprite))
        unitSpr.transform.localPosition = Vector3.New(0, 0, 0)
	end

end


function MiniMapView.removeHomeBox(msg)
	local removeUnitId = tostring(msg)
    if nil ~= removeUnitId then
        if nil ~= this.mapSpriteTable[removeUnitId] then
			this.mapUnitTable[removeUnitId] = nil
            UnityEngine.Object.Destroy(this.mapSpriteTable[removeUnitId].gameObject)
			this.haveOneHomeBox=false
			--删除之后换一个目标追踪
			--UnityClassUtils.BuildingManager.Instance:GetBuildingCountByType(itemConfig.Type)
			if UnityClassUtils.FurnitureMgr.Instance:sendOneFurniture()~=true then
				UnityClassUtils.BuildingManager.Instance:sendOneBuilding()
			end
        end
        this.mapSpriteTable[removeUnitId] = nil 
		
		
    else
        LogUtils.Debug("MiniMapUnit Remove nil")
    end
end




function MiniMapView.UpdateBuildingBase(buildingBase, bSpriteGo)
    if (nil == buildingBase) then return end
    if (nil == buildingBase:GetBuildingGO()) then return end

    while true do
        local pos = Vector3.New(0, 0, 0)
        local buildingBasePosition = buildingBase:GetBuildingGO().transform.position
        pos.x = buildingBasePosition.x
        pos.z = buildingBasePosition.z
        local x = pos.x*this.zoomX
        local y = pos.z*this.zoomY
        bSpriteGo.transform.localPosition = Vector3.New(x, y, 0)
        
        bSpriteGo.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle + buildingBase:GetMiniMapRotationY())
        break
    end
end

function MiniMapView.RemoveBuildingBase(msg)
    local RemoveBuildingBaseId = tostring(msg.Body)
    if nil ~= RemoveBuildingBaseId then
        this.buildingBaseTable[RemoveBuildingBaseId] = nil
        if nil ~= this.buildingBaseSpriteTable[RemoveBuildingBaseId] then
            UnityEngine.Object.Destroy(this.buildingBaseSpriteTable[RemoveBuildingBaseId])
			this.removeHomeBox(msg.Body)
        end
        this.buildingBaseSpriteTable[RemoveBuildingBaseId] = nil
		
    else
        LogUtils.Debug("MiniMapView RemoveBuildingBase nil")
    end
end

function MiniMapView.AddGatherRes(msg)
    local addGatherRes = msg.Body
    if nil ~= addGatherRes then
        local key = tostring(addGatherRes.resource.globalId)
        --根据不同采集物用不同的图片

        --this.gatherResTemplateTable[gatherCfg.MiniMapIcon]
        local gatherCfg = GatherConfig.GetConfig(addGatherRes.resource.configId)

        --有些不需要在迷你地图显示的
        if (gatherCfg.MiniMapIcon == nil) then
            return
        end

        local gatherResTemplateSpr = this.gatherResTemplateTable[gatherCfg.MiniMapIcon]
        if (gatherResTemplateSpr == nil) then
            return
        end
        
        local gatherResSpr = NGUITools.AddChild(this.ObjectContainerInnerObject, gatherResTemplateSpr.gameObject)
        if nil == gatherResSpr then
            return
        end
		
		if gatherCfg.Group==4 then
			--添加尸体
			this.AddGrave(addGatherRes)
		end

        this.gatherResTable[key] = addGatherRes
        gatherResSpr:SetActive(true)
        gatherResSpr.transform.localEulerAngles = Vector3.New(0, 0, -this.cameraAngle)
        this.gatherResSpriteTable[key] = gatherResSpr
        gatherResSpr.transform.localPosition = Vector3.New(0, 0, 0)

        local playerPosition = GameDataMgr.myPlayerUnit.LocalPosition
        this.UpdateGatherRes(this.gatherResTable[key], playerPosition, key, this.gatherResSpriteTable[key])
    else
        LogUtils.Debug("MiniMapUnit AddGatherRes nil")
    end
end

function MiniMapView.UpdateGatherRes(gatherRes, playerPosition, key, value)
    if nil ~= gatherRes then
        while true do
            local pos = Vector3.New(0, 0, 0)
            if (gatherRes._objTransform == nil) then
                break
            end
            local gatherResPosition = gatherRes._objTransform.position
            pos.x = gatherResPosition.x-- - playerPosition.x
            pos.z = gatherResPosition.z-- - playerPosition.z
            local x = pos.x*this.zoomX
            local y = pos.z*this.zoomY
            -- local rangeX = y*math.cos(math.rad(-this.cameraAngle)) + x*math.sin(math.rad(-this.cameraAngle))
            -- local rangeY = -y*math.sin(math.rad(-this.cameraAngle)) + x*math.cos(math.rad(-this.cameraAngle))
            -- value:SetActive(true)

            -- local active = CheckActive(rangeX, rangeY)
            -- if (not active) then
            --     value:SetActive(active)
            --     break
            -- end

            --out of the whole map
            -- if rangeX > this.width/2 or rangeX < -this.width/2 or rangeY > this.height/2 or rangeY < -this.height/2 then
            --     rangeX = 0
            --     rangeY = 0
            -- end
            -- y = rangeX*math.cos(math.rad(-this.cameraAngle)) - rangeY*math.sin(math.rad(-this.cameraAngle))
            -- x = rangeX*math.sin(math.rad(-this.cameraAngle)) + rangeY*math.cos(math.rad(-this.cameraAngle))
            -- LogUtils.Debug("x:", x, "y:", y)
            value.transform.localPosition = Vector3.New(x, y, 0)
            -- value.transform.localScale = Vector3(1.0/this.textureScale, 1.0/this.textureScale, 0)
            break
        end
    end
end

function MiniMapView.RemoveGatherRes(msg)
    local removeGatherResId = tostring(msg.Body)
    if nil ~= removeGatherResId then
        this.gatherResTable[removeGatherResId] = nil
        if nil ~= this.gatherResSpriteTable[removeGatherResId] then
            UnityEngine.Object.Destroy(this.gatherResSpriteTable[removeGatherResId])
        end
        this.gatherResSpriteTable[removeGatherResId] = nil
		this.removeGrave(removeGatherResId)
    else
        LogUtils.Debug("MiniMapView RemoveGatherRes nil")
    end
end

function MiniMapView.removeElementByKey(tbl, key)  
    local tmp = {}   
    for i in pairs(tbl) do  
        table.insert(tmp,i)  
    end  
  
    local newTbl = {}  
    local i = 1  
    while i <= #tmp do  
        local val = tmp[i]  
        if val == key then  
            table.remove(tmp,i)  
        else  
            newTbl[val] = tbl[val]  
            i = i + 1  
        end  
    end  
    return newTbl  
end

--弹开faq
function MiniMapView.OnHelpClick(msg)
    AIhelpService.Instance:ShowFAQs()
end

--打开广告
function MiniMapView.OnAdsClick(msg)
    AdsMgr:UserOptToWatchAd()
end

function MiniMapView.RefreshAdsCountDown(msg)
    -- AdsMgr:GetCd()
    local state = AdsMgr:GetAdsBtnState() --0=不显示,1=显示可免费,2=显示cd
    -- print("lllllllllllllll==========state:"..state)
    if (state == 0 and this.AdsBtnNode.gameObject.activeSelf == true) then
        this.AdsBtnNode.gameObject:SetActive(false)
        return
    end

    if (this.AdsBtnNode.gameObject.activeSelf == false) then
        this.AdsBtnNode.gameObject:SetActive(true)
    end

    if (state == 1) then
        if (this.AdsBtnGray.gameObject.activeSelf == true) then
            this.AdsBtnGray.gameObject:SetActive(false)
        end
        if (this.AdsBtn.gameObject.activeSelf == false) then
            this.AdsBtn.gameObject:SetActive(true)
        end
        this.AdsCdLabel.text = ""
    elseif (state == 2) then
        -- print("lllllllllllllll==========msg.Body:"..msg.Body)
        if (msg ~= nil and msg.Body ~= nil) then
            this.AdsCdLabel.text = msg.Body
        end
        if (this.AdsBtnGray.gameObject.activeSelf == false) then
            this.AdsBtnGray.gameObject:SetActive(true)
        end
        if (this.AdsBtn.gameObject.activeSelf == true) then
            this.AdsBtn.gameObject:SetActive(false)
        end
    end
end

function MiniMapView.RefreshNewerCountDown(msg)
    if UnityClassUtils.NewerGiftMgr.Instance:CanShowGift() then
        if this.NoviceGift.gameObject.activeSelf == false then
            this.NoviceGift.gameObject:SetActive(true)
        end
        if msg ~= nil and msg.Body ~= nil then
            this.NoviceGiftLabel.text = msg.Body
        end
        this.exchangeId = UnityClassUtils.NewerGiftMgr.Instance.ExchangeId
        if this.exchangeId == nil or this.exchangeId == 0 then
            return
        end
        this.cfg = UnityClassUtils.ExchangeConfig.GetConfig(this.exchangeId)
        if this.cfg == nil then
            return
        end
        this.NoviceGiftTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.cfg.MiniName)
        this.NoviceGiftIcon.spriteName = this.cfg.MainUIIcon
    else
        if this.NoviceGift.gameObject.activeSelf == true then
            this.NoviceGift.gameObject:SetActive(false)
        end
    end
    if this.BtnGrids ~=nil then
        this.BtnGrids:Reposition()
    end
end

function MiniMapView.RefreshPushGiftCountDown(msg)
    if UnityClassUtils.PushGiftMgr.Instance:CanShowGift() then
        if this.PushGift.gameObject.activeSelf == false then
            this.PushGift.gameObject:SetActive(true)
        end
        if msg ~= nil and msg.Body ~= nil then
            this.PushGiftLabel.text = msg.Body
        end
        this.pushExchangeId = UnityClassUtils.PushGiftMgr.Instance.ExchangeId
        if this.pushExchangeId == nil or this.pushExchangeId == 0 then
            return
        end
        this.pushCfg = UnityClassUtils.ExchangeConfig.GetConfig(this.pushExchangeId)
        if this.pushCfg == nil then
            return
        end
        this.PushGiftTitleLabel.text = UnityClassUtils.LanguageString.GetLang(this.pushCfg.MiniName)
        this.PushGiftIcon.spriteName = this.pushCfg.MainUIIcon
    else
        if this.PushGift.gameObject.activeSelf == true then
            this.PushGift.gameObject:SetActive(false)
        end
    end
    if this.BtnGrids ~=nil then
        this.BtnGrids:Reposition()
    end
end

function MiniMapView.OnNewerClick(msg)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT);
    PanelManager.CheckShow(PanelId.NOVICE_GIFT_PANEL, nil);
end

function MiniMapView.OnPushGift()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT);
    PanelManager.CheckShow(PanelId.PUSH_GIFT_PANEL, nil);
end

function MiniMapView.OnShowExchangeStore()
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
    PanelManager.CheckShow(PanelId.EXCHANGE_SHOP_PANEL,2)
end

function MiniMapView.OnClanBtnClick()
    if UnityClassUtils.ClanMgr.Instance.MyClanInfo == nil then
        PanelManager.CheckShow(PanelId.UNION_ESTABLISH_PANEL)
    else
        PanelManager.CheckShow(PanelId.UNION_INFOMATION_PANEL, true)
    end
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
end

function MiniMapView.RefreshClanRewardCanGet()
    this.ClanBtnGetTipGo:SetActive(not UnityClassUtils.ClanMgr.Instance.HaveGetClanReward)
end

return MiniMapView

