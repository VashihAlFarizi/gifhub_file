local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local Utils = require("ZG3/Utils/Utils")
local coMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local dropManager = require('ZG3/Manager/DropManager')
-- local cardUnitManager = require('ZG3/Manager/CardUnitManager')
-- local LingMgr = require("ZG3/GUI/Ling/LingMgr")
local LuaBaseUnit = require('ZG3/LuaBaseUnit')

local M = 
{
	
}
LuaClient = M

-- LuaDataMgr.Init不能放在自己的文件中，因为LuaDataManager可能被load或require多次，每次都会执行初始化方法
LuaDataMgr.Init()
Utils.Init()
-- LingMgr.LocalInit()

function M.PlayerInfoChange(id, info)
    LuaDataMgr.PlayerInfoChange(id, info)
end

-- When switch scene
function M.ClearGameData(raidId)
    LuaDataMgr.ClearGameData(raidId)
end

--When Log Out
function M.LogOut()
    LuaDataMgr.LogOut()
end

function M.EnterClientScene()
    LuaDataMgr.EnterClientScene()
end

function M.RefreshDelegates()
	LuaDataMgr.RefreshDelegates()
end

-- update
function M.OnUpdate()
    coMgr.OnUpdate()
    dropManager.OnUpdate()
    -- cardUnitManager.OnUpdate()
    LuaDataMgr.UnitOnUpdate()
end