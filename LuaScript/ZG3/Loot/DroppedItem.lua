local ItemType = LT.Game.ItemType
local LingConfig = LTConfig.LingConfig
local GeneralItemConfig = LTConfig.GeneralItemConfig
local RuneConfig = LTConfig.RuneConfig
local GameConfig = LTConfig.GameConfig
local ItemDropConfig = LTConfig.ItemDropConfig
local EffectConfig = LTConfig.EffectConfig
local GameDataMgr = ZG3.Engine.GameDataMgr
local PlayerRouteManager = ZG3.Manager.PlayerRouteManager
local LuaComponent = ZG3.Lua.LuaComponent
local PickItem = require('ZG3/Loot/PickItem')
local DropOnFloor = require('ZG3/Loot/DropOnFloor')
local CoroutineManager = require("ZG3/Engine/Coroutine/CoroutineManager")
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local BaseUnitUtils = LTClient.Utils.BaseUnitUtils
local EffectMgr = ZG3.Engine.EffectMgr
-- local ClientToGameSceneDelegate = require("ZG3/Service/AutoGen/ClientToGameSceneDelegate")
local GameObject = UnityEngine.GameObject
local ResourceMgr = ZG3.Engine.ResourceMgr
local LuaDataMgr = require('ZG3/Manager/LuaDataManager')
local yield = coroutine.yield
local DisplayMessageMgr = require('ZG3/GUI/Message/DisplayMessageMgr')
local MessageConfig = LTConfig.MessageConfig
local DropItemType = LT.Game.DropItemType

local DroppedItem = {}

DroppedItem.__index = function(t,k)
	local var = rawget(DroppedItem, k)
	return var
end

function DroppedItem.New(loot, whoDrop, playEffect, cache, go)	
	local v = {}		
	setmetatable(v, DroppedItem)
    v:Ctor(loot, whoDrop, playEffect, cache, go)
	return v
end

local _new = DroppedItem.New

DroppedItem.__call = function(t, loot, whoDrop, playEffect, cache, go)
	return _new(loot, whoDrop, playEffect, cache, go)
end

function DroppedItem:Ctor(loot, whoDrop, playEffect, cache, go)
	self.loot = loot
    self.go = go
    if loot then
        self.TemplateId = loot.ItemTemplateId
    else
        self.TemplateId = 0
    end
    if loot then
        self.Id = loot.Id
    else
        self.Id = 0
    end
    if loot.Type == ItemType.Ling then
        self.itemCfg = LingConfig.GetConfig(loot.ItemTemplateId)
    else
        self.itemCfg = GeneralItemConfig.GetConfig(loot.ItemTemplateId)
        self.isRune = self.itemCfg.SubType == 16
    end
    local whoDropPos
    local unit = GameDataMgr.Instance:GetPlayerUnit(whoDrop)
    if unit then
        whoDropPos = Vector3.New(unit.LocalPosition.x, unit.LocalPosition.y, unit.LocalPosition.z) 
    else
        whoDropPos = Vector3.New(loot.Position.X, loot.Position.Y, loot.Position.Z)
    end
    if self.isRune then
        if not cache then
            self.loadCoroutine = CoroutineManager.StartCoroutine(self.LoadModel, self, whoDropPos, playEffect)
        else
            self.itemObj = cache
            self:PrepareToDrop(whoDropPos, playEffect)
        end
    else
        --不再强制需要模型
        self.itemObj = GameObject.New()
        self:PrepareToDrop(whoDropPos, playEffect)
    end
end

function DroppedItem:LoadModel(whoDropPos, playEffect)
    local cfg = RuneConfig.GetConfig(self.itemCfg.Id)
    if cfg then
        local resPath = string.gsub(LuaDataMgr.dropManager.LOOT_BUNDLE_PATH_FORMATTER, '{0}', cfg.LootModel)
        local load = ResourceMgr.Instance:Load(resPath, typeof(GameObject), false, 0)
        yield(load)
        if self then
            self.itemObj = UnityEngine.Object.Instantiate(load.Resource)
            self:PrepareToDrop(whoDropPos, playEffect)
        end
    end
end

