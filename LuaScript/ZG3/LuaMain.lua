--在开始时调用
local M = {}
LuaMain = M

require("ZG3/LuaClient")

local panelEntries = require("ZG3/GUI/Engine/PanelEntry")
panelEntries.InitPanelEntries()



require("ZG3/GUI/Message/DisplayMessageMgr")

return LuaClient


