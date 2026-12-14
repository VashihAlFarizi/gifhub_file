
local Message = ZG3.Manager.Message
local ButtonMessage = ZG3.Manager.ButtonMessage
local LuaUtils = ZG3.Utils.LuaUtils

local MessageManager = 
{ 
    msgHandlers = {},--消息监听的字典
    btnHandlers = {},--按钮消息监听的字典
}
local M = MessageManager
local this = M
-- lua端维护一个<事件名,事件handler列表>的map
--注册按钮
local function RegisterHandler(eventId, handler, handlersDic)
    local link = handlersDic[eventId]
    if link == nil then
        link = list:new()
        handlersDic[eventId] = link
    end
    link:push(handler)
end

local function UnRegisterHandler(eventId, handler, handlersDic)
    local link = handlersDic[eventId]
    if link ~= nil then
        link:erase(handler)
        if link.length == 0 then
            handlersDic[eventId] = nil
        end
    end
end

function M.AddMessageListener(eventId, handler)--添加消息监听
    RegisterHandler(eventId, handler, this.msgHandlers)
end

function M.RemoveMessageListener(eventId, handler)
    UnRegisterHandler(eventId, handler, this.msgHandlers)
end

function M.AddButtonMessageListener(eventId, handler)--添加按钮消息监听
    -- print('lua AddButtonMessageListener', eventId, handler, this.btnHandlers)
    RegisterHandler(eventId, handler, this.btnHandlers)
end

function M.RemoveButtonMessageListener(eventId, handler)
    UnRegisterHandler(eventId, handler, this.btnHandlers)
end

function M.SendMessage(eventId, param)
    if eventId == 0 then
        return
    end

    local link = this.msgHandlers[eventId]
    if link ~= nil then
        local msg
        for i, v in ilist(link) do
            --C#端的事件handler
            if type(v) == "userdata" then
                -- print('jp lua SendMessage userdata')
                if (v ~= nil) then
                    msg = Message.New(eventId, param)
                    v:DynamicInvoke(msg)
                end
            --lua端的事件handler
            elseif type(v) == "function" then
                -- print('jp lua SendMessage function')
                msg = {eventId = eventId,Body = param}
                v(msg)
            end
        end
    end
end

function M.SendButtonMessage(eventId, param)
    if eventId == 0 then
        return
    end
    local link = this.btnHandlers[eventId]
    if link ~= nil then
        local msg
        for i, v in ilist(link) do
            if type(v) == "userdata" then
                -- print('jp lua SendButtonMessage userdata')
                msg = ButtonMessage.New(param, eventId)
                v:DynamicInvoke(msg)
            elseif type(v) == "function" then
                -- print('jp lua SendButtonMessage function')
                msg = {eventId = eventId,target = param}
                v(msg)
            end
        end
    end
end

return MessageManager