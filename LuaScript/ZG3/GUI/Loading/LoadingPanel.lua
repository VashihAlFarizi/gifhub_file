local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local GuiMgr = ZG3.GUI.GuiMgr.Instance
local EventConstants = require("ZG3/Constants/EventConstants")
local MessageManager = require("ZG3/Manager/MessageManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local Texture = UnityEngine.Texture
local DisplayMessageMgr = require("ZG3/GUI/Message/DisplayMessageMgr")
local RaidConfig = LTConfig.RaidConfig
local Utils = require("ZG3/Utils/Utils")
local GameDataMgr = ZG3.Engine.GameDataMgr
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local M = {
    START_X = -393,
    END_X = 412,
    STEP_PROGRESS = 0.015,
    BG_IMAGE_PATH_FORMATTER         = "Res/Textures/UI/Loading/loading_image%d_720.png",
    BG_IMAGE_PATH_FORMATTER_BUNDLE  = "Res/Textures/UI/Loading/loading_image%d_720.tex",
    VERTICAL_BG_INDEX = { 1 },
    HORIZONTAL_BG_INDEX = { 2, 3 },

    DOT_COUNT = 0,  --loading...后面的点个数

}
local this = M
local yield = coroutine.yield

function M.Awake(go)
    this.gameObject = go
    this.bgTexture = go.transform:Find("Texture"):GetComponent(typeof(UITexture))
    this.loadingTipLabel = go.transform:Find("LoadingTip"):GetComponent(typeof(UILabel))
    this.contentLabel = go.transform:Find("Content"):GetComponent(typeof(UILabel))
    this.progressBarObj = go.transform:Find("ProcessBar").gameObject

    --进度实际控制的go,利用遮罩实现
    this.progressBarForground = go.transform:Find("ProcessBar/ProcessBar"):GetComponent(typeof(UISprite))
    this.LoadingLabel = go.transform:Find("ProcessBar/LoadingLabel"):GetComponent(typeof(UILabel))
    this.VersionLabel = go.transform:Find("VersionLabel"):GetComponent(typeof(UILabel))

    -- this.progressBarHeadTrans = this.progressBarObj.transform:Find("LightPanel/LightHead")
    
    GuiMgr.loadingPanel = this
    this.headPos = this.progressBarForground.transform.localPosition
    MessageManager.AddMessageListener(EventConstants.PLAYER_AND_SCENE_LOADED, this.OnLoadSceneComplete)
    --MessageManager.AddMessageListener(EventConstants.LOGIN_FINISH, this.OnLoginComplete)
    -- MessageManager.AddMessageListener(EventConstants.CACHE_CARD_MODEL_FINISH, this.OnCacheCardModelComplete)
    this.loadSceneOver = false
    this.cacheCardModelOver = true
    this.loginOver = false
    -- 战斗场景需要预加载模型
    -- TODO: zisong, preload
    -- local raidId = LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId
    -- local raidCfg = RaidConfig.GetConfig(raidId)
    -- if Utils.CheckInBattleRaid(raidCfg.Type, raidId)  and not GameDataMgr.Instance.isObserve then
    --     this.cacheCardModelOver = false
    -- end
end

function M.OnDestroy()
    GuiMgr.loadingPanel = nil
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_AND_SCENE_LOADED, this.OnLoadSceneComplete)
    --MessageManager.RemoveMessageListener(EventConstants.LOGIN_FINISH, this.OnLoginComplete)
    -- MessageManager.RemoveMessageListener(EventConstants.CACHE_CARD_MODEL_FINISH, this.OnCacheCardModelComplete)
end

function M.OnLoadSceneComplete(msg)
    this.loadSceneOver = true
end

function M.OnCacheCardModelComplete(msg)
    this.cacheCardModelOver = true
end

function M.OnLoginComplete(msg)
    this.loginOver = true
end

function M.OnLoadingComplete()
    -- clear resource
    this.bgTexture.mainTexture = nil

    --通知loading即将关闭
    MessageManager.SendMessage(EventConstants.MESSAGE_ON_CLOSE_LOADING, nil)
    -- close self
    PanelManager.Close(PanelId.LOADING, nil)
end

