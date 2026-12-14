local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local PanelId = require("ZG3/GUI/Engine/PanelId")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")

local M = {
    isCountDown = false,
    endTime = 0,
    countFrame = 10,
    maxCountDown = 0,
}

--ProtectCountDown = M
local this = M

function M.Awake(go)
    this.count = go.transform:Find("Count"):GetComponent(typeof(UILabel))
    this.go = go.transform:Find("Go").gameObject
    --this.cover = go.transform:Find("BlackCover").gameObject
    this.tweenersGo = this.go:GetComponents(typeof(UITweener))
end

function M.OnShow(msg)
    M.CountDownByEndTime(msg.data)
end

function M.Update()
    if this.isCountDown then
        this.countFrame = this.countFrame - 1
        if this.countFrame > 0 then
            return
        end
        this.countFrame = 10
        local time = this.endTime - LuaDataMgr.gameDataMgr:GetServerTime()
        if time <= 0 then
            this.ShowCountDown(false, true)
            for i = 0,this.tweenersGo.Length - 1 do
                this.tweenersGo[i].tweenFactor = 0
                this.tweenersGo[i]:Sample(0, false)
                this.tweenersGo[i]:PlayForward()
            end
            this.isCountDown = false
            LuaUtils.DelayCallBack(2,M.Stop)
        else
            local countNum = math.ceil(time)
            if countNum <= this.maxCountDown then
                this.ShowCountDown(true, false)
            end
            this.count.text = tostring(countNum)
        end
    end
end

function M.Stop(msg)
    LuaUtils.ClosePanel(PanelId.PROTECT_COUNT_DOWN,nil)
end

function M.CountDownByEndTime(data)
    this.endTime = data[0]
    local curtime = LuaDataMgr.gameDataMgr:GetServerTime()
    if curtime > this.endTime then
        M.Stop(nil)
        return 
    end
    
    this.maxCountDown = data[1]
    this.isCountDown = true
    this.countFrame = 0
    this.ShowCountDown(false, false)
end

function M.ShowCountDown(showNum, showGo)
    --this.cover:SetActive(showNum)
    this.go:SetActive(showGo)
    this.count.gameObject:SetActive(showNum)
end

return M