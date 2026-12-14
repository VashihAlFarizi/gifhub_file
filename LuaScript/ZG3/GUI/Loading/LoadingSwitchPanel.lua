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
local GameMgr = ZG3.Engine.GameMgr.Instance

local M = {
    STEP_PROGRESS = 0.015,
    BG_IMAGE_PATH_FORMATTER         = "Res/Textures/UI/Loading/loadingAtlas/LoadingSwitch_Bg%d.png",
    BG_IMAGE_PATH_FORMATTER_BUNDLE  = "Res/Textures/UI/Loading/loadingAtlas/LoadingSwitch_Bg%d.tex",
    VERTICAL_LOGIN_BG_INDEX = 1,
    HORIZONTAL_LOGIN_BG_INDEX = 1,
    VERTICAL_BG_INDEX_MAP = { 2, 3, 4, 5 },
    HORIZONTAL_BG_INDEX_MAP = { 2, 3, 4, 5 },

    DOT_COUNT = 0,  --loading...后面的点个数
}
local this = M
local yield = coroutine.yield

--local
local function LoginFinishCo()
    this.currentProgress = this.targetProgress + this.STEP_PROGRESS
    this.progressBarForground.fillAmount = this.currentProgress
    this.LoadingProgressBar.fillAmount = this.currentProgress
    -- UnityClassUtils.LogUtils.Debug("1 fillAmount:"..this.currentProgress)
    yield(WaitableUtils.WaitTime(1.5))
    this.loginOver = false
    this.OnLoadingComplete()
end

local function LoadFinishCo()
    this.loadSceneOver = false
    this.cacheCardModelOver = false
    this.currentProgress = this.targetProgress + this.STEP_PROGRESS
    this.progressBarForground.fillAmount = this.currentProgress
    this.LoadingProgressBar.fillAmount = this.currentProgress
    -- UnityClassUtils.LogUtils.Debug("2 fillAmount:"..this.currentProgress)
    yield(WaitableUtils.WaitTime(1.5))
    this.OnLoadingComplete()
end
--end

function M.Awake(go)
    UnityClassUtils.LogUtils.Debug("--------------------------------------------------------")
    this.gameObject = go
    this.bgTexture = go.transform:Find("LoadingSwitchBG"):GetComponent(typeof(UITexture))
    this.loadingTipLabel = go.transform:Find("LoadingSwitchUnder/LoadingSwitchUnderLabel"):GetComponent(typeof(UILabel))
    this.contentLabel = go.transform:Find("LoadingSwitchUnder/PromptLabel"):GetComponent(typeof(UILabel))
    this.progressBarObj = go.transform:Find("LoadingSlideBgSprite").gameObject

    --进度实际控制的go,利用遮罩实现
    this.progressBarForground = go.transform:Find("LoadingSlideBgSprite/LoadingForeSprite"):GetComponent(typeof(UISprite))
    this.LoadingProgressBar = go.transform:Find("LoadingProgressBar"):GetComponent(typeof(UISprite))
    --第三版Loading的美术
    this.LoadingProgressLabel = go.transform:Find("LoadingLabel/Label"):GetComponent(typeof(UILabel))
    --this.LoadingLabel = go.transform:Find("LoadingSlideBgSprite/NumberLabel"):GetComponent(typeof(UILabel))

    -- this.progressBarHeadTrans = this.progressBarObj.transform:Find("LightPanel/LightHead")

    --版本
    this.versionLabel = go.transform:Find("VersionLabel"):GetComponent(typeof(UILabel))

    --完成精度条后播放小动画
    this.LoadingCompleteAnimationObj = go.transform:Find("Loading").gameObject
    
    GuiMgr.loadingSwitchPanel = this

    CoroutineMgr.StartCoroutine(LuaDataMgr.guiMgr.loadingSwitchPanel.OnLoadingBegin, nil)
    this.SetLoadingContent("Loading")

    MessageManager.AddMessageListener(EventConstants.PLAYER_AND_SCENE_LOADED, this.OnLoadSceneComplete)
    --MessageManager.AddMessageListener(EventConstants.LOGIN_FINISH, this.OnLoginComplete)
    -- MessageManager.AddMessageListener(EventConstants.CACHE_CARD_MODEL_FINISH, this.OnCacheCardModelComplete)
    this.loadSceneOver = false
    this.cacheCardModelOver = true
    this.loginOver = false
    this.isStartPlayAnimation = false
    this.isProgressBarStartFaded = false
    this.fadedTime = 0.5
    this.deltaFadedTimer = 0
    -- 战斗场景需要预加载模型
    -- TODO: zisong, preload
    -- local raidId = LuaDataMgr.gameDataMgr.myPlayerInfo.InfoLogin.RaidId
    -- local raidCfg = RaidConfig.GetConfig(raidId)
    -- if Utils.CheckInBattleRaid(raidCfg.Type, raidId)  and not GameDataMgr.Instance.isObserve then
    --     this.cacheCardModelOver = false
    -- end
