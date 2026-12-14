local ZG3Main = ZG3.ZG3Main
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local UIUtils = require("ZG3/Utils/UIUtils")
local PlayerPrefs = UnityEngine.PlayerPrefs
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local MessageManager = require("ZG3/Manager/MessageManager")
local UnityApplication = UnityEngine.Application


local GDPRPrivacyPanel = {
	isEU = false,
	ageAbove16 = false,
	serviceReaded = false,
	policyReaded = false,

	serviceUrl = "http://qjnnc3.eleximg.com/service.html",
	policyUrl = "http://qjnnc3.eleximg.com/policy.html",

	defaultLabel = "1001656",
	privacyLabel = "1001663",
}

local M = GDPRPrivacyPanel
local this = GDPRPrivacyPanel

function M.Awake(go)
	this.gameObject = go

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
	this.titleLabel = UIUtils.FindChildComponent(go, "PrivacyBG/TopBG/TopLabel", UILabel)
	this.Area = UIUtils.FindChildGo(go, "PrivacyBG/Area")
	this.Age = UIUtils.FindChildGo(go, "PrivacyBG/Age")
	this.Privacy = UIUtils.FindChildGo(go, "PrivacyBG/Privacy")
	this.Agree = UIUtils.FindChildGo(go, "PrivacyBG/Agree")
	this.Return = UIUtils.FindChildGo(go, "PrivacyBG/Return")

	this.AreaToggleNon = UIUtils.FindChildComponent(go, "PrivacyBG/Area/Toggle/Btn_01", UIToggle)
	this.AreaToggle = UIUtils.FindChildComponent(go, "PrivacyBG/Area/Toggle/Btn_02", UIToggle)
	this.AgeToggle = UIUtils.FindChildComponent(go, "PrivacyBG/Age/Toggle/Btn_01", UIToggle)
	this.AgeToggleNon = UIUtils.FindChildComponent(go, "PrivacyBG/Age/Toggle/Btn_02", UIToggle)
	this.PrivacyToggleService = UIUtils.FindChildComponent(go, "PrivacyBG/Privacy/Toggle/Btn_01", UIToggle)
	this.PrivacyTogglePolicy = UIUtils.FindChildComponent(go, "PrivacyBG/Privacy/Toggle/Btn_02", UIToggle)

    -- BC_GDPR_NON_EU_EURA = 230,
    -- BC_GDPR_EU_EURA = 231,
    -- BC_GDPR_AREA_CONFIRM = 232,
    -- BC_GDPR_NOT_16_YEARS_OLD = 233,
    -- BC_GDPR_16_YEARS_OLD = 234,
    -- BC_GDPR_AGE_CONFIRM = 235,
    -- BC_GDPR_PRIVACY_SERVICE = 236,
    -- BC_GDPR_PRIVACY_POLICY = 237,
    -- BC_GDPR_PRIVACY_YES = 238,
    -- BC_GDPR_PRIVACY_NO = 239,
    -- BC_GDPR_PRIVACY_FAILED_CONFIRM = 240,
    -- BC_GDPR_AGE_FAILED_CONFIRM = 241,
    -- BC_GDPR_PRIVACY_OPEN_SERVICE = 242,
    -- BC_GDPR_PRIVACY_OPEN_POLICY = 243,
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_NON_EU_EURA, this.ClickNonEU)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_EU_EURA, this.ClickEU)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_AREA_CONFIRM, this.AreaConfirm)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_NOT_16_YEARS_OLD, this.ClickNot16)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_16_YEARS_OLD, this.Click16)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_AGE_CONFIRM, this.AgeConfirm)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_PRIVACY_SERVICE, this.ClickService)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_PRIVACY_POLICY, this.ClickPolicy)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_PRIVACY_YES, this.ClickPrivacyYes)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_PRIVACY_NO, this.ClickPrivacyNo)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_PRIVACY_FAILED_CONFIRM, this.ClickPrivacyFailedConfirm)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_AGE_FAILED_CONFIRM, this.ClickAgeFailedConfirm)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_PRIVACY_OPEN_SERVICE, this.ClickOpenService)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_GDPR_PRIVACY_OPEN_POLICY, this.ClickOpenPolicy)
end

function M.OnShow(msg)
	this.RefreshAll()
end

