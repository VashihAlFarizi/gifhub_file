local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local AreaType = ZG3.UXTool.AreaType
local EffectMgr = ZG3.Engine.EffectMgr
local TagConstants = LTClient.Constants.TagConstants
local Gizmos = UnityEngine.Gizmos
local ColliderSource = LTClient.ColliderSlot.ColliderSource
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")

local EffectConfig = LTConfig.EffectConfig
BattleOwnerAreaEvent = {

}

local this = BattleOwnerAreaEvent

function BattleOwnerAreaEvent.Awake(sceneEvent)
	LogUtils.Debug("BattleOwnerAreaEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).BattleOwnerAreaEvent
end

function BattleOwnerAreaEvent.Start()
	LogUtils.Debug("BattleOwnerAreaEvent Start")
	--print(this.table.effectPosition.x)
	this.table.effect = EffectMgr.Instance:PlayEffects(EffectConfig.ObjectLocked, Vector3.New(this.table.effectPosition.x, this.table.effectPosition.y, this.table.effectPosition.z))
end

function BattleOwnerAreaEvent.OnTriggerEnter(sceneEvent, other)
	if this.table.Type == AreaType.BattleOwnerArea then
		if other.tag == TagConstants.PLAYER then
			local go = other.transform
			local name = go:GetComponent(typeof(ColliderSource))
			if nil ~= name and nil ~= name.info and nil ~= name.info.pid then
				local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(name.info.pid)
				if nil ~= unit and unit.IsMe then
					unit.State:EnterOwnerArea(this.table.sceneRoomId)
				end
			end
		end
	end
end

function BattleOwnerAreaEvent.OnTriggerStay(sceneEvent, other)
	if this.table.Type == AreaType.BattleOwnerArea then
		if other.tag == TagConstants.PLAYER then
			local go = other.transform
			local name = go:GetComponent(typeof(ColliderSource))
			if nil ~= name and nil ~= name.info and nil ~= name.info.pid then
				local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(name.info.pid)
				if nil ~= unit and unit.IsMe and not unit.State.IsInOwnerArea then
					unit.State:EnterOwnerArea(this.table.sceneRoomId)
				end
			end
		end
	end
end

function BattleOwnerAreaEvent.OnTriggerExit(sceneEvent, other)
	if this.table.Type == AreaType.BattleOwnerArea then
		if other.tag == TagConstants.PLAYER then
			local go = other.transform
			local name = go:GetComponent(typeof(ColliderSource))
			if nil ~= name and nil ~= name.info and nil ~= name.info.pid then
				local unit = LuaDataMgr.gameDataMgr:GetPlayerUnit(name.info.pid)
				if nil ~= unit and unit.IsMe then
					unit.State:LeaveOwnerArea(this.table.sceneRoomId)
				end
			end
		end
	end
end

function BattleOwnerAreaEvent.OnDrawGizmos(sceneEvent)
	-- if nil == string.find(sceneEvent.name, "-BattleOwnerAreaEvent") then
	-- 	sceneEvent.name.."-BattleOwnerAreaEvent"
	-- end
	-- if nil ~= sceneEvent.transform.parent then
	-- 	Gizmos.matrix = sceneEvent.transform.localToWorldMatrix
	-- 	Gizmos.color = Color.New(0.5, 0.9, 1.0, 0.15)
	-- 	local collider = sceneEvent.transform:GetComponent(SphereCollider)
	-- 	if nil == collider then
	-- 		Gizmos.DrawCube (Vector3.New(0, 0, 0), Vector3.New(1, 1, 1))
	-- 	else 
	-- 		Gizmos.DrawSphere (Vector3.New(0, 0, 0), collider.radius)
	-- 	end
	-- end
end

function BattleOwnerAreaEvent.OnDrawGizmosSelected(sceneEvent)
	-- if nil ~= sceneEventtransform.parent then
	-- 	Gizmos.matrix = sceneEventtransform.localToWorldMatrix
	-- 	Gizmos.color = Color.New(0.5, 0.9, 1.0, 0.75)
	-- 	local collider = sceneEventtransform:GetComponent(SphereCollider)
	-- 	if nil == collider then
	-- 		Gizmos.DrawCube (Vector3.New(0, 0, 0), Vector3.New(1, 1, 1))
	-- 	else 
	-- 		Gizmos.DrawSphere (Vector3.New(0, 0, 0), collider.radius)
	-- 	end
	-- end
end

function BattleOwnerAreaEvent.GetEffect(sceneEvent)
	return this.table.effect
end

function BattleOwnerAreaEvent.GetEffectPosition(sceneEvent)
	return Vector3.New(this.table.effectPosition.x,this.table.effectPosition.y,this.table.effectPosition.z)
end
function BattleOwnerAreaEvent.SetEffect(sceneEvent,effect)
	this.table.effect = effect
end
return BattleOwnerAreaEvent