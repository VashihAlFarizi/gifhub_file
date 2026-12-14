local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local GuiUtils = ZG3.Utils.GuiUtils
local GameConfig = LTConfig.GameConfig
local EventConstants = require("ZG3/Constants/EventConstants")
local BundleMgr = ZG3.Engine.BundleMgr
local yield = coroutine.yield
local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local CoroutineManager = require("ZG3/Engine/Coroutine/CoroutineManager")
local Screen = UnityEngine.Screen
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local CommonAnnounceBottomMessage = {
	lastShowTime = 0,
	-- 记录一些可自定义的初始配置
    baseFontSize = nil,
    baseFont = nil,	--默认使用字体
    basePanelPosX = nil,
    basePanelPosY = nil,
    basePanelSizeX = nil,
    basePanelSizeY = nil,
    baseRelativeLayer = nil,
    baseButtonXOffset = nil, --按钮的X轴边距
    baseButtonYOffset = nil, --按钮的Y轴边距
	
	--当前配置    
	curFontSize = nil,
	curFontStr = nil,	--当前使用的字体
    curPanelPosX = nil,
    curPanelPosY = nil,
    curPanelSizeX = nil,
    curPanelSizeY = nil,
    curLayerOffset = nil,
	
	--屏幕大小
	ScreenActiveHeight = nil,
	ScreenActiveWidth = nil,
}

local this = CommonAnnounceBottomMessage

function CommonAnnounceBottomMessage.Awake(go)
	LuaUIMgr.commonAnnounceBottomMessage = this
--LuaTemplate Start
    this.gameObject = go
    local transform = go.transform
    this.LuaComponent = go:GetComponent(typeof(LuaComponent))
    this.SysAutoHideMessageBottomPanel = go:GetComponent(typeof(UIPanel))
    this.BackObject = transform:Find('Back').gameObject
    this.BackSprite = this.BackObject:GetComponent(typeof(UISprite))
    this.BackWidget = this.BackObject:GetComponent(typeof(UIWidget))
    this.MessageObject = transform:Find('Message').gameObject
    this.MessageLabel = this.MessageObject:GetComponent(typeof(UILabel))
    this.MessageWidget = this.MessageObject:GetComponent(typeof(UIWidget))
--LuaTemplate End

	this.MessageTween = this.MessageObject:GetComponent(typeof(TweenAlpha))
	this.BackTween = this.BackObject:GetComponent(typeof(TweenAlpha))
	this.ChangeVisible(false)
	this.ScreenActiveHeight = LuaUIMgr.uiRoot.activeHeight;
	this.ScreenActiveWidth = this.ScreenActiveHeight * Screen.width * 1.0 / Screen.height;	
	this.SaveInitData()	--保存初始配置信息
	
	PanelMsgManager.RegisterHandler(this.LuaComponent, EventConstants.SYNC_ENTER_SCENE, this.Handler) --切场景清除消息
	PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.MESSAGE_CLEAR, this.Handler)--清除现有消息
end

function CommonAnnounceBottomMessage.OnShow(msg)

end

function CommonAnnounceBottomMessage.OnDestroy()
	LuaUIMgr.commonAnnounceBottomMessage = nil
end

function CommonAnnounceBottomMessage.ShowAutoHideMessage( message, autoHideTime, preference)
	if not autoHideTime then
		autoHideTime = GameConfig.HideMessageAfter
	end
	this.MessageTween.delay = autoHideTime
	this.BackTween.delay = autoHideTime
	if Time.time > this.lastShowTime + autoHideTime then
		this.ShowMsg(message, preference)
		this.lastShowTime = Time.time
	else
		coroutine.start(CommonAnnounceBottomMessage.DelayShow, this.lastShowTime + autoHideTime - Time.time, {message = message,preference = preference})
		this.lastShowTime = this.lastShowTime + autoHideTime
	end
end

function CommonAnnounceBottomMessage.DelayShow(time, msg)
	coroutine.wait(time)
	this.ShowMsg(msg.message, msg.preference)
end

function CommonAnnounceBottomMessage.ChangeVisible(vi)
	this.BackObject:SetActive(vi)
	this.MessageObject:SetActive(vi)
end

function CommonAnnounceBottomMessage.ShowMsg(message, preference)
	this.MessageLabel.text = message
	-- this.AutoLayout()
	CoroutineManager.StartCoroutine(CommonAnnounceBottomMessage.ApplyPreference, preference);
end

function CommonAnnounceBottomMessage.AutoLayout()
	local height = this.MessageWidget.height
	local margin = 60 --边框
	this.BackWidget.height = height + margin
	-- 设定锚点之后不再需要修改panel的位置
	--this.gameObject.transform.localPosition = Vector3.New(0, (height+margin)/2, 0)
end
	
