local LuaComponent = ZG3.Lua.LuaComponent
local LogUtils = LTClient.Utils.LogUtils
local EventConstants = require("ZG3/Constants/EventConstants")
local LuaUtils = ZG3.Utils.LuaUtils
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")

local GlassMaskPanel = {

}
local this = GlassMaskPanel

function GlassMaskPanel.Awake(go)
    this.gameObject = go
    this.glassTextureObj = go.transform:Find("GlassTexture").gameObject
    this.effectRootTrans = go.transform:Find("EffectRoot")
    
    local luaComp = go:GetComponent(typeof(LuaComponent))
    PanelMsgManager.RegisterHandler(this.LuaComponent,EventConstants.BREAK_GLASS_MASK, this.OnBreakMask)
end

function GlassMaskPanel.OnShow(msg)
    this.glassTextureObj:SetActive(true)
end

function GlassMaskPanel.OnDestroy()
    GlassMaskPanel = nil
end

function GlassMaskPanel.OnBreakEffectDone()
    LogUtils.Debug("画壁破碎特效播放完了，后续面板触发加在这里")
end

function GlassMaskPanel.OnBreakMask(msg)
    -- hide mask texture
    this.glassTextureObj:SetActive(false)
    -- play break effect
    local effectData = LuaUtils.PlayEffectByTransfrom(LTConfig.GameConfig.GlassBrokenEffect, this.effectRootTrans.position, this.effectRootTrans)
    if effectData == nil then
        LogUtils.Error("Play effect GameConfig.GlassBrokenEffect failed, ID =", LTConfig.GameConfig.GlassBrokenEffect)
        return
    end
    LuaUtils.DelayCallBack(effectData.allTime, this.OnBreakEffectDone)
end

return GlassMaskPanel