end

function M.OnDestroy()
    GuiMgr.loadingSwitchPanel = nil
    MessageManager.RemoveMessageListener(EventConstants.PLAYER_AND_SCENE_LOADED, this.OnLoadSceneComplete)

    --this.LoadingProgressBar.fillAmount = 0
    --this.LoadingProgressBar.gameObject:SetActive(true)
    this.LoadingProgressLabel.text = "0%"
    this.LoadingProgressLabel.gameObject:SetActive(true)
    this.LoadingCompleteAnimationObj:SetActive(false)
    this.isStartPlayAnimation = false
    this.isProgressBarStartFaded = false
    this.deltaFadedTimer = 0
    --MessageManager.RemoveMessageListener(EventConstants.LOGIN_FINISH, this.OnLoginComplete)
    -- MessageManager.RemoveMessageListener(EventConstants.CACHE_CARD_MODEL_FINISH, this.OnCacheCardModelComplete)
end

function M.OnLoadSceneComplete(msg)
    this.loadSceneOver = true
    if this.cacheCardModelOver then
        CoroutineMgr.StartCoroutine(LoadFinishCo)
    end
end

function M.OnCacheCardModelComplete(msg)
    this.cacheCardModelOver = true
    if this.loadSceneOver then
        CoroutineMgr.StartCoroutine(LoadFinishCo)
    end
end

function M.OnLoginComplete(msg)
    CoroutineMgr.StartCoroutine(LoginFinishCo)
end

function M.OnLoadingComplete()
    -- clear resource
    this.bgTexture.mainTexture = nil
    --通知loading即将关闭
    MessageManager.SendMessage(EventConstants.MESSAGE_ON_CLOSE_LOADING, nil)
    -- close self
    PanelManager.Close(PanelId.SWITCHLOADING)
end

