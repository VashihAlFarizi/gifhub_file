local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local LuaUtils = ZG3.Utils.LuaUtils
local JobConfig = LTConfig.JobConfig
local JobStateConfig = LTConfig.JobStateConfig
local GeneralModelConfig = LTConfig.GeneralModelConfig
local BundleConsts = require("ZG3/Constants/BundleConstants")
local csCoMgr = LTClient.Engine.CoroutineMgr.Instance
local TimerMgr = LTClient.Engine.TimerMgr.Instance
local GuiUtils = ZG3.Utils.GuiUtils
local GameObject = UnityEngine.GameObject
local RaidConfig = LTConfig.RaidConfig
local SceneConfig = LTConfig.SceneConfig
local FurnitureMgr = ZG3.Manager.FurnitureMgr.Instance
local BuildingManager = ZG3.Manager.BuildingManager.Instance
local PreloadMgr = ZG3.Engine.PreloadMgr.Instance
local MessageMgr = require("ZG3/Manager/MessageManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local SceneManager = UnityEngine.SceneManagement.SceneManager
local csLoadingUtils = ZG3.Utils.LoadingUtils
local GDPRUtils = ZG3.Utils.GDPRUtils
local Camera = UnityEngine.Camera
-- local PlayerRouteMgr = ZG3.Manager.PlayerRouteManager.Instance--TODO:zisong, path finding
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local GameDataMgr = ZG3.Engine.GameDataMgr
local GuiMgr = ZG3.GUI.GuiMgr
local RaidType = LT.Game.RaidType
local RaidRule = LT.Game.RaidRule
local UIVisibleMode = ZG3.Utils.GuiUtils.UIVisibleMode
local LogUtils = LTClient.Utils.LogUtils
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local Utils = require('ZG3/Utils/Utils')
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UIUtils = require("ZG3/Utils/UIUtils")
local MainMgr = ZG3.ZG3Main
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local WorldMapMgr = ZG3.Manager.WorldMapMgr.Instance
local PlayerPrefs = UnityEngine.PlayerPrefs

local LoadingUtils = {
    IrrelevantPanels = {PanelId.PVP_INFO_PANEL}, --和极简聊天无关且切场景之后不需要保留的界面
    cardAtlasPath = 'Res/Textures/UI/Content/Icon/%s.prefab', --卡牌图集加载的path
}

local this = LoadingUtils

local yield = coroutine.yield
local function LoadModel(modelID)
    local modelCfg = GeneralModelConfig.GetConfig(modelID)
	if modelCfg then
		local path = string.format(BundleConsts.CHARACTER_BUNDLE_PATH_FORMATTER, modelCfg.Model)
		local wait = ResourceMgr.LoadResource(path, typeof(GameObject), true)
		yield(wait)
		
		local go = ResourceMgr.Instantiate(wait)
		ResourceMgr.Destroy(go)
	end
end

local function PreloadJobModels()
    local jobIDs = LuaUtils.FetchJobConfigIDs()
    for i = 0, jobIDs.Length - 1 do
        -- local jobCfg = JobConfig.GetConfig(jobIDs[i])
        -- yield(CoroutineMgr.StartCoroutine(LoadModel, jobCfg.ModelId))
    end
end

local function SetLoginCamera()
    --LuaDataMgr.gameDataMgr.MainCamera.fieldOfView = 26
    --LuaDataMgr.gameDataMgr.MainCamera.clearFlags = UnityEngine.CameraClearFlags.Skybox;
end

local function LoadUiObj(params)
    local wait = ResourceMgr.LoadResource(params[1], typeof(GameObject), false)
	yield(wait)
    local obj = GameObject.Instantiate(wait.Resource)
    obj.name = params[4]
    obj.transform.parent = params[2];
    obj.transform.localScale = Vector3.one;
    obj.transform.localPosition = params[3];
    obj:SetActive(true);
end

local function ResetUICo()
    LuaDataMgr.guiMgr.panelCache:HidePanels()
    local uiRoot = GameObject.Find("UIRoot")
    if uiRoot ~= nil then
        GameObject.DestroyImmediate(uiRoot)
    end
    yield(CoroutineMgr.StartCoroutine(LoadUiObj,{ "Res/Prefab/GUI/UIRoot.prefab", nil, Vector3.New(0, 100, 0), "UIRoot"}))

    LuaDataMgr.guiMgr:ResetAnchors()
    LuaUIMgr.uiRoot = GameObject.Find("UIRoot"):GetComponent(typeof(UIRoot))
    uiRoot = LuaUIMgr.uiRoot.gameObject
    GameObject.DontDestroyOnLoad(uiRoot)
end

function LoadingUtils.ResetUI()
    return CoroutineMgr.StartCoroutine(ResetUICo)
end

local function LoadLoginResCo()
    local debugTraceLoading = LuaDataMgr.guiMgr.debugTraceLoading
    if debugTraceLoading then
        yield(WaitableUtils.WaitClick('重置UI'))
    end
    yield(CoroutineMgr.StartCoroutine(ResetUICo))

    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.FPS_DISPLAY))
 
    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.START_UP_PANEL))
    
    -- load login scene
    -- if debugTraceLoading then
    --     yield(WaitableUtils.WaitClick('加载场景'))
    -- end
    -- local waitLoginScene = ResourceMgr.LoadScene("Res/Scenes/Base/LoginCharacter")
    -- yield(waitLoginScene)
    
    -- load models
    -- TODO: zisong, preload
    -- if debugTraceLoading then
    --     yield(WaitableUtils.WaitClick('预加载职业模型'))
    -- end
    -- yield(CoroutineMgr.StartCoroutine(PreloadJobModels))
    
    -- load ui
    SetLoginCamera()
    if debugTraceLoading then
        yield(WaitableUtils.WaitClick('加载登陆UI'))
    end
    PanelManager.Close(PanelId.SWITCHLOADING)
    yield(WaitableUtils.WaitTime(0.1))

    --Loading前播片头
    --[[策划又让扔登陆后，先保存防再变
    local openingCinematicPassed = PlayerPrefs.GetInt(ZG3.Constants.PlayerPrefsKeyConstants.OPENING_CINEMATIC_COMPLETE)
    if openingCinematicPassed == 0 then
        PanelManager.CheckShow(PanelId.LENS_PANEL, nil)
        while MainMgr.Instance.openingCinematicComplete == false do
            yield()
        end
    end
    ]]

    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.SWITCHLOADING))   --先偷个懒，不改名字了
    --yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingPanel.OnLoadingBegin, nil))
    --yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingPanel.AddProgress, 0.3))
    --yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingPanel.SetLoadingContent, "login", this.isLogin))--TODO:zisong, language
    --yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingSwitchPanel.OnLoadingBegin, nil))
    yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingSwitchPanel.AddProgress, 0.3))
    yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingSwitchPanel.SetLoadingContent, "login", this.isLogin))--TODO:zisong, language
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.BLUEPRINT, true))

    --GDPR先手
    local isEu = GDPRUtils.CheckEuropeCountry()
    local GDPRPassed = PlayerPrefs.GetInt(ZG3.Constants.PlayerPrefsKeyConstants.GDPRPassed)
    if isEu and 0 == GDPRPassed then 
        PanelManager.CheckShow(PanelId.GDPR_PANEL, nil)
        while MainMgr.Instance.GDPRPassed == false do
            yield()
        end
    end
    GameDataMgr.Instance:Login(false, false)
    GameDataMgr.Instance:SetClientConnect()

    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.CREATE_CHARACTER))
    if debugTraceLoading then
        yield(WaitableUtils.WaitClick('消息框'))
    end
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.TEMP_COMMON_MESSAGE))
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.CONNECTING))
    -- if debugTraceLoading then
    --     yield(WaitableUtils.WaitClick('登陆背景'))
    -- end
    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.LOGIN_BG))
    if debugTraceLoading then
        yield(WaitableUtils.WaitClick('点击提示'))
    end
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.CLICK_HINT))
    
    -- finish loading ui
    -- if debugTraceLoading then
    --     yield(WaitableUtils.WaitClick('加载完成'))
    -- end
    -- GameObject.Destroy(LuaDataMgr.guiMgr.panelCache:GetUICacheObject(PanelId.START_UP_PANEL))
