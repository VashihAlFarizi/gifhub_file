local UIUtils = require("ZG3/Utils/UIUtils")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local Language = ZG3.Language
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local AudioManager = ZG3.Engine.AudioManager
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local GameMgr = ZG3.Engine.GameMgr.Instance
local PlayerPrefs = UnityEngine.PlayerPrefs

local SystemSettingPanel =
{
    UNBIND_BTN_BG = "Setting_Btn_Orange",
    BINDED_BTN_BG = "Setting_Bg_Language",
}

local M = SystemSettingPanel
local this = SystemSettingPanel

function M.Awake(go)
    this.obj = go
    this.faceBookButton = UIUtils.FindChildGo(go, "Setting/Btn_Facebook")

    this.musicSlider = UIUtils.FindChildComponent(go, "Setting/Music/SliderBG", UISlider)
    this.soundSlider = UIUtils.FindChildComponent(go, "Setting/Sound/SliderBG", UISlider)
    this.voiceSlider = UIUtils.FindChildComponent(go, "Setting/Voice/SliderBG", UISlider)

    this.graphicLow = UIUtils.FindChildComponent(go, "Setting/Quality/QualityBG/GRAPHIC_LOW", UIToggle)
    this.graphicMedium = UIUtils.FindChildComponent(go, "Setting/Quality/QualityBG/GRAPHIC_MEDIUM", UIToggle)
    this.graphicHigh = UIUtils.FindChildComponent(go, "Setting/Quality/QualityBG/GRAPHIC_HIGH", UIToggle)

    --this.FacebookBtnObj = UIUtils.FindChildGo(go, "FaceBook/facebook")
    this.FacebookBindLabel = UIUtils.FindChildComponent(go, "FaceBook/facebook/Label_UnbindAccount", UILabel)
    this.FacebookLabel = UIUtils.FindChildComponent(go, "FaceBook/facebook/Label_Account", UILabel)
    this.FacebookBtnSprite = UIUtils.FindChildComponent(go, "FaceBook/facebook", UISprite)

    --this.GooglePlayBtnObj = UIUtils.FindChildGo(go, "GooglePlay/GP")
    this.GooglePlayBindLabel = UIUtils.FindChildComponent(go, "GooglePlay/GP/Label_UnbindAccount", UILabel)
    this.GooglePlayLabel = UIUtils.FindChildComponent(go, "GooglePlay/GP/Label_Account", UILabel)
    this.GooglePlayBtnSprite = UIUtils.FindChildComponent(go, "GooglePlay/GP", UISprite)

    this.LanguagePopupList = UIUtils.FindChildComponent(go, "Setting/Multilingual/MultilingualBG", UIPopupList)

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_GAMESETTING_FACEBOOK_CLICK, this.FaceBookClick)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_GAMESETTING_CLOSE_CLICK, this.CloseClick)

    EventDelegate.Add(this.musicSlider.onChange, EventDelegate.Callback(this.OnMusicValueChange))
    EventDelegate.Add(this.soundSlider.onChange, EventDelegate.Callback(this.OnSoundValueChange))
    EventDelegate.Add(this.voiceSlider.onChange, EventDelegate.Callback(this.OnVoiceValueChange))

    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_GAMESETTING_ACCOUNT_BIND, this.OnBindAccountClick)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_GAMESETTING_ACCOUNT_SWITCH, this.OnSwitchAccountClick)
    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_GAMESETTING_ACCOUNT_NEW, this.OnNewGameClick)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_GAMESETTING_GRAPHIC, this.OnGraphicChange)

    PanelMsgManager.RegisterHandler(luaComp,EventConstants.BC_GAMESETTING_ACCOUNT_FACEBOOK_LOADED, this.RefreshFacebookAccount)

    PanelMsgManager.RegisterButtonHandler(luaComp,EventConstants.BC_MESSAGE_CLICK_SETTING_HELP, this.OnHelpClick)
end

function M.OnShow(msg)
    this.musicSlider.value = AudioManager.Instance.MusicVolume / 10
    this.soundSlider.value = AudioManager.Instance.AudioVolume / 10
    this.voiceSlider.value = AudioManager.Instance.PlayerVolume / 10

    this.AccountData = UnityClassUtils.AccountManager.Instance.m_AccountDatas
    --Account
    this.RefreshFacebookAccount()
    this.InitLanguageList()
    
    this.InitGraphicSetting()
end

function M.InitGraphicSetting()
    if GameMgr.graphicQuality == ZG3.Engine.GraphicQuality.Low then
        this.graphicLow:Set(true, true)
    elseif GameMgr.graphicQuality == ZG3.Engine.GraphicQuality.Medium then
        this.graphicMedium:Set(true, true)
    elseif GameMgr.graphicQuality == ZG3.Engine.GraphicQuality.High then
        this.graphicHigh:Set(true, true)
    end