local function SelectBgTexture()
    local bgIndex = 0
    if UnityClassUtils.ZG3Main.Instance.IsLogin then
        if GuiMgr.IsScreenVertical then
            bgIndex = this.VERTICAL_LOGIN_BG_INDEX
        else
            bgIndex = this.HORIZONTAL_LOGIN_BG_INDEX
        end
    else
        local indexArr = nil
        -- check screen orientation
        if GuiMgr.IsScreenVertical then
            indexArr = this.VERTICAL_BG_INDEX_MAP
        else
            indexArr = this.HORIZONTAL_BG_INDEX_MAP
        end

        -- random select
        math.randomseed(os.time())
        bgIndex = indexArr[math.random(1, #indexArr)]
    end

    UnityClassUtils.LogUtils.Debug("当前使用的loading背景id是：" .. bgIndex)
--    local path = nil
--    if LuaDataMgr.useBundle then
--        path = string.format(this.BG_IMAGE_PATH_FORMATTER_BUNDLE, bgIndex)
--    else
--        path = string.format(this.BG_IMAGE_PATH_FORMATTER, bgIndex)
--    end
--    return path
    return bgIndex
end

function M.OnLoadingBegin()
    -- reset
    this.currentProgress = 0
    this.targetProgress = 0
    this.loadingTipLabel.gameObject:SetActive(false)
    --this.progressBarObj:SetActive(false)

    -- loading bg
    local pathIndex = SelectBgTexture()
--    local waitRes = ResourceMgr.LoadResource(path, typeof(Texture), false)
--    local yield = coroutine.yield
--    yield(waitRes)
--    this.bgTexture.mainTexture = waitRes.Resource
    this.bgTexture.mainTexture = GameMgr.LoadingMainTextureList[pathIndex - 1]

    -- show tip
    --this.loadingTipLabel.text = DisplayMessageMgr.GetRandomTips()
    if UnityClassUtils.GameDataMgr.Instance.IsReviewPkg then
        this.loadingTipLabel.text = UnityClassUtils.LanguageString.GetLang("1001371")
    else
        this.loadingTipLabel.text = UnityClassUtils.GetRandomTips()
    end
    this.loadingTipLabel.gameObject:SetActive(true)

    -- show progress bar
    --this.progressBarObj:SetActive(true)
    this.targetProgress = 0.4
    UnityClassUtils.LogUtils.Debug(this.targetProgress)
    if UnityClassUtils.ZG3Main.Instance.IsLogin then
        this.versionLabel.text = GameDataMgr.Instance.appVersion
        if not this.versionLabel.gameObject.activeSelf then
            this.versionLabel.gameObject:SetActive(true)
        end
    else
        if this.versionLabel.gameObject.activeSelf then
            this.versionLabel.gameObject:SetActive(false)
        end
    end
end

function M.AddProgress(delta)
    this.targetProgress = this.targetProgress + delta
    if this.targetProgress > 1 then
        this.targetProgress = 1
    end
    -- UnityClassUtils.LogUtils.Debug(this.targetProgress)
end

--版本原因被遗弃了
function M.PlayLoadingCompleteAnimation()
    this.isStartPlayAnimation = true
    --this.LoadingProgressBar.gameObject:SetActive(false)
    this.LoadingCompleteAnimationObj:SetActive(true)
end



function M.Update()
    this.SetProgress()
    --this.LoadingProgressBarFaded()
end

function M.SetProgress()
    if this.currentProgress <= this.targetProgress then
        this.currentProgress = this.currentProgress + this.STEP_PROGRESS
        if this.currentProgress > 1 then
            this.currentProgress = 1
        end
        this.progressBarForground.fillAmount = this.currentProgress
        --this.LoadingProgressBar.fillAmount = this.currentProgress
        this.LoadingProgressLabel.text = string.format("%d", this.currentProgress * 100).."%"
        -- if not this.isStartPlayAnimation and this.currentProgress >= 0.7 then
        --     this.targetProgress = 1
        --     --this.PlayLoadingCompleteAnimation()
        -- end
        -- UnityClassUtils.LogUtils.Debug("3 fillAmount:"..this.currentProgress)

--[[        local loadingStr = "Loading"
        this.DOT_COUNT = this.DOT_COUNT + 1
        this.DOT_COUNT = this.DOT_COUNT % 5 -- 0--4个点
        for i=1,this.DOT_COUNT do
            loadingStr = loadingStr.."."
        end

        this.LoadingLabel.text = loadingStr
]]
    end
end

--改了版美术就弃用喽
function M.LoadingProgressBarFaded()
    if not this.isProgressBarStartFaded and this.currentProgress >= 0.99 then
        this.deltaFadedTimer = this.deltaFadedTimer + Time.deltaTime / this.fadedTime
        this.LoadingProgressBar.color = Color.Lerp(Color.New(1, 1, 1, 1), Color.New(1, 1, 1, 0), this.deltaFadedTimer)
    end
    if this.deltaFadedTimer >= 0.99 then
        this.isProgressBarStartFaded = true
        this.LoadingProgressBar.color = Color.New(1, 1, 1, 0)
    end
end

function M.SetLoadingContent(msg)
    this.contentLabel.text = msg
    -- UnityClassUtils.LogUtils.Debug("SetLoadingContent:"..msg)
end

return this
