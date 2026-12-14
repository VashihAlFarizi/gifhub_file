local GameDataMgr = ZG3.Engine.GameDataMgr
local GameConfig = LTConfig.GameConfig
local BaseUnitUtils = LTClient.Utils.BaseUnitUtils
local Object = UnityEngine.Object

local DropOnFloor = {}
DropOnFloor.__index = function(t,k)
	local var = rawget(DropOnFloor, k)
	return var
end

function DropOnFloor.New(startPos, endPos, maxH, t, round, go)	
	local v = {}		
	setmetatable(v, DropOnFloor)
    v:Ctor(startPos, endPos, maxH, t, round, go)
	return v
end

local _new = DropOnFloor.New

DropOnFloor.__call = function(tb, startPos, endPos, maxH, t, round, go)
	return _new(startPos, endPos, maxH, t, round, go)
end

function DropOnFloor:Ctor(startPos, endPos, maxH, t, round, go)
    if t == 0 then t = 0.6 end
    self.startPos = startPos
    self.endPos = endPos
    self.go = go
    go.transform.position = startPos
    local heightOffset = endPos.y - startPos.y;
    if maxH < heightOffset then maxH = heightOffset end
    -- 根据1/2 *a * t2 + vo * t = l推导以下公式
    --float t = (float)(Math.Sqrt(heightOffset * 2 / a + v0 * v0 / a / a) + 0.5f * v0 / a );
    local speed = Vector3.New(0,0,0)
    speed.x = (endPos.x - startPos.x) / t
    speed.z = (endPos.z - startPos.z) / t
    speed.y = math.sqrt(4 * (maxH - heightOffset) * maxH / t / t) + 2 * maxH / t
    self.a = -0.5 * speed.y * speed.y / maxH
    self.speed = speed
    self.isBegin = true
    self.quaternionRecord = go.transform.localRotation
    --绕X轴旋转
    if round ~= 0 then 
        iTween.RotateAdd(go, iTween.Hash("x", 360 * round, "time", t, "easetype", iTween.EaseType.linear))
    end
end

function DropOnFloor:OnUpdate()
    if not self.isBegin then return end
    local transform = self.go.transform
    local pos = Vector3.New(transform.position.x, transform.position.y, transform.position.z)
    pos.y = pos.y + (self.speed.y * Time.deltaTime + 0.5 * self.a * Time.deltaTime * Time.deltaTime)
    pos.x = pos.x + self.speed.x * Time.deltaTime
    pos.z = pos.z + self.speed.z * Time.deltaTime
    self.speed.y = self.speed.y + self.a * Time.deltaTime
    if pos.y <= self.endPos.y then
        pos = self.endPos
        transform.position = pos
        transform.localRotation = self.quaternionRecord
        iTween.Stop(self.go)
        Object.Destroy(self.luaComponent)
        return
    end
    transform.position = pos
end

setmetatable(DropOnFloor, DropOnFloor)
return DropOnFloor