--保存初始配置信息
function CommonAnnounceBottomMessage.SaveInitData()
	this.baseFontSize = this.MessageLabel.fontSize
	this.baseFont = this.MessageLabel.trueTypeFont			
	this.basePanelPosX = 0.5 * this.ScreenActiveWidth
    this.basePanelPosY = 0.07 * this.ScreenActiveHeight
    this.basePanelSizeX = 1.0 * this.ScreenActiveWidth
    this.basePanelSizeY = 0.14 * this.ScreenActiveHeight
    this.baseRelativeLayer = this.gameObject.transform:GetComponent(typeof(UIPanel)).depth
	
	--当前配置
	this.curFontSize = this.baseFontSize
	this.curFontStr = "Default"
    this.curPanelPosX = -1.0
    this.curPanelPosY = -1.0
    this.curPanelSizeX = -1.0
    this.curPanelSizeY = -1.0
    this.curLayerOffset = 0
end

--还原初始设置
function CommonAnnounceBottomMessage.InitPreference(preference)
	if preference == nil then
		preference = {}
		preference.FontSize = this.baseFontSize
		preference.Font = this.baseFont
		preference.PanelPosX = this.basePanelPosX
		preference.PanelPosY = this.basePanelPosY
		preference.PanelSizeX = this.basePanelSizeX
		preference.PanelSizeY = this.basePanelSizeY
		preference.RelativeLayer = 0
	else
		if preference.FontSize == nil or preference.FontSize == 0 then
			preference.FontSize = this.baseFontSize
		end
		if preference.Font == nil or preference.Font == "" then
			preference.Font = this.baseFont
		end
		if preference.PanelPosX == nil or preference.PanelPosX < 0 then
			preference.PanelPosX = this.basePanelPosX
		end
		if preference.PanelPosY == nil or preference.PanelPosY < 0 then
			preference.PanelPosY = this.basePanelPosY
		end
		if preference.PanelSizeX == nil or preference.PanelSizeX < 0 then
			preference.PanelSizeX = this.basePanelSizeX
		end
		if preference.PanelSizeY == nil or preference.PanelSizeY < 0 then
			preference.PanelSizeY = this.basePanelSizeY
		end
	end

	return preference
end

--自定义配置
function CommonAnnounceBottomMessage.ApplyPreference(preference)
	preference = this.InitPreference(preference)	--更新配置
	
	this.updateFontSize(preference.FontSize)
	yield(CoroutineManager.StartCoroutine(CommonAnnounceBottomMessage.updateFont, preference.Font))
	this.updatePanelSize(preference.PanelSizeX, preference.PanelSizeY)
	this.updatePanelPos(preference.PanelPosX, preference.PanelPosY)
    this.updateRelativeLayer(preference.RelativeLayer);
	
	this.ChangeVisible(true)
	GuiUtils.PlayTweensForward(this.BackObject, true)
	GuiUtils.PlayTweensForward(this.MessageObject, true)
end


--更新字号
function CommonAnnounceBottomMessage.updateFontSize(FontSize)
	if FontSize == nil or FontSize == 0 or this.curFontSize == FontSize then
		return
	end
	this.curFontSize = FontSize
	this.MessageLabel.fontSize = FontSize
end

--更新字体
function CommonAnnounceBottomMessage.updateFont(toFontStr)
	if Font == nil or this.curFontStr == toFontStr then
		return
	end
	this.curFontStr = toFontStr
	
	UnityClassUtils.LogUtils.Debug("CommonAnnounceBottomMessage执行一次更改字体操作")
	local ttfPath = "Assets/Res/Font/" .. preference.Font .. ".ttf"
	local wait = ResourceMgr.LoadResource(BundleMgr.GetBundlePath(ttfPath), typeof(UnityEngine.Font), false)
	yield(wait)
	local currentFont = wait.Resource
	this.MessageLabel.trueTypeFont = currentFont
end

--更新面板大小
function CommonAnnounceBottomMessage.updatePanelSize(x, y)
	if x < 0 or y < 0 or (this.curPanelSizeX == x and this.curPanelSizeY == y) then
		return
	end
	this.curPanelSizeX = x 
	this.curPanelSizeY = y
	this.BackWidget.width =  x
	this.BackWidget.height =  y
end
	
--更新面板位置
function CommonAnnounceBottomMessage.updatePanelPos(x, y)
	if x < 0 or y < 0 or (this.curPanelPosX == x and this.curPanelPosY == y)then
		return
	end
	this.curPanelPosX = x 
	this.curPanelPosY = y
	this.gameObject.transform.localPosition = Vector3(x - 0.5 * this.ScreenActiveWidth, y - 0.5 * this.ScreenActiveHeight, 0)
end

--更新层级
function CommonAnnounceBottomMessage.updateRelativeLayer(offset)
	if offset == this.curLayerOffset then
		return
	end
	this.curLayerOffset = offset
	this.gameObject.transform:GetComponent(typeof(UIPanel)).depth = this.baseRelativeLayer + offset
end

local btnHandler =
{
    --选择Tab
    [EventConstants.SYNC_ENTER_SCENE] = function(msg)
		this.ChangeVisible(false)
    end,
	
	[EventConstants.MESSAGE_CLEAR] = function(msg)
		this.ChangeVisible(false)
    end,
	
}

function CommonAnnounceBottomMessage.Handler(msg)
	if btnHandler == nil then
		return
	end 
    btnHandler[msg.eventId](msg)
end

return CommonAnnounceBottomMessage

