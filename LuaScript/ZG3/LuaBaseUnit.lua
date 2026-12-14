--
-- BaseUnit对应的lua端数据对象
--
local EventConstants = require("ZG3/Constants/EventConstants")
local MessageManager = require("ZG3/Manager/MessageManager")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")

local EnemyConfig = LTConfig.EnemyConfig
local EntityType = LT.Game.EntityType


local LuaBaseUnit = 
{
	Pid = 0,
	runelist = {},
	needCheckRune = false
}

LuaBaseUnit.__index = function(t, key)
	return rawget(LuaBaseUnit, key)
end

function LuaBaseUnit.New(pid)
    local table = {
		Pid = pid
	}
    setmetatable(table, LuaBaseUnit)
	LuaDataMgr.AddUnit(pid,table)
    return table
end

function LuaBaseUnit.Remove(unit)
    LuaDataMgr.RemoveUnit(unit.Pid)
end

function LuaBaseUnit:Init()
	-- local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(self.Pid)
	-- if unit.ClientData.Type == EntityType.Enemy and unit.ClientData.SubType == EnemyConfig.ProtectTree then
	-- 	print(unit,self.Pid,"11111111111111111111111")
    -- 	MessageManager.AddMessageListener(EventConstants.RUNE_ADD, function (msg) self:OnAdd(msg) end)
    -- 	MessageManager.AddMessageListener(EventConstants.RUNE_REMOVE, function (msg) self:OnRemove(msg) end)
	-- end
end

function LuaBaseUnit:OnUpdate()
    --print("OnUpdate"..self.Pid)
	-- for i,v in pairs(self.runelist) do
	-- 	print(v.Id,v.ItemTemplateId)
    -- end
end

function LuaBaseUnit:OnAdd(msg)
	if self.needCheckRune == true then
		local lootItem = msg.Body
		self.runelist[lootItem.Id] = lootItem
	end
    
	--print('OnAdd',lootItem)
end 
function LuaBaseUnit:OnRemove(msg)
	self.runelist[Pid] = nil
	--print('OnRemove',lootItem)
end 



return LuaBaseUnit

