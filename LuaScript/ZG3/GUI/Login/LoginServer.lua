local LuaUtils = ZG3.Utils.LuaUtils
local JobConfig = LTConfig.JobConfig
local ImageConfig = LTConfig.ImageConfig
local LogUtils = LTClient.Utils.LogUtils
local Color = UnityEngine.Color

local LoginServer = 
{
    MAINTAIN_COLOR = Color.gray,
    NORMAL_COLOR = Color.New(61 / 255, 39 / 255, 0),

    BG_SELECTED_NAME = "XuanzefuwuqiLiebiao_Dikuang02",
    BG_UNSELECTED_NAME = "XuanzefuwuqiLiebiao_Dikuang",

    STATE_NORMAL = "ServerState_Normal",
    STATE_BUSY = "ServerState_Busy",
    STATE_HOT = "ServerState_Hot",
    STATE_MAINTAIN = "ServerState_Maintain",
}

setmetatable(LoginServer, LoginServer)

LoginServer.__index = function(t, key)
	local var = rawget(LoginServer, key)
	return var
end

function LoginServer.New(gameObject, name, loginIp, loginPort)
    local instance = {}
    setmetatable(instance, LoginServer)
    instance:Construct(gameObject, name, loginIp, loginPort)
    return instance
end

function LoginServer:Construct(gameObject, name, loginIp, loginPort)
    self.go = gameObject
    self.ip = loginIp
    self.port = loginPort

    self.nameLabel = gameObject.transform:Find("Label"):GetComponent(typeof(UILabel))
    self.stateSprite = gameObject.transform:Find("State"):GetComponent(typeof(UISprite))
    self.bgSprite = gameObject:GetComponent(typeof(UISprite))
    self.nameLabel.text = name
    -- if string.find(name, '*', 1, true) == 1 then
    --     self.isOutOfVersion = true
    --     self.nameLabel.color = LoginServer.MAINTAIN_COLOR
    --     self.stateSprite.spriteName = LoginServer.STATE_MAINTAIN
    -- else
        self.isOutOfVersion = false
        self.nameLabel.color = LoginServer.NORMAL_COLOR
        self.stateSprite.spriteName = LoginServer.STATE_NORMAL
    -- end

    self:Select(false)
end

function LoginServer:Select(isSelected)
    if isSelected then
        self.bgSprite.spriteName = LoginServer.BG_SELECTED_NAME
    else
        self.bgSprite.spriteName = LoginServer.BG_UNSELECTED_NAME
    end
end

return LoginServer