function DroppedItem:PrepareToDrop(whoDropPos, playEffect)
    self.isDestroyed = false

    --起始点与目的地
    local targetPosition = Vector3.New(self.loot.Position.X, self.loot.Position.Y, self.loot.Position.Z)
    targetPosition.y = PlayerRouteManager.GetLandPos(targetPosition).y
    local startPt = whoDropPos

    --神符拾取方式：走近自动拾取和点击拾取，其它物品为统一过x秒后拾取
    if self.isClient or self.isRune then
        local cfg = RuneConfig.GetConfig(self.TemplateId)
        local pickRange = GameConfig.EquipmentLootRange
        local pickUpNow = false
        if cfg then
            pickRange = cfg.PickUseRange
            pickUpNow = cfg.PickupNow
        end
        self:SetPickComponent(pickRange, targetPosition, pickUpNow)
    end
    if self.itemObj then
        self.itemObj.transform.parent = self.go.transform
        self.itemObj:SetActive(true)
        self.itemObj.transform.localPosition = Vector3.zero
    end
    self:PlayDrop(startPt, targetPosition, playEffect)
    --一些脚本是playdrop里面加的 所以在这后面加到LOD管理
    --LODMgr.Instance.AddLootData(this)
end

function DroppedItem:SetPickComponent(pickuseRange, targetPos, pickupNow)
    local pick = PickItem.New(self, targetPos, self.itemObj)
    pick.luaComponent = LuaComponent.AddLuaComponent(self.itemObj, 'ZG3/Loot/PickItem', pick)
    self.pickCom = pick
    if pickuseRange > 0 then
        pick.timeout = GameConfig.DropItemDelayTime
        pick.pickupNow = pickupNow
        pick.sqrRange = pickuseRange * pickuseRange
    else
        pick.isClickPick = true
    end
end

function DroppedItem:PlayDrop(dropStartPos, targetPos, playEffect)
    --print('PlayDrop', dropStartPos.x, dropStartPos.z, targetPos.x, targetPos.z)
    if self.isRune then
        local cfg = RuneConfig.GetConfig(self.TemplateId)
        --设定掉落物UI
        if cfg and cfg.DropNameSize ~= 0 then
            self.dropUI = LuaUIMgr.dropPanel.CreateDropUI(self:GetItemName(), self.loot.ItemCount, self.itemObj.transform, self)
        end
    else
        self.dropUI = LuaUIMgr.dropPanel.CreateDropUI(self:GetItemName(), self.loot.ItemCount, self.itemObj.transform, self)
        --开始掉落计时，一段时间后未拾取则自动拾取
        self.autoPickCoroutine = coroutine.start(function ( time )
            coroutine.wait(time)
            self:PickProcess()
        end, ItemDropConfig.AutoPickTime)
    end
    local stayEffectId = self:GetItemStayEffect()
    --播放掉落动画
    if playEffect then
        --计算掉落时间和高度
        local h = GameConfig.DropItemEffectHeight
        local d = math.abs(BaseUnitUtils.GetXZDistance(dropStartPos, targetPos))
        local t = math.max(d / GameConfig.DropItemEffectSpeed, GameConfig.DropItemDefaultTime)
        if self:GetItemFallEffect() ~= 0 then
            self.itemObj.transform.position = targetPos
            self.fallEffectCoroutine = coroutine.start(function ( time )
                self.itemObj:SetActive(false)
                EffectMgr.Instance:PlayParabolaMoveEffects(self:GetItemFallEffect(), dropStartPos, t, 0, targetPos, h)
                coroutine.wait(time)
                if self.itemObj then
                    self.itemObj:SetActive(true)
                end
            end, t)
        else
            --手动计算抛落位置
            self.dropOnFloor = DropOnFloor.New(dropStartPos, targetPos, h, t, GameConfig.DropItemRotation, self.itemObj)
            local component = LuaComponent.AddLuaComponent(self.itemObj, 'ZG3/Loot/DropOnFloor', self.dropOnFloor)
            self.dropOnFloor.luaComponent = component
        end
        if stayEffectId > 0 then 
            self.stayEffectCoroutine = coroutine.start(function ( time )
                coroutine.wait(time)
                EffectMgr.Instance:PlayEffects(stayEffectId, self.itemObj.transform.position, self.itemObj.transform)
            end, t)
        end
        EffectMgr.Instance:ClearOrPlayParticle(self.itemObj, true, false)
    else
        self.itemObj.transform.position = targetPos
        if stayEffectId > 0 then
            EffectMgr.Instance:PlayEffects(stayEffectId, self.itemObj.transform.position, self.itemObj.transform)
        end
    end
end

function DroppedItem:PickProcess()
    local subType = self:GetItemSubType()
    if subType ~= 0 then
        -- 公共掉落和在配置中不自动拾取的物品都不会触发拾取，而是等待自动消失
        local pick = LuaDataMgr.dropManager.AutoPickTypes[subType]
        if (pick == nil or pick) and not self:IsPublic() then
            self:BeginAskPick()
            return
        end
    end
    local time = ItemDropConfig.ItemDisappearkTime - ItemDropConfig.AutoPickTime
    if self:IsPublic() then
        time = ItemDropConfig.ToAllItemDisappearkTime - ItemDropConfig.AutoPickTime
    end
    -- 不触发自动拾取的直接消失
    self.removeLootCoroutine = coroutine.start(function(time)
        coroutine.wait(time)
        LuaDataMgr.dropManager.RemoveLoot(self.loot.Id, 0)
    end, time)
