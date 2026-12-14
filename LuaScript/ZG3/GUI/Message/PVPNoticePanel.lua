local UIUtils = require("ZG3/Utils/UIUtils")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")

local PVPNoticePanel = {
    itemGoMap = {},
}

local M = PVPNoticePanel
local this = PVPNoticePanel

function M.Awake(go)
    this.go = go

    this.leftMaxCount = 5
    this.container = UIUtils.FindChildGo(go, "Container")
    this.containerGrid = UIUtils.FindChildComponent(go, "Container", UIGrid)
    this.noticeTemplate = UIUtils.FindChildGo(go, "NoticeBG")
    this.noticeTemplate:SetActive(false)

    LuaUIMgr.pvpNoticePanel = this
end

function M.OnDestroy()
    LuaUIMgr.pvpNoticePanel = nil
end

function M.AddPVPNotice(noticeStr)
    if #this.itemGoMap >= this.leftMaxCount then
        local removeItem = table.remove(this.itemGoMap, 1)
        UnityEngine.GameObject.DestroyImmediate(removeItem)
    end

    local template = NGUITools.AddChild(this.container, this.noticeTemplate)
    local noticeLabel = UIUtils.FindChildComponent(template, "Label", UILabel)
    noticeLabel.text = noticeStr
    template:SetActive(true)
    table.insert(this.itemGoMap, #this.itemGoMap + 1, template)

    this.containerGrid:Reposition()
end

return PVPNoticePanel