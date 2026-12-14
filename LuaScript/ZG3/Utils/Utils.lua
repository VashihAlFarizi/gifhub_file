local LogUtils = LTClient.Utils.LogUtils
local LuaUtils = ZG3.Utils.LuaUtils
local RaidType = LT.Game.RaidType
local RaidConfig = LTConfig.RaidConfig
local GameDataMgr = ZG3.Engine.GameDataMgr

local Utils = {
	atlases = {},
}

function Utils.Init()
	--Utils.atlases = Resources.FindObjectsOfTypeAll(typeof(UIAtlas))
end

-- C# Array转为luaTable
function Utils.CSArray2LuaTable(arr)
	local ret = {}
	for i=1,arr.Length do
		table.insert(ret, arr[i-1])
	end
	return ret
end

function Utils.ShallowCopy(orig)
    local orig_type = type(orig)
    local copy
    if orig_type == 'table' then
        copy = {}
        for orig_key, orig_value in pairs(orig) do
            copy[orig_key] = orig_value
        end
    else -- number, string, boolean, etc
        copy = orig
    end
    return copy
end

--会log lua堆栈信息
function Utils.Debug(...)
	if not LuaUtils.IsOnPhone() then
		local args = {...}
		table.insert(args, '\n')
		table.insert(args, debug.traceback())
		LogUtils.Debug(unpack(args))
		--LogUtils.Debug(..., '\n', debug.traceback())
	else
		LogUtils.Debug(...)
	end
end

function Utils.Warn(...)
	local args = {...}
	table.insert(args, '\n')
	table.insert(args, debug.traceback())
	LogUtils.Warn(unpack(args))
end

function Utils.Error(...)
	local args = {...}
	table.insert(args, '\n')
	table.insert(args, debug.traceback())
	LogUtils.Error(unpack(args))
end

function Utils.GetTableCount(t)
	local c = 0
	for _ in pairs(t) do
		c = c + 1
	end
	return c
end

-- 兼容number uint64 int64转string
function Utils.Number2String(num)
	return tostring(num)
end

function Utils.LogDuration(str)
    -- local now = UnityEngine.Time.unscaledTime
    -- if Utils.lastTime then
    --     local during = now - Utils.lastTime
    --     UnityEngine.Debug.Log('lua duration '..str..' '..during)
    -- end
    -- Utils.lastTime = now
end

function Utils.CheckInBattleRaid(raidType, raidId)
	return raidType ~= RaidType.PvpPrepare and raidType ~= RaidType.Town and raidId ~= RaidConfig.LingRaid and raidId ~= RaidConfig.xinshoustart
end

function Utils.CheckInHomeRaid(raidId)
	return (raidId == RaidConfig.Home)
end

function Utils.CheckInWorldRaid(raidId)
	return (raidId == RaidConfig.World)
end

function Utils.SetSprite(sprite, atlasName, spriteName)
    local atlas = Utils.atlases[atlasName]
    if atlas then
        sprite.atlas = atlas
    else
        -- print('SetSprite error: not found atlas', atlasName)
    end
    sprite.spriteName = spriteName
end

-- 四舍五入取整
function Utils.Round(num)
    local a,b = math.modf(num)
    if b >= 0.5 then
        return a+1
    else 
        return a
    end
end

return Utils
