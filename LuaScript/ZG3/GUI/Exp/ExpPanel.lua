local LuaComponent = ZG3.Lua.LuaComponent
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local LevelExpConfig = LTConfig.LevelExpConfig
local EventConstants = require("ZG3/Constants/EventConstants")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")

local M =
{
    
}

local this = M

function M.Awake(go)
    this.exp = go.transform:Find("Exp"):GetComponent(typeof(UISprite))
    this.label = go.transform:Find("Label"):GetComponent(typeof(UILabel))

    local luaComp = go:GetComponent(typeof(LuaComponent))
--    PanelMsgManager.RegisterHandler(luaComp,EventConstants.PLAYER_EXP_CHANGE, this.OnPlayerExpChange)
    M.OnPlayerExpChange()
end

function M.OnPlayerExpChange(msg)
    local playerInfo = LuaDataMgr.gameDataMgr.myPlayerInfo
    local expValue = playerInfo.InfoMinor.Exp
    local levelValue = playerInfo.InfoLogin.Level

    local MaxExp = LevelExpConfig.GetConfig(levelValue).NextLevelExp
    -- 没考虑int64中高位的情况（实际上用不到高位,exp没这么大）
    this.exp.fillAmount = int64.tonum2(expValue) / int64.tonum2(MaxExp)
    this.label.text = string.format("Exp %s/%s", tostring(expValue), tostring(MaxExp))
end

return M