end

function LoadingUtils.LoadLoginRes(msg)
    return CoroutineMgr.StartCoroutine(LoadLoginResCo)
end

-- 初始化缓存卡牌图集的引用
function LoadingUtils.InitCardAtlases()
    local atlasNames = {'IconAtlas_c'}
    -- local jobCfg = JobConfig.GetConfig(LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.Job)
    -- if jobCfg.JobStateID == JobStateConfig.Jiashi then
    --     table.insert(atlasNames, 'IconAtlas_js')
    -- elseif jobCfg.JobStateID == JobStateConfig.Sheshou then
    --     table.insert(atlasNames, 'IconAtlas_ss')
    -- elseif jobCfg.JobStateID == JobStateConfig.Yishi then
    --     table.insert(atlasNames, 'IconAtlas_yi')
    -- end
    for i=1,#atlasNames do
        --CoroutineManager.StartCoroutine(this.LoadCardAtlas, atlasNames[i])
        local name = atlasNames[i]
        if not Utils.atlases[name] then
            LoadingUtils.LoadCardAtlas(name)
        end
    end
end

function LoadingUtils.LoadCardAtlas( name )
    --print('LoadCardAtlas', name)
    local resPath = string.format(LoadingUtils.cardAtlasPath, name)
    --load时只需要填prefab在文件夹中的path，不需要考虑bundle的位置，ResourceMgr对上层在这里应该是透明的
    local load = ZG3.Engine.ResourceMgr.Instance:Load(resPath, typeof(GameObject), false, 0)
    yield(load)
    local atlasObj = UnityEngine.Object.Instantiate(load.Resource)
    if atlasObj then
        GameObject.DontDestroyOnLoad(atlasObj)
        local atlas = atlasObj:GetComponent(typeof(UIAtlas))
        Utils.atlases[name] = atlas
    end