end

function DroppedItem:Hide()
    -- print('DroppedItem:Hide')
    if self.itemObj then self.itemObj:SetActive(false) end
    if self.dropUI then self.dropUI:SetActive(false) end
    self.IsHide = true
end

function DroppedItem:AskPickLoot()
    local lootIds = {}
    if not self then return end--C#直接调用MoveToLoot时，走到可拾取范围内该物品可能已经消失，此时直接返回
    lootIds[1] = self.loot.Id
    -- print('AskPickLoot send', tostring(lootIds[1]))
    -- ClientToGameSceneDelegate:AskPickLoot(lootIds)
end

function DroppedItem:BeginAskPick()
    if self.isRecover then
        -- ClientToGameSceneDelegate:AskConsumeRune(self.loot.Id)
        return
    end

    if self.isClient then
        self:PlayPick(GameDataMgr.Instance.myId)
    else
        --如果是自己的掉落或公共掉落，则向服务器发起拾取，否则直接删掉
        -- print('BeginAskPick', tostring(self.loot.OwnerId), tostring(GameDataMgr.Instance.myId))
        if self.loot.OwnerId == GameDataMgr.Instance.myId then
            self:AskPickLoot()
        elseif self:IsPublic() then
            local destination = Vector3.New(self.loot.Position.X, self.loot.Position.Y, self.loot.Position.Z)
            local distance = Vector3.Distance(GameDataMgr.Instance.myPlayerUnit.LocalPosition, destination)
            if distance > ItemDropConfig.ToAllItemPickDistance then
                PlayerRouteManager.Instance:MoveToLoot(destination, ItemDropConfig.ToAllItemPickDistance, self)
            else
                self:AskPickLoot()
            end
        else
            -- 掉落物不属于自己
            DisplayMessageMgr.ShowMessage(MessageConfig.NoPickOthersItem)
            -- pid传0则不会播放拾取效果，而是直接消失
            LuaDataMgr.dropManager.RemoveLoot(self.loot.Id, 0)
        end
    end
    self:RemovePickAndLootCoroutines()
end

function DroppedItem:RemovePickAndLootCoroutines()
    if self.autoPickCoroutine then
        coroutine.stop(self.autoPickCoroutine)
        self.autoPickCoroutine = nil
    end
    if self.removeLootCoroutine then
        coroutine.stop(self.removeLootCoroutine)
        self.removeLootCoroutine = nil
    end
end

-- 删除一些特效等过程中相关的corouitnes，删除item时调用
function DroppedItem:RemoveOtherCoroutines()
    if self.loadCoroutine then
        CoroutineManager.CancelCoroutine(self.loadCoroutine)
        self.loadCoroutine = nil
    end
    if self.fallEffectCoroutine then
        coroutine.stop(self.fallEffectCoroutine)
        self.fallEffectCoroutine = nil
    end
    if self.stayEffectCoroutine then
        coroutine.stop(self.stayEffectCoroutine)
        self.stayEffectCoroutine = nil
    end
    if self.collectCoroutine then
        coroutine.stop(self.collectCoroutine)
        self.collectCoroutine = nil
    end
    if self.collectEffectCoroutine then
        coroutine.stop(self.collectEffectCoroutine)
        self.collectEffectCoroutine = nil
    end
end