end


function M.OnMusicValueChange()
    --UnityClassUtils.LogUtils.Debug("OnMusicValueChange============"..this.musicSlider.value)   
    AudioManager.Instance:ChangeVolume(1,this.musicSlider.value * 10)   
end

function M.OnSoundValueChange()
    --UnityClassUtils.LogUtils.Debug("OnSoundValueChange============"..this.soundSlider.value)
    AudioManager.Instance:ChangeVolume(2,this.soundSlider.value * 10)    
end

function M.OnVoiceValueChange()
    --UnityClassUtils.LogUtils.Debug("OnVoiceValueChange============"..this.voiceSlider.value)
    AudioManager.Instance:ChangeVolume(3,this.voiceSlider.value * 10)    
end

function M.CloseClick()
	PanelManager.Close(PanelId.SYSTEMSETTING)
    UnityClassUtils.GuiUtils.SetUIVisibleMode(UnityClassUtils.GuiUtils.UIVisibleMode.ALL);
end

--点击后打开浏览器，跳转至Zgirls2 Facebook主页
function M.FaceBookClick()
	UnityClassUtils.Application.OpenURL("https://www.facebook.com/Zgirls-II-Last-One-123777631654196/")
end

function M.OnBindAccountClick(msg)
    if this.AccountData.Count > 0 then
        for i = 1, this.AccountData.Count do
            if this.AccountData[i - 1].pf == msg.target.name then
                return
            end
        end
    end
    UnityClassUtils.AccountManager.Instance:OnRequestBind(msg.target.name)
end

function M.OnSwitchAccountClick(msg)
    UnityClassUtils.AccountManager.Instance:OnRequestSwitch(msg.target.name)
end

function M.OnGraphicChange(msg)
    if msg.target.name == GameMgr.GRAPHIC_LOW then
        GameMgr.graphicQuality = ZG3.Engine.GraphicQuality.Low
    elseif msg.target.name == GameMgr.GRAPHIC_MEDIUM then
        GameMgr.graphicQuality = ZG3.Engine.GraphicQuality.Medium
    elseif msg.target.name == GameMgr.GRAPHIC_HIGH then
        GameMgr.graphicQuality = ZG3.Engine.GraphicQuality.High
    end
    PlayerPrefs.SetInt(ZG3.Constants.PlayerPrefsKeyConstants.GRAPHIC_QUALITY_SETTING, GameMgr.graphicQuality)
end

function M.OnNewGameClick()

end

function M.RefreshFacebookAccount()
    
    this.FacebookLabel.text = ""
    this.FacebookBtnSprite.spriteName = this.UNBIND_BTN_BG
    this.GooglePlayLabel.text = ""
    this.GooglePlayBtnSprite.spriteName = this.UNBIND_BTN_BG
    
    this.FacebookBindLabel.text = UnityClassUtils.LanguageString.GetLang("1000506")
    this.GooglePlayBindLabel.text = UnityClassUtils.LanguageString.GetLang("1000506")
    if this.AccountData.Count > 0 then
        for i = 1, this.AccountData.Count do
            if this.AccountData[i - 1].pf == "facebook" then
                this.FacebookBindLabel.text = ""
                this.FacebookLabel.text = this.AccountData[i - 1].pfName
                this.FacebookBtnSprite.spriteName = this.BINDED_BTN_BG
            elseif this.AccountData[i - 1].pf == "GP" then
                this.GooglePlayBindLabel.text = ""
                this.GooglePlayLabel.text = this.AccountData[i - 1].pfName
                this.GooglePlayBtnSprite.spriteName = this.BINDED_BTN_BG
            end
        end
    end
end

function M.InitLanguageList()
    this.LanguagePopupList:Clear()
    local languagelist
    if (UnityClassUtils.GameDataMgr.Instance.IsReviewPkg) then
        languagelist = UnityClassUtils.GameConfig.LanguagelistReview
    else
        languagelist = UnityClassUtils.GameConfig.Languagelist
    end
    local tempLanguageList = UnityClassUtils.StrSplit(languagelist, ",")
    for i = 1, #tempLanguageList do
        this.LanguagePopupList:AddItem(tempLanguageList[i])
    end
    UnityClassUtils.LanguageMgr.Instance.m_LanguagePopupList = this.LanguagePopupList

    UnityClassUtils.LanguageMgr.Instance:OnLanguageListChange()
end

--弹开faq
function M.OnHelpClick(msg)
    AIhelpService.Instance:ShowFAQs()
end

return SystemSettingPanel