end

local function LoadRaidSceneResCo()
    MessageMgr.SendMessage(EventConstants.HIDE_WAITING_PANEL)
    
    --不知道在这里加载SwitchLoading会不会太慢了
    if not this.isLogin then
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.SWITCHLOADING))
--[[
    都丢到LoadingSwitchPanel里面喽
        yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingSwitchPanel.OnLoadingBegin, nil))
        yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingSwitchPanel.AddProgress, 0.3))

        if nil ~= LuaDataMgr.guiMgr.loadingSwitchPanel then
            yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingSwitchPanel.SetLoadingContent, "Loading", this.isLogin))
        end
        ]]
    end

    local raidCfg = RaidConfig.GetConfig(LuaDataMgr.gameDataMgr.CurrentRaidId)
    -- 关宁在开门后才开始计算费用
    -- if LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId ~= RaidConfig.PVPBattle then
    --     --print('LoadRaidSceneResCo StartChangeCost')
    --     LuaDataMgr.StartChangeCost()
    -- else
    --     LuaDataMgr.cost = 0
    --     LuaDataMgr.startChangeCost = false
    -- end
    -- reset ui root
    local oldRoot = nil
    if not LuaDataMgr.InSimpleChatMode then
        if LuaUIMgr.uiRoot ~= nil then
            oldRoot = LuaUIMgr.uiRoot.gameObject
            oldRoot.name = "OldUIRoot"
        end
        yield(CoroutineMgr.StartCoroutine(LoadUiObj,{ "Res/Prefab/GUI/UIRoot.prefab", nil, Vector3.New(0, 100, 0), "UIRoot"}))
        LuaDataMgr.guiMgr:ResetAnchors()
        LuaUIMgr.uiRoot = GameObject.Find("UIRoot"):GetComponent(typeof(UIRoot))

        --罪魁祸首。特喵关闭所有UI。然后走的还不是PanelManager这套，是GuiMgr.PanelCache这套
        --冤枉你了，特喵你就清个内存？
        LuaDataMgr.guiMgr.panelCache:HidePanels()
        
        if LuaUIMgr.uiRoot ~= nil then
            GameObject.DontDestroyOnLoad(LuaUIMgr.uiRoot.gameObject)
        end
    end
    -- LoadingUtils.InitCardAtlases()
    -- clear ui loading requests

     --所以，注释上面的HidePanels之后，这里来捣乱了？？？
     --也冤枉你了，特喵LoadingPanel根本就和你没关系
    PanelManager.ClearAll()
    
    PanelManager.abandonTouch = true 
    -- loading panel
    -- if not LuaDataMgr.InSimpleChatMode then
    --     yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.LOADING))
    --     yield(CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingPanel.OnLoadingBegin, nil))
    -- end
    PanelManager.abandonTouch = false
    -- clear preload resources
    PreloadMgr:TryFreeRaidResCache()
    
    if not LuaDataMgr.InSimpleChatMode then
        --print("难道是oldRoot的锅？？？")
        -- switch scene to clear resources
        -- GuiMgr.SetLoadingContent('加载Loading'); yield(WaitableUtils.WaitTime(0.1))
        -- SceneManager.LoadScene("Loading")

        local tempLoadingPanelName = "LoadingSwitchPanel"
        if not this.isLogin then
            tempLoadingPanelName = "LoadingSwitchPanel"
        end

        if oldRoot ~= nil then
        --print("真的是oldRoot的锅？？？在这里把LoadingPanel挪过来就好了嘛")
        if nil ~= LuaUIMgr.uiRoot then
            local tempLoadingPanel = GameObject.Find(tempLoadingPanelName)
            local tempLoadingParent =  UIUtils.FindChildGo(LuaUIMgr.uiRoot, "Camera/FrontUI/AnchorCenter")
            if nil ~= tempLoadingPanel and nil ~= tempLoadingParent then
                tempLoadingPanel.transform:SetParent(tempLoadingParent.transform)
            end
        end
            GameObject.Destroy(oldRoot)
        end
    end
    if this.isLogin then
        --插个队，加载个图集
        local wait = ResourceMgr.LoadResource("Res/Atlas/UI/Prop.prefab", typeof(UIAtlas), true)
        yield(wait)
        UnityClassUtils.IconProp = wait.Resource:GetComponent(typeof(UIAtlas))
        wait = ResourceMgr.LoadResource("Res/Atlas/UI/Iconweapon.prefab", typeof(UIAtlas), true)
        yield(wait)
        UnityClassUtils.IconWeapon = wait.Resource:GetComponent(typeof(UIAtlas))

        wait = ResourceMgr.LoadResource("Res/Atlas/UI/Iconbuilding.prefab", typeof(UIAtlas), true)
        yield(wait)
        UnityClassUtils.IconBuilding = wait.Resource:GetComponent(typeof(UIAtlas))

        GameDataMgr.Instance:SendMessageForGMMessage(PlayerPrefs.GetInt("PREFERRED_LANGUAGE", 11))
        while MainMgr.Instance.isGMMessageFlag do
            yield()
        end

        local tempVersionString = PlayerPrefs.GetString("VersionNotice")
        if nil ~= tempVersionString and tempVersionString == GameDataMgr.Instance.appVersion then
            MainMgr.Instance.isAppUpdateFlag = 0
            MainMgr.Instance.canEnterGame = true
        else
            PlayerPrefs.SetString("VersionNotice", GameDataMgr.Instance.appVersion)
            PanelManager.CheckShow(PanelId.UPDATE_MESSAGE, {false, -1})
            -- if MainMgr.Instance.isAppUpdateFlag == 1 then
            --     --不需要强更
            --     PanelManager.CheckShow(PanelId.UPDATE_MESSAGE, false)
            -- elseif MainMgr.Instance.isAppUpdateFlag == 2 then
            --     PanelManager.CheckShow(PanelId.UPDATE_MESSAGE, true)
            -- else
            --     PanelManager.CheckShow(PanelId.UPDATE_MESSAGE)
            -- end
        end
        while MainMgr.Instance.isAppUpdateFlag ~= 0 do
            yield()
        end
    end
    -- load target scene
    if Camera.main then
        Camera.main.transform.localPosition = Vector3.New(0, -1000, 0)
    end
    --TODO:zisong, config tool
    -- yield(ResourceMgr.LoadScene("Res/Scenes/home/home"))
    -- print("raidCfg.SceneId:"..raidCfg.SceneId)
    if raidCfg ~= nil then
        local sceneConfig = SceneConfig.GetConfig(raidCfg.SceneId)
        if sceneConfig ~= nil then
            local sceneName = sceneConfig.SceneFileClient
            local scenePath = string.format(BundleConsts.RAID_SCENE_BUNDLE_PATH_FORMATTER, sceneName, sceneName)

            -- print("scenePath:"..scenePath)

            Utils.LogDuration('before LoadScene')
            yield(ResourceMgr.LoadScene(scenePath))
            Utils.LogDuration('after loadingscene')
        end
        
        -- init nav info
        -- GuiMgr.SetLoadingContent('初始化寻路'); yield(WaitableUtils.WaitTime(0.1))
        -- PlayerRouteMgr:Init(raidCfg.SceneId)
    end
    
    -- load hero
    if (Utils.CheckInWorldRaid(LuaDataMgr.gameDataMgr.CurrentRaidId)) then
        csLoadingUtils.CreateWorld()
        MainMgr.Instance.isRoleLoaded = true
        MainMgr.Instance:FinishLoadingRoleAndScene()
    else
        csLoadingUtils.CreateHero()
            --显示所有建筑
        if (Utils.CheckInHomeRaid(LuaDataMgr.gameDataMgr.CurrentRaidId) or WorldMapMgr:IsInNeighborHome()) then
