-- local index = RaidConfig.GetIndex(RaidConfig.BattleTest);
-- if index >= 0 then
-- 	local cfgData = RaidConfig.GetConfig(index);
-- 	print(cfgData.Id)
-- end
	
-- local cfg = RaidConfig.GetConfig(RaidConfig.BattleTest)
-- print(cfg.Id)
	
-- ArenaWaitRevivePanel.CountDown(5)
-- local ResourceMgr = luanet.import_type("ZG3.Engine.ResourceMgr");
-- ResourceMgr.Instance:ClearCache();

-- local cfgData = RaidConfig.GetConfig(LuaDataMgr.raidId);
-- print(cfgData.Ok());

-- print(Time.realtimeSinceStartup)
-- local Resources = luanet.import_type("UnityEngine.Resources")
-- Resources.UnloadUnusedAssets()
-- print(Time.realtimeSinceStartup)

--[[
function TestRaidPanelDebug()
	LogUtils:Debug("For Debug");
end]]--

--[[
local TestCaseOtherSheetConfig = LTConfig.TestCaseOtherSheetConfig
print(TestCaseOtherSheetConfig.GetConfig(12500021).Drop1.a);
print(TestCaseOtherSheetConfig.GetConfig(12500021).Drop1.b);
print(TestCaseOtherSheetConfig.GetConfig(12500021).Drop2.Length);
print(TestCaseOtherSheetConfig.GetConfig(12500021).Drop2[1].a);
print(TestCaseOtherSheetConfig.GetConfig(12500021).Drop2[1].b);
print(TestCaseOtherSheetConfig.GetConfig(12500021).Drop2[2].a);
print(TestCaseOtherSheetConfig.GetConfig(12500021).Drop2[2].b);
]]--

require("../System/Timer")
local LogUtils = LTClient.Utils.LogUtils

local function test0( ... )
	local err = 1

	local function test9(a,b,c,d)
		LogUtils.Error("test9")
		--[[
		LogUtils.Error(a)
		LogUtils.Error(b)
		LogUtils.Error(c)
		LogUtils.Error(d)
		]]--
	end

	test9(err, ...)
end 

local function test1()
	return 2,nil,4
end 

--[[
local function test9( ... )
	print('test9')
	print('start', os.date())

	local t = Timer.New(function()
		print('end', os.date())
	end, 30)

	t:Start()
end
]]--

test0(test1())
--test9()
