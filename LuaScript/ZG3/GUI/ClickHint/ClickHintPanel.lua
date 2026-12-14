local easyTouchMgr = ZG3.GUI.EasyTouchMgr.GetInstance()
local GuiUtils = ZG3.Utils.GuiUtils
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local Screen = UnityEngine.Screen
local GameDataMgr = ZG3.Engine.GameDataMgr

local ClickHintPanel = 
{
    SHOW_TIP_RANGE = 400, --判断click的触发范围
}
local M = ClickHintPanel
local this = ClickHintPanel

function M.Awake(go)
    this.spriteGo = go.transform:Find("Sprite").gameObject

    --监听easytouch的消息
    EasyTouch.On_TouchUp = EasyTouch.On_TouchUp + M.OnMouseUp
    EasyTouch.On_UIElementTouchUp = EasyTouch.On_UIElementTouchUp + M.OnMouseUp
end

function M.OnDestroy()
    EasyTouch.On_TouchUp = EasyTouch.On_TouchUp - M.OnMouseUp
    EasyTouch.On_UIElementTouchUp = EasyTouch.On_UIElementTouchUp - M.OnMouseUp
end

function M.OnMouseUp(gesture)
    if GameDataMgr.Instance.devProfile.showClickHint and 
        --check click
        (gesture.position - gesture.startPosition).sqrMagnitude < this.SHOW_TIP_RANGE then
        this.spriteGo.transform.localPosition = gesture.position * (LuaUIMgr.uiRoot.activeHeight / Screen.height)
        GuiUtils.PlayTweensForward(this.spriteGo, true)
    end
end


return ClickHintPanel