--            FurnitureMgr:ShowAllFurniture()
--            BuildingManager:ShowAllBuilding()
        end
    end


    -- load ui
    -- if LuaDataMgr.InSimpleChatMode then
    --     yield(CoroutineMgr.StartCoroutine(LoadingUtils.InitUIInSimpleChat))
    -- else
        GuiMgr.SetLoadingContent('初始化UI', this.isLogin)
        yield(WaitableUtils.WaitTime(0.1))
        yield(CoroutineMgr.StartCoroutine(LoadingUtils.InitUI))
    -- end
    -- set hp
    MessageMgr.SendMessage(EventConstants.HIDE_WAITING_PANEL)

    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL)
end

-- 关闭无关的ui
function LoadingUtils.CloseIrrelevantPanels()
    for i=1,#LoadingUtils.IrrelevantPanels do
        PanelManager.Close(LoadingUtils.IrrelevantPanels[i], nil)
    end
end

function LoadingUtils.InitUIInSimpleChat()
    Utils.LogDuration('start InitUIInSimpleChat')
    --重新加载地图面板
    PanelManager.Close(PanelId.MAP_VIEW, nil)
    PanelManager.CheckShow(PanelId.MAP_VIEW, nil)
    --先关闭各个需要重新加载的UI
    PanelManager.Close(PanelId.QUICK_MENU, nil)
    PanelManager.Close(PanelId.QUEST_TRACKER, nil)
    PanelManager.Close(PanelId.MINI_MAP_VIEW, nil)
    PanelManager.Close(PanelId.RAID_EXIT_BTN, nil)
    PanelManager.Close(PanelId.BATTLE_CARD_PANEL, nil)
    PanelManager.Close(PanelId.ARENA_SCORE, nil)
    PanelManager.Close(PanelId.ARENA_WAIT_REVIVE, nil)
    PanelManager.Close(PanelId.SYSMSG_CONTINUOUS_KILL, nil)
    PanelManager.Close(PanelId.RAID_TIME, nil)
    PanelManager.Close(PanelId.HU_ZHONG_WU, nil)
    --清除其它可能残留的界面
    LoadingUtils.CloseIrrelevantPanels()
    --右下角菜单
    if GameDataMgr.Instance.isObserve ~= true then
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.QUICK_MENU))
        Utils.LogDuration('after some ui')
        PanelManager.SetActiveById(PanelId.QUICK_MENU, true)
    end
    local raidId = LuaDataMgr.gameDataMgr.CurrentRaidId
    local raidCfg = RaidConfig.GetConfig(raidId)
    if not Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
        --任务追踪面板
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.QUEST_TRACKER))

        --小地图
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.MINI_MAP_VIEW))
        PanelManager.SetActiveById(PanelId.MINI_MAP_VIEW, false)
        --准备场需要显示一下退出按钮。雷峰塔密道测试。
        if raidCfg.Type == RaidType.PvpPrepare then
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.RAID_EXIT_BTN))

            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.PVP_INFO_PANEL))
        end
    else
        if raidId ~= RaidConfig.LingRaid then
            --战斗UI
            if GameDataMgr.Instance.isObserve ~= true then
                yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.BATTLE_CARD_PANEL))
                PanelManager.SetActiveById(PanelId.BATTLE_CARD_PANEL, false)
            end
            if GameDataMgr.Instance:IsPlayerSheShou() or (GameDataMgr.Instance:IsPlayerYiShi() and GameDataMgr.Instance.openAutoGetEnemyModel>0) then
                if GameDataMgr.Instance.isObserve ~= true then
                    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.NORMAL_SKILL_CHANGE))
                    PanelManager.SetActiveById(PanelId.NORMAL_SKILL_CHANGE, false)
                end
            end
        end
        if raidCfg.Rule ~= RaidRule.ProtectRaid and raidCfg.Rule ~= RaidRule.Ladder and raidCfg.Rule ~= RaidRule.Gentlemen then
            --小地图
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.MINI_MAP_VIEW))
            PanelManager.SetActiveById(PanelId.MINI_MAP_VIEW, false)
        end

        if raidCfg.Id == RaidConfig.BattleTest or raidCfg.Type == RaidType.Pvp then
            --pvp计时和分数
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.ARENA_SCORE))

            --pvp复活倒计时
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.ARENA_WAIT_REVIVE))

            --连续击杀别的玩家
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.SYSMSG_CONTINUOUS_KILL))
        else
            --副本计时
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.RAID_TIME))
        end

        --湖中屋
        if raidCfg.Id == 23150041 then
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.HU_ZHONG_WU))
        end
        -- 公共地图PveShare 也不能退出
        if raidCfg.Rule ~= RaidRule.Ladder and raidCfg.Type ~= RaidType.PveShare then
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.RAID_EXIT_BTN))
        end
    end
    --掉落UI
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.DROP))
    PanelManager.SetActiveById(PanelId.DROP, false) --DropPanel在切场景后会被激活，在极简模式下切场景后需要再次关闭
    
    LuaUIMgr.hudPanel.CreatePlayer(GameDataMgr.Instance.myPlayerUnit)
    Utils.LogDuration('after other ui')
