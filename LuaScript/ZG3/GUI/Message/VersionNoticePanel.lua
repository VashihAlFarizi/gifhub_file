local UIUtils = require("ZG3/Utils/UIUtils")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local MessageManager = require("ZG3/Manager/MessageManager")
local VersionNoticePanel = 
{
}
local M = VersionNoticePanel
local this = VersionNoticePanel

function M.Awake(go)
    this.obj = go
    this.TitleLabel = UIUtils.FindChildComponent(go, "UpdateBG/UpdateMessageLabel", UILabel)
    
    this.ElementTemplate = UIUtils.FindChildGo(go, "MessageLabelTemplate")
    this.ElementParent = UIUtils.FindChildComponent(go, "UpdateBG/LabelPanel/table", UITable)

    this.OneObj = UIUtils.FindChildGo(go, "MessageBG/OneObj")
    this.OneButtonLabel = UIUtils.FindChildComponent(go, "MessageBG/OneObj/OkButtonBG/OkLabel", UILabel)
    this.TowObj = UIUtils.FindChildGo(go, "MessageBG/TwoObj")

    this.versionState = nil
    this.luaComp = this.obj:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_MESSAGE_UPDATE_CONFIRM, this.OnConfirmButtonClick)
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_MESSAGE_UPDATE_CANCEL, this.OnCancelBUttonClick)
    PanelMsgManager.RegisterButtonHandler(this.luaComp, EventConstants.BC_MESSAGE_MESSAGE_UPDATE_FACEBOOK_CLICK, this.FaceBookClick)
end

function M.Initialize()

end

-- 单次使用，偷个懒喽
-- nil是最新版本
-- false是不强更
-- true是强更

-- 单次使用，偷个懒喽
-- 单次使用，偷个懒喽
-- 单次使用，偷个懒喽
--策划开心就好的全部改掉了
--Body[1] == 是否是GM公告， true == GM公告， false == 更新公告
--Body[2] == GameDataMgr.Instance.appVersion， 1 == 不需要强更，但是可以更新 2 == 需要强更， 剩下的 == 最新版本
--Body[3] == 仅在[1] == true的时候生效， 为GM公告标题
--Body[4] == 仅在[1] == true的时候生效， 为GM公告内容
function M.OnShow(msg)
    this.isGMMessage = msg.Body[1]
    if not this.OneObj.activeSelf then
        this.OneObj:SetActive(true)
    end
    if this.TowObj.activeSelf then
        this.TowObj:SetActive(false)
    end
    this.OneButtonLabel.text = UnityClassUtils.LanguageString.GetLang("1000161")
    if msg.Body[1] then
        if msg.Body[2] == 1 then
            this.OneObj:SetActive(false)
            this.TowObj:SetActive(true)
        elseif msg.Body[2] == 2 then
            this.versionState = msg.Body[2]
        end
        this.TitleLabel.text = msg.Body[3]
        this.CreateMessageLine(msg.Body[4])
    else
        this.TitleLabel.text = UnityClassUtils.LanguageString.GetLang(UnityClassUtils.GameConfig.AnnounceUpdateTitle, UnityClassUtils.GameDataMgr.appVersion)
        local tempLocalizationIDs = UnityClassUtils.StrSplit(UnityClassUtils.GameConfig.AnnounceContent, ";")
        for i = 1, #tempLocalizationIDs do
            this.CreateMessageLine(UnityClassUtils.LanguageString.GetLang(tempLocalizationIDs[i]))
        end
    end
    this.ElementParent:Reposition()

    --这些是，需要更新的版本额外给的说明
    -- if nil ~= msg.Body and type(msg.Body) == "boolean" then
    --     this.versionState = msg.Body
    --     --不想写方法了，抄一遍
    --     local obj = NGUITools.AddChild(this.ElementParent.gameObject, this.ElementTemplate)
    --     if not obj.activeSelf then
    --         obj:SetActive(true)
    --     end
    --     local label = obj:GetComponent(typeof(UILabel))
    --     if not msg.Body then
    --         this.OneObj:SetActive(false)
    --         this.TowObj:SetActive(true)
    --         label.text = UnityClassUtils.LanguageString.GetLang("1000412")
    --     else
    --         this.OneButtonLabel.text = UnityClassUtils.LanguageString.GetLang("1000414")
    --         label.text = UnityClassUtils.LanguageString.GetLang("1000413")
    --     end
    --     local labelWidth = label.width
    --     local labelHeight = label.height
    --     local bc = obj:GetComponent(typeof(UnityEngine.BoxCollider))
    --     bc.center = Vector3.New(labelWidth / 2, -labelHeight / 2, 0)
    --     bc.size = Vector3.New(labelWidth, labelHeight + this.ElementParent.padding.y * 2, 0)
    -- end
end

function M.Start()

end


function M.Update()

end

function M.OnDestroy()

end

function M.OnConfirmButtonClick()
    -- print(tostring(this.versionState))
    
    if UnityClassUtils.GameDataMgr.Instance:CheckHasEnteredNewerVersion() == true then
        PanelManager.Close(PanelId.UPDATE_MESSAGE)
        return
    end

    if this.versionState == nil then
        -- UnityClassUtils.ZG3Main.Instance.isAppUpdateFlag = 0
        -- UnityClassUtils.ZG3Main.Instance.canEnterGame = true
        -- PanelManager.Close(PanelId.UPDATE_MESSAGE)
        this.OnCancelBUttonClick()
    else
        this.OnUpdateButtonClick()
    end
end

function M.OnUpdateButtonClick()
    if nil ~= UnityClassUtils.GameDataMgr.Instance.DownloadURL then
        UnityClassUtils.Application.OpenURL(UnityClassUtils.GameDataMgr.Instance.DownloadURL)
    else
        UnityClassUtils.Application.OpenURL("https://play.google.com/store/apps/details?id=com.starring.zgirls2")
    end
end

function M.OnCancelBUttonClick()
    if UnityClassUtils.GameDataMgr.Instance:CheckHasEnteredNewerVersion() == true then
        PanelManager.Close(PanelId.UPDATE_MESSAGE)
        return
    end
    
    if this.isGMMessage then
        UnityClassUtils.ZG3Main.Instance.isGMMessageFlag = false
    else
        UnityClassUtils.ZG3Main.Instance.canEnterGame = true
        UnityClassUtils.ZG3Main.Instance.isAppUpdateFlag = 0
    end
    PanelManager.Close(PanelId.UPDATE_MESSAGE)
end

function M.CreateMessageLine(content)
    local obj = NGUITools.AddChild(this.ElementParent.gameObject, this.ElementTemplate)
    if not obj.activeSelf then
        obj:SetActive(true)
    end
    local label = obj:GetComponent(typeof(UILabel))
    label.text = content
    local labelWidth = label.width
    local labelHeight = label.height
    local bc = obj:GetComponent(typeof(UnityEngine.BoxCollider))
    bc.center = Vector3.New(labelWidth / 2, -labelHeight / 2, 0)
    bc.size = Vector3.New(labelWidth, labelHeight + this.ElementParent.padding.y * 2, 0)
end

function M.FaceBookClick()
    UnityClassUtils.Application.OpenURL("https://www.facebook.com/Zgirls-II-Last-One-123777631654196/")
end

return VersionNoticePanel