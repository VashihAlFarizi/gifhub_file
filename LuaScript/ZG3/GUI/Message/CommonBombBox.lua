local LuaComponent = ZG3.Lua.LuaComponent
local EventConstants = require("ZG3/Constants/EventConstants")
local Screen = UnityEngine.Screen
local CoroutineManager = require("ZG3/Engine/Coroutine/CoroutineManager")
local yield = coroutine.yield
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local LuaUtils = ZG3.Utils.LuaUtils
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local CommonBombBox = {
    -- 记录两个button初始位置
	buttonLeftX = nil,
    buttonRightX = nil,
    
    -- 记录一些可自定义的初始配置
    baseFontSize = nil,
    baseFont = nil,
    basePanelPosX = nil,
    basePanelPosY = nil,
    basePanelSizeX = nil,
    basePanelSizeY = nil,
    baseRelativeLayer = nil,
    baseButtonXOffset = nil,            --按钮的X轴边距
    baseButtonYOffset = nil,            --按钮的Y轴边距
    
    --保存当前使用属性
    currentFontSize = nil,
    currentFontStr = nil,
    currentPanelPosX = nil,
    currentPanelPosY = nil,
    currentPanelSizeX = nil,
    currentPanelSizeY = nil,
    currentLayerOffset = nil,
    
    --屏幕大小
    ScreenActiveHeight = nil,
    ScreenActiveWidth = nil,
    
    --左右按钮回调函数
    buttonLeftCallBack = nil,
    buttonRightCallBack = nil,
}

local this = CommonBombBox

function CommonBombBox.Awake(go)
    LuaUIMgr.commonBombBox = this
    this.gameObject = go.transform:Find("Panel").gameObject
    this.LuaComponent = go:GetComponent(typeof(LuaComponent))
    this.bgSprite = this.gameObject.transform:Find("Bg"):GetComponent(typeof(UISprite))
    this.buttonLeft = this.gameObject.transform:Find("ButtonLeft")
    this.buttonRight = this.gameObject.transform:Find("ButtonRight")
    this.message = this.gameObject.transform:Find("Message"):GetComponent(typeof(UILabel))
    this.buttonLeftLabel = this.gameObject.transform:Find("ButtonLeft/Label"):GetComponent(typeof(UILabel))
    this.buttonRightLabel = this.gameObject.transform:Find("ButtonRight/Label"):GetComponent(typeof(UILabel))
    
    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_MESSAGE_COMMONMESSAGE_LEFTBUTTON_CLICK, CommonBombBox.Handler)
    PanelMsgManager.RegisterButtonHandler(this.LuaComponent, EventConstants.BC_MESSAGE_COMMONMESSAGE_RIGHTBUTTON_CLICK, CommonBombBox.Handler)

    this.SaveInitData();
end

--保存初始设置信息
function CommonBombBox.SaveInitData()
    this.buttonLeftX = this.buttonLeft.transform.localPosition.x
    this.buttonRightX = this.buttonRight.transform.localPosition.x
    this.ScreenActiveHeight = LuaUIMgr.uiRoot.activeHeight
    this.ScreenActiveWidth = this.ScreenActiveHeight * Screen.width * 1.0 / Screen.height
    
    this.baseFontSize = this.message.fontSize
    this.baseFont = this.message.trueTypeFont
    this.basePanelPosX = 0.5 * this.ScreenActiveWidth
    this.basePanelPosY = 0.5 * this.ScreenActiveHeight
    this.basePanelSizeX = this.bgSprite.width
    this.basePanelSizeY = this.bgSprite.height
    this.baseRelativeLayer = this.gameObject:GetComponent(typeof(UIPanel)).depth;
    this.baseButtonXOffset = this.bgSprite.width * 0.5 + this.buttonLeft.transform.localPosition.x
    this.baseButtonYOffset = this.bgSprite.height * 0.5 + this.buttonLeft.transform.localPosition.y
    
    this.currentFontSize = this.baseFontSize
    this.currentFontStr = "Default"   
    this.currentPanelPosX = -1.0
    this.currentPanelPosY = -1.0
    this.currentPanelSizeX = -1.0
    this.currentPanelSizeY = -1.0
    this.currentLayerOffset = 0      