function DroppedItem:PlayPick(playerId)
    if self.isRecover then
        if playerId == 0 then
            LuaDataMgr.dropManager.RemoveAndCacheDroppedItem(self)
            return
        end
        local unit = GameDataMgr.Instance:GetPlayerUnit(playerId)
        if unit and self.itemObj then
            local d = math.abs(BaseUnitUtils.GetXZDistance(self.itemObj.transform.position, unit.LocalPosition))
            local t = d / GameConfig.CollectItemEffectSpeed
            self.collectCoroutine = coroutine.start(function(t)
                local templateId = self.loot.ItemTemplateId
                local cfg = GeneralItemConfig.GetConfig(templateId)
                if self.dropUI then
                    self.dropUI:SetActive(false)
                end
                if cfg then
                    local upbody = unit.ModelSlot.upbody
                    if unit.IsRideOn and unit.MountUnit.CanUseRes then
                        upbody = unit.MountUnit.ModelSlot.upbody
                    end
                    EffectMgr.Instance:PlayUnitBindEffects(unit.ClientData.Pid, cfg.CollectFlyEffect, upbody, self.itemObj.transform.position, t, 0, 3, 0, -1)
                end
                self.itemObj:SetActive(false)
                coroutine.wait(t)

                if unit and not unit.IsDestroy and not self.isDestroyed then
                    if cfg then
                        local hitEffect = cfg.CollectHitEffect
                        if hitEffect ~= 0 then
                            EffectMgr.Instance:PlayEffectsForUnit(unit, hitEffect, unit.ModelSlot.upbody.position, false, 0, 0)
                        end
                    end
                    if unit == GameDataMgr.Instance.myPlayerUnit then
                        LuaDataMgr.dropManager.RemoveAndCacheDroppedItem(self)
                    end
                else
                    LuaDataMgr.dropManager.RemoveAndCacheDroppedItem(self)
                end
            end, t)
        end
        return
    end

    local unit = GameDataMgr.Instance:GetPlayerUnit(playerId)
    if unit then
        local d = math.abs(BaseUnitUtils.GetXZDistance(self.itemObj.transform.position, unit.LocalPosition))
        local t = d / GameConfig.CollectItemEffectSpeed
        self.collectEffectCoroutine = coroutine.start(function(t)
            if self.dropUI then self.dropUI:SetActive(false) end

            local hitEffect = EffectConfig.LootHitEffect
            local collectHitEffect = self:GetItemCollectHitEffect()
            if collectHitEffect > 0 then hitEffect = collectHitEffect end
            local collectFlyEffect = self:GetItemCollectFlyEffect()
            local effectid = EffectConfig.LootFlyEffect
            if collectFlyEffect > 0 then effectid = collectFlyEffect end
            local upbody = unit.ModelSlot.upbody
            if unit.IsRideOn and unit.MountUnit.CanUseRes then
                upbody = unit.MountUnit.ModelSlot.upbody
            end
            EffectMgr.Instance:PlayUnitBindEffects(unit.ClientData.Pid, effectid, upbody, self.itemObj.transform.position, t, 0, 3, 0, -1)
            self.itemObj.gameObject:SetActive(false)

            --播放击中特效
            if hitEffect > 0 then
                coroutine.wait(t)
                if unit and not unit.IsDestroy and not self.isDestroyed then
                    EffectMgr.Instance:PlayEffectsForUnit(unit, hitEffect, unit.ModelSlot.upbody.position, false, 0, 0)
                end
                LuaDataMgr.dropManager.RemoveAndCacheDroppedItem(self)
            else
                LuaDataMgr.dropManager.RemoveAndCacheDroppedItem(self)
            end
        end, t)
    end
end

function DroppedItem:DestroySelf()
    if self.isDestroyed then return end
    if self.pickCom then UnityEngine.Object.Destroy(self.pickCom.luaComponent) end
    if self.dropOnFloor then UnityEngine.Object.Destroy(self.dropOnFloor.luaComponent) end
    if self.dropUI then LuaUIMgr.dropPanel.RemoveUI(self.dropUI) end
    if self.effect then EffectMgr.Instance:StopEffectAndSetCache(effect) end
    self:RemovePickAndLootCoroutines()
    self:RemoveOtherCoroutines()

    UnityEngine.Object.Destroy(self.go)
    self.isDestroyed = true
end

function DroppedItem:OnUpdate()
    if self.pickCom then self.pickCom:OnUpdate() end
    if self.dropOnFloor then self.dropOnFloor:OnUpdate() end
end


function DroppedItem:IsPublic()
    if self.loot then
        return self.loot.DropItemType == DropItemType.Public
    else
        return false
    end
end

function DroppedItem:GetItemName()
    if self.itemCfg then
        return self.itemCfg.Name
    else
        return ''
    end
end

function DroppedItem:GetItemSubType()
    if self.itemCfg then
        return self.itemCfg.SubType
    else
        return 0
    end
end

function DroppedItem:GetItemStayEffect()
    if self.itemCfg then
        return self.itemCfg.StayEffect
    else
        return 0
    end
end

function DroppedItem:GetItemFallEffect()
    if self.itemCfg then
        return self.itemCfg.FallEffect
    else
        return 0
    end
end

function DroppedItem:GetItemCollectHitEffect()
    if self.itemCfg then
        return self.itemCfg.CollectHitEffect
    else
        return 0
    end
end

function DroppedItem:GetItemCollectFlyEffect()
    if self.itemCfg then
        return self.itemCfg.CollectFlyEffect
    else
        return 0
    end
end

setmetatable(DroppedItem, DroppedItem)
return DroppedItem