end



function LoadingUtils.InitUI()
    local raidId = LuaDataMgr.gameDataMgr.CurrentRaidId
    local raidCfg = RaidConfig.GetConfig(raidId)

    -- print(">>>>>>>>>InitUI raidId:"..raidId)

    --初始化通用背包相关常量
    UIItemOperationUtils.Init()

    --二次确认面板
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.TEMP_COMMON_MESSAGE))
    --新手流程
    --TODO

    --场景切换后ui更新
    if (Utils.CheckInWorldRaid(raidId)) then

        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.WORLD_ENERGY))
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.WORLD_DIAMOND))
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.WORLD_MAINUI_BUTTONS))
        
        -- WorldHUD
        -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load, PanelId.WorldHUD))
        
        --统一加载世界hud
        yield(CoroutineMgr.StartCoroutineWithCallback(
            PanelManager.Load,PanelId.WorldHUD, function (obj)  
            csLoadingUtils.CreateWorldHud() end, true))
        
    else
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.JOYSTICK))
    
        if (Utils.CheckInHomeRaid(raidId) or WorldMapMgr:CheckIsClanRaid(raidId)) then
            --家里才有建造 公会场景也有建造按钮 但是只是一句提醒
            if GameDataMgr.Instance.isObserve ~= true then    
                yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.MINI_MAP_AND_BUILD))
            end
            
        end

        --右下角菜单
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.MAINUI_BUTTONS))
        --玩家头像
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.PLAYER_INFO))
        --玩家血条
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.HP_MY))
        --敌人血条
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.HP_ENEMY))
        --小地图
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.MINI_MAP_VIEW))
        --副本的hud
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.RaidHUD))
        --捡尸体倒计时
        if UnityClassUtils.PickBodyMgr.Instance:GetPickBodyDataByRaidId(raidId) ~= nil then
            yield(CoroutineMgr.StartCoroutine(PanelManager.Load, PanelId.PICK_BODY_COUNT_DOWN_PANEL))
        end
    end

    --Guide
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.GUIDE_MAIN_UI))
    
    -- if not Utils.CheckInBattleRaid(raidCfg.Type, raidId) then
    --     yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.PLAYER_INFO))

    --     --小地图
    --     yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.MINI_MAP_VIEW))
    -- else
        --战斗UI
        --小地图
        -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.MINI_MAP_VIEW)) 
    -- end

    --挂机提示
    -- if LuaDataMgr.inHangupMode then
    --     yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.HANGUP_REMINDER))
    -- else
    --     --yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.HANGUP_REMINDER, true))
    -- end

    --FPS和版本号
    --yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.FPS_DISPLAY))


    --各类飘字
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.BUBBLE_MSG))

    if raidCfg.RaidType == RaidType.Pvp then
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.PVP_NOTICE))
    end

    -- HUD
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.HUD))
    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.GATHER_HUD))
    -- yield(CoroutineMgr.StartCoroutineWithCallback(
    --     PanelManager.Load,PanelId.HUD, function (obj)  
    --     LuaUIMgr.hudPanel.CreatePlayer(GameDataMgr.Instance.myPlayerUnit) end, true))
    
    --auto hide message

    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.SYS_SHOW_MORE_MESSAGE))

    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.SYS_SHOW_AUTO_HIDE_MESSAGE_BOTTOM))
    
    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.SPECIAL_MSG_ALL))

    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.CONNECTING))
    
    --聊天框
    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.CHANNEL_CHAT_PANEL))
    -- GuiMgr.panelCache:get_Item(PanelId.CHANNEL_CHAT_PANEL):SetActive(false)

    yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.CLICK_HINT))

    --经验条
    -- yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.PLAYER_EXP))

    GuiUtils.SetUIVisibleMode(UIVisibleMode.ALL)

    if not LuaDataMgr.isOnPhone then
        yield(CoroutineMgr.StartCoroutine(PanelManager.Load,PanelId.GM))
    end
end

function LoadingUtils.LoadRaidSceneRes(msg)
    this.isLogin = msg
    return CoroutineMgr.StartCoroutine(LoadRaidSceneResCo)
end

return LoadingUtils