end

--更新设置
function CommonBombBox.InitPreference(preference)
    if preference == nil then
        preference = {
            FontSize = this.baseFontSize,
            Font = "Default",
            PanelSizeX = this.basePanelSizeX,
            PanelSizeY = this.basePanelSizeY,
            PanelPosX = this.basePanelPosX,
            PanelPosY = this.basePanelPosY,
            RelativeLayer = this.baseRelativeLayer,
        }
    else
        if preference.FontSize == 0 then
            preference.FontSize = this.baseFontSize
        end
        if preference.Font == nil or preference.Font == "" then
            preference.Font = "Default"
        end
        if preference.PanelSizeX < 0 then
            preference.PanelSizeX = this.basePanelSizeX
        end
        if preference.PanelSizeY < 0 then
            preference.PanelSizeY = this.basePanelSizeY
        end
        if preference.PanelPosX < 0 then
            preference.PanelPosX = this.basePanelPosX
        end
        if preference.PanelPosY < 0 then
            preference.PanelPosY = this.basePanelPosY
        end
    end
    return preference
end

--自定义配置方法
function CommonBombBox.Init(leftLabel, rightLabel, content, leftCallback, rightCallback, buttonNum, preference)
    if buttonNum == 0 then
        this.buttonLeft.gameObject:SetActive(false);
        this.buttonRight.gameObject:SetActive(false);
    elseif  buttonNum == 1 then
        this.buttonLeft.transform.localPosition = Vector3(0, this.buttonLeft.transform.localPosition.y);
        this.buttonLeft.gameObject:SetActive(true);
        this.buttonRight.gameObject:SetActive(false);
    else
        buttonNum = 2
        this.buttonLeft.transform.localPosition = Vector3(this.buttonLeftX, this.buttonLeft.transform.localPosition.y);
        this.buttonRight.transform.localPosition = Vector3(this.buttonRightX, this.buttonRight.transform.localPosition.y);
        this.buttonLeft.gameObject:SetActive(true);
        this.buttonRight.gameObject:SetActive(true);
    end
    
    if leftLabel ~= nil then
        this.buttonLeftLabel.text = leftLabel
    end
    if rightLabel ~= nil then
        this.buttonRightLabel.text = rightLabel
    end
    if content ~= nil then
        this.message.text = content
    end
    
    this.buttonLeftCallBack = leftCallback  
    this.buttonRightCallBack = rightCallback
    
    CoroutineManager.StartCoroutine(CommonBombBox.ApplyPreference, preference, buttonNum);
end

--根据config配置设置属性
function CommonBombBox.ApplyPreference(preference, buttonNum)
     preference = this.InitPreference(preference);
     this.updateFontSize(preference.FontSize)
     yield(CoroutineManager.StartCoroutine(this.updateFont, preference.Font))
     this.updatePanelSize(preference.PanelSizeX, preference.PanelSizeY, buttonNum)
     this.updatePanelPos(preference.PanelPosX, preference.PanelPosY)
     this.updateRelativeLayer(preference.RelativeLayer)
     this.gameObject:SetActive(true)
end

--更新字号
function CommonBombBox.updateFontSize(FontSize)
    if FontSize == nil or FontSize == 0 or FontSize == this.currentFontSize then
        return
    end
    this.currentFontSize = FontSize
    this.message.fontSize = FontSize 
    this.buttonLeftLabel.fontSize = FontSize
    this.buttonRightLabel.fontSize = FontSize
end

--更新字体
function CommonBombBox.updateFont(toFontStr)
    if toFontStr == nil or this.currentFontStr == toFontStr then
        return
    end
    this.currentFontStr = toFontStr
    
    --如果是非默认动态字体，才加载
    UnityClassUtils.LogUtils.Debug("CommonBombBox执行一次更改字体操作执行一次更改字体操作")
	local ttfPath = "Assets/Res/Font/" .. toFontStr .. ".ttf"
	local wait = ResourceMgr:LoadResource(BundleMgr.GetBundlePath(ttfPath), typeof(UnityEngine.Font), false)
	yield(wait)
	local currentFont = wait.Resource
	this.message.trueTypeFont = currentFont
    this.buttonLeftLabel.trueTypeFont = currentFont
    this.buttonRightLabel.trueTypeFont = currentFont