local function SelectBgTexture()
    local bgIndex = 0
    local indexArr = nil
    -- check screen orientation
    if GuiMgr.IsScreenVertical then
        indexArr = this.VERTICAL_BG_INDEX
    else
        indexArr = this.HORIZONTAL_BG_INDEX
    end

    -- random select
    math.randomseed(os.time())
    bgIndex = indexArr[math.random(1, #indexArr)]

    local path = nil
    if LuaDataMgr.useBundle then
        path = string.format(this.BG_IMAGE_PATH_FORMATTER_BUNDLE, bgIndex)
    else
        path = string.format(this.BG_IMAGE_PATH_FORMATTER, bgIndex)
    end
    return path
end

function M.OnLoadingBegin()
    -- reset
    this.headPos.x = this.START_X
    -- this.progressBarHeadTrans.localPosition = this.headPos
    this.currentProgress = 0
    this.targetProgress = 0
    this.loadingTipLabel.gameObject:SetActive(false)
    this.progressBarObj:SetActive(false)

    -- loading bg
    local path = SelectBgTexture()
    local waitRes = ResourceMgr.LoadResource(path, typeof(Texture), false)
    local yield = coroutine.yield
    yield(waitRes)
    this.bgTexture.mainTexture = waitRes.Resource

    -- show tip
    this.loadingTipLabel.text = DisplayMessageMgr.GetRandomTips()
    this.loadingTipLabel.gameObject:SetActive(true)

    -- show progress bar
    this.progressBarObj:SetActive(true)
    this.targetProgress = 0.7

    --版本号显示
    this.VersionLabel.text = GameDataMgr.Instance.appVersion

end

function M.AddProgress(delta)
    this.targetProgress = this.targetProgress + delta
    -- UnityClassUtils.LogUtils.Debug(this.targetProgress)
end

local function LoginFinishCo()
    this.currentProgress = this.targetProgress + this.STEP_PROGRESS
    this.headPos.x = this.END_X
    -- this.progressBarHeadTrans.localPosition = this.headPos
    this.progressBarForground.fillAmount = this.currentProgress
    -- UnityClassUtils.LogUtils.Debug("1 fillAmount:"..this.currentProgress)
    yield(WaitableUtils.WaitTime(0.1))
    this.loginOver = false
    this.OnLoadingComplete()
end

local function LoadFinishCo()
    this.currentProgress = this.targetProgress + this.STEP_PROGRESS
    this.headPos.x = this.END_X
    -- this.progressBarHeadTrans.localPosition = this.headPos
    this.progressBarForground.fillAmount = this.currentProgress
    -- UnityClassUtils.LogUtils.Debug("2 fillAmount:"..this.currentProgress)
    yield(WaitableUtils.WaitTime(0.1))
    this.OnLoadingComplete()
end

function M.CheckLoadComplete()
    if this.loginOver then
        CoroutineMgr.StartCoroutine(LoginFinishCo)
    end
    if this.loadSceneOver and this.cacheCardModelOver then
        CoroutineMgr.StartCoroutine(LoadFinishCo)
    end
end

function M.Update()
    this.SetProgress()
    this.CheckLoadComplete()
end

function M.SetProgress()
    if this.currentProgress <= this.targetProgress then
        this.currentProgress = this.currentProgress + this.STEP_PROGRESS
        this.headPos.x = this.headPos.x + this.STEP_PROGRESS * (this.END_X - this.START_X)
        -- this.progressBarHeadTrans.localPosition = this.headPos
        this.progressBarForground.fillAmount = this.currentProgress
        -- UnityClassUtils.LogUtils.Debug("3 fillAmount:"..this.currentProgress)

        local loadingStr = "Loading"
        this.DOT_COUNT = this.DOT_COUNT + 1
        this.DOT_COUNT = this.DOT_COUNT % 5 -- 0--4个点
        for i=1,this.DOT_COUNT do
            loadingStr = loadingStr.."."
        end

        this.LoadingLabel.text = loadingStr

    end
end

function M.SetLoadingContent(msg)
    this.contentLabel.text = msg
    -- UnityClassUtils.LogUtils.Debug("SetLoadingContent:"..msg)
end

return this
