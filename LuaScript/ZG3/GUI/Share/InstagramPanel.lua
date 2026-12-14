local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local yield = coroutine.yield
local WaitableUtils = require("ZG3/Engine/Coroutine/WaitableUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UIUtils = require("ZG3/Utils/UIUtils")

local InstagramPanel = {
	
}

local M = InstagramPanel
local this = InstagramPanel

function M.Awake(go)
	this.gameObject = go
	local transform = go.transform
	this.sharelabelEnSpr = UIUtils.FindChildComponent(go, "sharelabel02", UISprite)
	this.sharelabelEn = this.sharelabelEnSpr.gameObject
	this.sharelabelZhSpr = UIUtils.FindChildComponent(go, "sharelabel01", UISprite)
	this.sharelabelZh = this.sharelabelZhSpr.gameObject

	this.UpdateLanguage()
	this.DoInstagram()
end

function M.UpdateLanguage()
	if UnityClassUtils.LanguageString.languageType == UnityClassUtils.LanguageType.CN 
		or UnityClassUtils.LanguageString.languageType == UnityClassUtils.LanguageType.TW then
		if false == this.sharelabelZh.activeSelf then
			this.sharelabelZh:SetActive(true)
		end
		if this.sharelabelEn.activeSelf then
			this.sharelabelEn:SetActive(false)
		end
	else
		if this.sharelabelZh.activeSelf then
			this.sharelabelZh:SetActive(false)
		end
		if false == this.sharelabelEn.activeSelf then
			this.sharelabelEn:SetActive(true)
		end
	end
end

function M.DoInstagram()
	CoroutineMgr.StartCoroutine(this.DoInstagramCo, nil)
end

function M.DoInstagramCo()
	UnityClassUtils.GameDataMgr.Instance.hardwareCameraManager:CaptureScreen(0, 0, UnityEngine.Screen.width, UnityEngine.Screen.height)
	yield(WaitableUtils.WaitTime(3.0))
	PanelManager.Close(PanelId.INSTAGRAM_PANEL, nil)
end

function M.OnClose()
	PanelManager.CheckShow(PanelId.SHARE_PANEL, nil)
end

return InstagramPanel