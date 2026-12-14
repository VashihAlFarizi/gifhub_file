local GameDataMgr = ZG3.Engine.GameDataMgr
local GameConfig = LTConfig.GameConfig
local BaseUnitUtils = LTClient.Utils.BaseUnitUtils

local PickItem = {}
PickItem.__index = function(t,k)
	local var = rawget(PickItem, k)
	return var
end

function PickItem.New(droppedItem, targetPosition, go)	
	local v = {}		
	setmetatable(v, PickItem)
    v:Ctor(droppedItem, targetPosition, go)
	return v
end

local _new = PickItem.New

PickItem.__call = function(t, droppedItem, targetPosition, go)
	return _new(droppedItem, targetPosition, go)
end

function PickItem:Ctor(droppedItem, targetPosition, go)
    self.droppedItem = droppedItem
    self.targetPosition = targetPosition
    self.go = go
end

function PickItem:OnDestroy()
    if self.pickCoroutine then
        coroutine.stop(self.pickCoroutine)
        self.pickCoroutine = nil
    end
end

function PickItem:OnUpdate()
    if GameDataMgr.Instance.myPlayerUnit == nil or not GameDataMgr.Instance.myPlayerUnit.CanUseRes or self.isClickPick then return end
     
    if self.timeout > 0 then
        self.timeout = self.timeout - Time.deltaTime
    elseif GameDataMgr.Instance.myPlayerUnit.State.BaseMove:IsMove() then
        local distance = self.go.transform.position - GameDataMgr.Instance.myPlayerUnit.LocalPosition
        if distance.sqrMagnitude < self.sqrRange then
            timeout = 5.0
            if self.pickupNow then
                self:DelayPick()
            else
                local delay = GameConfig.LootOnFloorMinTime + math.random()*(GameConfig.LootOnFloorMaxTime - GameConfig.LootOnFloorMinTime)
                self.pickCoroutine = coroutine.start(function(time)
                    coroutine.wait(time)
                    self:DelayPick()
                end, delay)
            end
        end
    end
end

function PickItem:OnMouseDown()
    if not self.isClickPick then return end
    if BaseUnitUtils.GetXZDistance(self.targetPosition, GameDataMgr.Instance.myPlayerUnit.LocalPosition) <= GameConfig.MaxPickLootDistance then
        self.DelayPick()
    end
end

function PickItem:DelayPick()
    if self.droppedItem then
        self.droppedItem:BeginAskPick()
    end
end

setmetatable(PickItem, PickItem)
return PickItem