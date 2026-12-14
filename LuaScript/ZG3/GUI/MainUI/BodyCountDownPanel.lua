local UIUtils = require("ZG3/Utils/UIUtils")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local TimeUtils = ZG3.Utils.TimeUtils

local BodyCountDownPanel =
{
    
}
local M = BodyCountDownPanel
local this = BodyCountDownPanel

function M.Awake(go)
    this.CountDownLabel = UIUtils.FindChildComponent(go, "CountDownBG/Label", UILabel)

    this.raidId = LuaDataMgr.gameDataMgr.CurrentRaidId
    this.pickBodyData = UnityClassUtils.PickBodyMgr.Instance:GetPickBodyDataByRaidId(this.raidId)
    if this.pickBodyData == nil then
        return
    end

    this.UpdateCountDownLabel()

    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PICK_BODY_COUNT_DOWN, this.OnPickBodyDataTick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_PICK_BODY_DELETE, this.OnPickBodyDataDelete)
end

function M.OnShow(msg)
    -- 不走这
end

function M.UpdateCountDownLabel()
    if this.pickBodyData == nil then
        return
    end

    local currentTime = UnityClassUtils.GameDataMgr.Instance:GetClientSeconds()
    this.CountDownLabel.text = TimeUtils.GetTimeDesc(this.pickBodyData.endTime - currentTime)
end

function M.OnPickBodyDataTick(msg)
    if msg == nil or msg.Body == nil or tonumber(msg.Body) ~= tonumber(this.raidId) then
        return
    end

    this.UpdateCountDownLabel()
end

function M.OnPickBodyDataDelete(msg)
    if msg == nil or msg.Body == nil or tonumber(msg.Body) ~= tonumber(this.raidId) then
        return
    end

    PanelManager.Close(PanelId.PICK_BODY_COUNT_DOWN_PANEL, nil)
end

return BodyCountDownPanel
