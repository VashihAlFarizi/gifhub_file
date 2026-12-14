local MessageManager = require("ZG3/Manager/MessageManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local LuaComponent = ZG3.Lua.LuaComponent
local Utils = require("ZG3/Utils/Utils")
local LogUtils = LTClient.Utils.LogUtils

local M = {}
local this = M
--增加按钮
local function AddHandler(luaComp, eventidParam, funcParam, isBtnParam)
    if getmetatable(luaComp) ~= getmetatable(LuaComponent) then
        Utils.Error("RegisterHandler luaComp type error")
        return
    end
    if this[luaComp] == nil then
        this[luaComp] = {}
    end
    table.insert(this[luaComp], {eventid = eventidParam,func = funcParam,isBtn = isBtnParam})
    if isBtnParam then--如果是按钮，添加按钮消息监听
        MessageManager.AddButtonMessageListener(eventidParam, funcParam)
    else    --如果不是按钮，添加消息监听
        MessageManager.AddMessageListener(eventidParam, funcParam)
    end
end

local function ClearHandlers(luaComp)
    if this[luaComp] ~= nil then
        for i,v in pairs(this[luaComp]) do
            if v.isBtn then
                MessageManager.RemoveButtonMessageListener(v.eventid, v.func)
            else    
                MessageManager.RemoveMessageListener(v.eventid, v.func)
            end
        end
        this[luaComp] = nil
    end
end

function M.RegisterHandlers(go, handles)
    local luaComp = go:GetComponent(typeof(LuaComponent))
    if luaComp == nil then
        LogUtils.Error('RegisterHandlers No LuaComponent On Go')
        return
    end
    for key, value in pairs(handles) do
        AddHandler(luaComp, key, value, false)
    end
end

function M.RegisterButtonHandlers(go, handles)
    local luaComp = go:GetComponent(typeof(LuaComponent))
    if luaComp == nil then
        LogUtils.Error('RegisterButtonHandlers No LuaComponent On Go')
        return
    end
    for key, value in pairs(handles) do
        AddHandler(luaComp, key, value, true)
    end
end

function M.RegisterHandler(luaComp, eventid, func)
    AddHandler(luaComp, eventid, func, false)
end

function M.RegisterButtonHandler(luaComp, eventid, func)--注册button按钮
    AddHandler(luaComp, eventid, func, true)
end

function M.OnPanelDestroy(msg)
    ClearHandlers(msg.Body)
end

function M.Init()
    MessageManager.AddMessageListener(EventConstants.ON_LUACOMPONENT_DESTROY, M.OnPanelDestroy)
end

M.Init()

return M