local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local AnimationCurve = UnityEngine.AnimationCurve
local Keyframe = UnityEngine.Keyframe
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")

GyroEvent = {

}

local this = GyroEvent

function GyroEvent.Awake(sceneEvent)
	LogUtils.Debug("GyroEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).GyroEvent
	local distanceSensitivityCurveData = this.table.distanceSensitivityCurve
	this.distanceSensitivityCurve = AnimationCurve.New()
	for i = 1, table.getn(distanceSensitivityCurveData) do
		local data = distanceSensitivityCurveData[i]
		LogUtils.Debug(data)
		LogUtils.Debug(data.x)
		local distanceSensitivityCurveFrame = Keyframe.New(tonumber(data.x), tonumber(data.y), tonumber(data.z), tonumber(data.w))
		AnimationCurve.AddKey(this.distanceSensitivityCurve, distanceSensitivityCurveFrame)
	end

	local distanceSensitivityCurveOppositeData = this.table.distanceSensitivityCurveOpposite
	this.distanceSensitivityCurveOpposite = AnimationCurve.New()
	for i = 1, table.getn(distanceSensitivityCurveOppositeData) do
		local data = distanceSensitivityCurveOppositeData[i]
		local distanceSensitivityCurveOppositeFrame = Keyframe.New(tonumber(data.x), tonumber(data.y), tonumber(data.z), tonumber(data.w))
		AnimationCurve.AddKey(this.distanceSensitivityCurveOpposite, distanceSensitivityCurveOppositeFrame)
	end
end

function GyroEvent.DoTrigger(sceneEvent, pid, fromClient)
	if this.table.DelayTime > 0 then
		sceneEvent:Invoke("ActiveGyro", this.table.DelayTime)
	else
		this.ActiveGyro(sceneEvent)
	end
end

function GyroEvent.ActiveGyro(sceneEvent)
	if this.table.isGyroActive then
		LuaDataMgr.gameDataMgr.cameraManager.gyroEulerLimitMin = Vector2.New(this.table.minimumY, -this.table.maximumX)
		LuaDataMgr.gameDataMgr.cameraManager.gyroEulerLimitMax = Vector2.New(this.table.maximumY, -this.table.minimumX)
		LuaDataMgr.gameDataMgr.cameraManager.gyroEulerScale = Vector2.New(this.table.sensitivityY, this.table.sensitivityX)
		LuaDataMgr.gameDataMgr.cameraManager.gyroMoveSpeedCurve = this.distanceSensitivityCurve
		LuaDataMgr.gameDataMgr.cameraManager.gyroMoveSpeedCurveOpposite = this.distanceSensitivityCurveOpposite
		LuaDataMgr.gameDataMgr.cameraManager:ActiveGyro()
	else
		LuaDataMgr.gameDataMgr.cameraManager:UnActiveGyro()
	end
end

function GyroEvent.Update(sceneEvent)
	if this.table.refresh then
		this.table.refresh = false
		this.ActiveGyro(sceneEvent)
	end
end

return GyroEvent