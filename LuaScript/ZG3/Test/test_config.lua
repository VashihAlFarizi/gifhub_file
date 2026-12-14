local LogUtils = LTClient.Utils.LogUtils

local function test0()
	local cfg = LTConfig.DialogConfig.GetConfig(48000193)
	print(cfg.Message)

	local cfg = LTConfig.DialogConfig.GetConfig(48000193)
	print(cfg.Message)
end


local function test1()
	local n = 100000
	local D0 = LT.ConfigGen.RaidConfig
	local D1 = LTConfig.RaidConfig
	local t0 = os.clock()
	for i = 0, n do
		local cfg = D1.GetConfig(23150012)
	end
	local t1 = os.clock()

	for i = 0, n do
		local cfg = D0.GetConfig(23150012)
	end
	local t2 = os.clock()

	print(t1-t0)
	print(t2-t1)
end

local function test2()
	local c = LTConfig.CreationConfig.GetConfig(56000063)
	print(c.DelayEffectSector[1])
	print(c.DelayEffectSector[2])
	print(#c.DelayEffectSector)
end

local function test3()
	print('test3')
	print(LTConfig.RaidConfig.Load)
	print(LTConfig.RaidConfig.GetCount())
	print(LTConfig.RaidConfig.LoadAt(1).Id)
	for i = 0, LTConfig.RaidConfig.GetCount() - 1 do
		local cfg = LTConfig.RaidConfig.LoadAt(i)
		print(cfg.Id, cfg.Name)
	end

	for i = 0, LTConfig.TestCaseEnglishNameConfig.GetCount() - 1 do
		print(LTConfig.TestCaseEnglishNameConfig.LoadAt(i).AaaAction)
	end
end

local function test4()
	print('test4')
	-- local clientToLoginDelegate = require("ZG3/Service/ClientToLoginDelegate")
	-- clientToLoginDelegate:RequestCreateRole("name", 11000004, 0, 0)
end

local function test5( ... )
	function pairsByKeys(t)      
	    local a = {}      
	    for n in pairs(t) do 
	    	print('foreach pairs ' , n)         
	        a[#a+1] = n      
	    end      

	    table.sort(a)      
	    local i = 0      
	    return function()          
	    	i = i + 1          
	    	return a[i], t[a[i]]      
    	end  
    end

    local t = {}
    t[1] = 1
    t[2] = 2
    t[5] = 3

    for k,v in pairsByKeys(t) do
    	print('foreach pairS ' , k)
    	print('foreach pairS ' , v)
    end
end

local function test6()
	--LogUtils.Error("test6")

	-- local clientToLoginDelegate = require("ZG3/Service/AutoGen/ClientToLoginDelegate")
	local UXCoroutine = require("ZG3/Service/UXCoroutine")

	-- print(clientToLoginDelegate)
	local t = {}

	-- clientToLoginDelegate:RequestTest("name", 11000004, t, {}).Callback = function (err0, r0)
	-- 	print("callback1")
	-- 	print(err0, r0)

	-- 	clientToLoginDelegate:RequestTest("name", 11000004, t, {}).Callback = function (err1, r1)
	-- 		print("callback2")
	-- 		print(err0, r0, err1, r1)
	-- 	end
	-- end

	-- UXCoroutine.Fork(function()
	-- 	print("begin")
	-- 	local err0, r0 = clientToLoginDelegate:RequestTest("name", 11000004, t, {}):Yield()
	-- 	print("resume1 ", err0, r0)
	-- 	local err1, r1 = clientToLoginDelegate:RequestTest("name", 11000004, t, {}):Yield()
	-- 	print("resume2 ", err1, r1)
	-- end)
end

local function test7()
	return 1,2,3,4
end

local function test8( ... )
	local arg = {...}
	local function test9(a,b,c,d)
		LogUtils.Error("test9 ", a, b, c, d)
	end

	test9(unpack(arg))
end

local function test9( ... )
	print('test9')
end

local function test10()
	local t = {1,2,3,4}

	for k,v in pairs(t) do
		if k == 1 then
			t[2] = nil
		end

		print(k,v)
	end
end

local function test11()
	-- body

	local t = {}

	t[11] = 100

	print(110001)
	print(110001/10000)
	print(t[math.floor(110001/10000)])
end

--test11()
--test10()
test6()

--test9()
--test0()
--test1()
--test2()
--test3()
--test8(test7())
--ZG3.GUI.Dialog.DialogScript.TestULong('18446744073709551615')