function M.RefreshAll()
	if this.isEU == true then
		this.AreaToggle:Set(true, true)
		this.AreaToggleNon:Set(false, true)
	else
		this.AreaToggleNon:Set(true, true)
		this.AreaToggle:Set(false, true)
	end
	if this.ageAbove16 == true then
		this.AgeToggle:Set(true, true)
		this.AgeToggleNon:Set(false, true)
	else
		this.AgeToggleNon:Set(true, true)
		this.AgeToggle:Set(false, true)
	end
	if this.serviceReaded == true then
		this.PrivacyToggleService:Set(true, true)
	else
		this.PrivacyToggleService:Set(false, true)
	end
	if this.policyReaded == true then
		this.PrivacyTogglePolicy:Set(true, true)
	else
		this.PrivacyTogglePolicy:Set(false, true)
	end

	if false == this.Area.activeSelf then
		this.Area:SetActive(true)
	end
	if this.Age.activeSelf then
		this.Age:SetActive(false)
	end
	if this.Privacy.activeSelf then
		this.Privacy:SetActive(false)
	end
	if this.Agree.activeSelf then
		this.Agree:SetActive(false)
	end
	if this.Return.activeSelf then
		this.Return:SetActive(false)
	end

	this.titleLabel.text = UnityClassUtils.LanguageString.GetLang(this.defaultLabel)
end

function M.GDPRCheckPassed()
	PlayerPrefs.SetInt(ZG3.Constants.PlayerPrefsKeyConstants.GDPRPassed, 1)
	ZG3Main.Instance.GDPRPassed = true
	PanelManager.Close(PanelId.GDPR_PANEL, nil)
end

function M.GDPRCheckFailed()
	this.isEU = false
	this.ageAbove16 = false
	this.serviceReaded = false
	this.policyReaded = false

	this.RefreshAll()
end

function M.ClickNonEU(msg)
	this.isEU = false
	this.AreaToggleNon:Set(true, true)
end

function M.ClickEU(msg)
	this.isEU = true
	this.AreaToggle:Set(true, true)
end

function M.AreaConfirm(msg)
	if this.isEU == true then
		if this.Area.activeSelf then
			this.Area:SetActive(false)
		end
		if false == this.Age.activeSelf then
			this.Age:SetActive(true)
		end
	else
		this.GDPRCheckPassed()
	end
end

function M.ClickNot16(msg)
	this.ageAbove16 = false
	this.AgeToggleNon:Set(true, true)
end

function M.Click16(msg)
	this.ageAbove16 = true
	this.AgeToggle:Set(true, true)
end

function M.AgeConfirm(msg)
	if this.ageAbove16 == true then
		if this.Age.activeSelf then
			this.Age:SetActive(false)
		end
		if false == this.Privacy.activeSelf then
			this.Privacy:SetActive(true)
			this.titleLabel.text = UnityClassUtils.LanguageString.GetLang(this.privacyLabel)
		end
	else
		if this.Age.activeSelf then
			this.Age:SetActive(false)
		end
		if false == this.Return.activeSelf then
			this.Return:SetActive(true)
		end
	end
end

function M.ClickService(msg)
	if this.serviceReaded == false then
		this.serviceReaded = true
		this.PrivacyToggleService:Set(true, true)
	else
		this.serviceReaded = false
		this.PrivacyToggleService:Set(false, true)
	end
end

function M.ClickPolicy(msg)
	if this.policyReaded == false then
		this.policyReaded = true
		this.PrivacyTogglePolicy:Set(true, true)
	else
		this.policyReaded = false
		this.PrivacyTogglePolicy:Set(false, true)
	end
end

function M.ClickPrivacyYes(msg)
	if this.serviceReaded == false or this.policyReaded == false then
		this.ClickPrivacyNo(msg)
		return
	end
	this.GDPRCheckPassed()
end

function M.ClickPrivacyNo(msg)
	if this.Privacy.activeSelf then
		this.Privacy:SetActive(false)
	end
	if false == this.Agree.activeSelf then
		this.Agree:SetActive(true)
		this.titleLabel.text = UnityClassUtils.LanguageString.GetLang(this.defaultLabel)
	end
end

function M.ClickPrivacyFailedConfirm(msg)
	if this.Agree.activeSelf then
		this.Agree:SetActive(false)
	end
	if false == this.Privacy.activeSelf then
		this.Privacy:SetActive(true)
		this.titleLabel.text = UnityClassUtils.LanguageString.GetLang(this.privacyLabel)
	end
end

function M.ClickAgeFailedConfirm(msg)
	this.GDPRCheckFailed()
end

function M.ClickOpenService(msg)
	UnityApplication.OpenURL(this.serviceUrl)
end

function M.ClickOpenPolicy(msg)
	UnityApplication.OpenURL(this.policyUrl)
end

return GDPRPrivacyPanel