end

--更新面板大小
function CommonBombBox.updatePanelSize(x, y, buttonNum)
    if x < 0 or y < 0 or (x == this.currentPanelSizeX and y == currentPanelSizeY) then
        return
    end
    this.currentPanelSizeX = x
    this.currentPanelSizeY = y
    this.bgSprite.transform.localScale = Vector3(x * 1.0 / this.basePanelSizeX, y * 1.0 / this.basePanelSizeY, 1);
    
    --调整按钮位置：“X和Y基准边距 = 当前X和Y边距”
    if buttonNum == 2 then
         local tmpPos = this.buttonLeft.transform.localPosition
         local newPosX = this.baseButtonXOffset - this.bgSprite.width * this.bgSprite.transform.localScale.x * 0.5
         local newPosY = this.baseButtonYOffset - this.bgSprite.height * this.bgSprite.transform.localScale.y * 0.5
         this.buttonLeft.transform.localPosition = Vector3(newPosX, newPosY, tmpPos.z)
         
         tmpPos = this.buttonRight.transform.localPosition;
         newPosX = this.baseButtonXOffset - this.bgSprite.width * this.bgSprite.transform.localScale.x * 0.5
         newPosY = this.baseButtonYOffset - this.bgSprite.height * this.bgSprite.transform.localScale.y * 0.5
         this.buttonRight.transform.localPosition = Vector3(-newPosX, newPosY, tmpPos.z);   
    elseif buttonNum == 1 then
         local tmpPos = this.buttonLeft.transform.localPosition
         local newPosY = this.baseButtonYOffset - this.bgSprite.height * this.bgSprite.transform.localScale.y * 0.5
         this.buttonLeft.transform.localPosition = Vector3(tmpPos.x, newPosY, tmpPos.z)
    end
end

--更新面面板位置
function CommonBombBox.updatePanelPos(x,y)
    if x < 0 or y < 0 or (x == this.currentPanelPosX and y == currentPanelPosY) then
        return
    end
    this.currentPanelPosX = x
    this.currentPanelPosY = y
    this.gameObject.transform.localPosition = Vector3(x - 0.5 * this.ScreenActiveWidth, y - 0.5 * this.ScreenActiveHeight, 0);
end

--更新层级
function CommonBombBox.updateRelativeLayer(offset)
    if this.currentLayerOffset == offset then
        this.currentLayerOffset = offset
    end
    this.gameObject:GetComponent(typeof(UIPanel)).depth = this.baseRelativeLayer + offset
end
     
function CommonBombBox.Initialize()
    this.Hide()
end

function CommonBombBox.Hide()
    this.gameObject:SetActive(false)
end

function CommonBombBox.OnClose(msg)
    this.buttonLeftCallBack = nil
    this.buttonRightCallBack = nil
    this.Hide()
end
       
function CommonBombBox.OnShow(msg)
    this.gameObject:SetActive(true)
end

function CommonBombBox.OnDestroy()
    LuaUIMgr.commonBombBox = nil
end

function CommonBombBox.Handler(msg)
    if msg.eventId == EventConstants.BC_MESSAGE_COMMONMESSAGE_LEFTBUTTON_CLICK then
        local close = true
        if this.buttonLeftCallBack ~= nil then
            if type(this.buttonLeftCallBack) == "userdata" then
                close = this.buttonLeftCallBack:DynamicInvoke()
            elseif type(this.buttonLeftCallBack) == "function" then
                close = this.buttonLeftCallBack()
            end
        end
        -- if close == true then
            this.Hide()
        -- end
    elseif msg.eventId == EventConstants.BC_MESSAGE_COMMONMESSAGE_RIGHTBUTTON_CLICK then
        local close = true
        if this.buttonRightCallBack ~= nil then
            if type(this.buttonRightCallBack) == "userdata" then
                close = this.buttonRightCallBack:DynamicInvoke()
            elseif type(this.buttonRightCallBack) == "function" then
                close = this.buttonRightCallBack()
            end
        end
        -- if close == true then
            this.Hide()
        -- end
    end
end

return CommonBombBox

