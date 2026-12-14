local DroppedItem = require('ZG3/Loot/DroppedItem')
local EventConstants = require("ZG3/Constants/EventConstants")
local ColorUtils = ZG3.Utils.ColorUtils
local ItemDropConfig = LTConfig.ItemDropConfig
local PlayerPrefs = UnityEngine.PlayerPrefs
local CoroutineManager = require("ZG3/Engine/Coroutine/CoroutineManager")
local RuneConfig = LTConfig.RuneConfig
local GameConfig = LTConfig.GameConfig
local LingConfig = LTConfig.LingConfig
local ItemDropDropSubTypeConfig = LTConfig.ItemDropDropSubTypeConfig
local GeneralItemConfig = LTConfig.GeneralItemConfig
local ResourceMgr = ZG3.Engine.ResourceMgr
local PreloadMgr = ZG3.Engine.PreloadMgr
local GameObject = UnityEngine.GameObject
local Object = UnityEngine.Object
local UXVector3 = LT.Game.UXVector3
local PlayerRouteManager = ZG3.Manager.PlayerRouteManager
local GameDataMgr = ZG3.Engine.GameDataMgr
local LootItem = LT.Game.LootItem
local LuaDataMgr = require('ZG3/Manager/LuaDataManager')
local LuaUIMgr = require('ZG3/GUI/Engine/LuaUIMgr')
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
-- local ClientToGameSceneDelegate = require("ZG3/Service/AutoGen/ClientToGameSceneDelegate")
local DisplayMessageMgr = require("ZG3/GUI/Message/DisplayMessageMgr")
local MessageManager = require("ZG3/Manager/MessageManager")
local MessageConfig = LTConfig.MessageConfig
local Utils = require("ZG3/Utils/Utils")
local yield = coroutine.yield
local DropItemType = LT.Game.DropItemType

local DropManager = {
    PICK_NAME = 'AutoPickTypes',
    MIN_DISTANCE = 1.8, --两个掉落物间的最小距离
    BASE_RANGE = 3.0, --基础的掉落物最大随机半径
    LOOT_BUNDLE_PATH_FORMATTER = 'Res/Prefab/Loot/{0}.prefab'
}

local this = DropManager

function DropManager.Init()
    if this.isInit then return end
    this.isInit = true
    this.InitPickTypes()
    this.modelCache = GameDataMgr.CreateLootModelCache(99)
    this.droppedMap = {}
    this.clientDropMap = {}
    this.rollList = list:new()
    this.clientDropId = 1
    -- 避免和DroppedItem相互包含
    LuaDataMgr.dropManager = this
end

function DropManager.InitPickTypes()
    this.AutoPickTypes = {}
    local setting = PlayerPrefs.GetString(this.PICK_NAME, "")
    for word in string.gmatch(setting, '([^;]+)') do
        local isKey = true
        local key
        for value in string.gmatch(word, '([^,]+)') do
            if isKey then
                key = tonumber(value)
                isKey = false
            else
                if value == '1' then
                    this.AutoPickTypes[key] = true
                else
                    this.AutoPickTypes[key] = false
                end
            end
        end
	end

    --读取配置项中需要配置的type，如果这个type没有，则默认设为true
    local count = ItemDropDropSubTypeConfig.count
    for i = 0, count - 1 do
        local cfg = ItemDropDropSubTypeConfig.LoadAt(i)
        if cfg.AutoPick and nil == this.AutoPickTypes[cfg.Id] then
            this.AutoPickTypes[cfg.Id] = true
        end
    end
end

function DropManager.Clear()
    this.modelCache:Clear()
    this.droppedMap = {}
    this.clientDropMap = {}
    this.rollList:clear()
end

function DropManager.LoadPreCache(templateId, num)
    CoroutineManager.StartCoroutine(DropManager.LoadModelForCache, templateId, num)
end

function DropManager.CheckLootLayer()
    -- 切场景后LootLayer会被删除，因此需要通过Find来判断该layer是否还存在
    if this.modelLayer == nil or GameObject.Find('LootLayer') == nil then
        this.modelLayer = GameObject.New('LootLayer')
    end
end

function DropManager.LoadModelForCache(templateId, num)
    local itemCfg = RuneConfig.GetConfig(templateId)
    if itemCfg then
        local resPath = string.gsub(this.LOOT_BUNDLE_PATH_FORMATTER, '{0}', cfg.LootModel)
        -- print('LoadModelForCache ', resPath)
        local load = ResourceMgr.Instance:Load(resPath, typeof(GameObject), false, 0)
        PreloadMgr.Instance:AddCache(templateId, resPath, load, false)
        yield(load)
        this.CheckLootLayer()
        for i=1,num do
            local model = Object.Instantiate(load.Resource)
            model.transform.parent = this.modelLayer.transform
            model:SetActive(false)
            this.modelCache:Add(itemCfg.LootModel, model, false)
        end
    end
end

function DropManager.AddLoot(loot, pid, playEffect)
    if playEffect == nil then playEffect = true end
    local idStr = Utils.Number2String(loot.Id)
    if this.droppedMap[idStr] ~= nil then return end
    this.CheckLootLayer()
    local cfg = GeneralItemConfig.GetConfig(loot.ItemTemplateId)
    if cfg == nil then cfg = LingConfig.GetConfig(loot.ItemTemplateId) end
    if cfg == nil then return end  --不再强制需要模型
    local name = cfg.Name..idStr
    
    local go = GameObject.New(name)
    go.transform.parent = this.modelLayer.transform
    local droppedItem
    local isRune = cfg.SubType == 16
    -- 符文是指定位置掉落
    if isRune then
        MessageManager.SendMessage(EventConstants.RUNE_ADD, loot)
        local cache = this.modelCache:Get(RuneConfig.GetConfig(loot.ItemTemplateId).LootModel)
        droppedItem = DroppedItem.New(loot, pid, playEffect, cache, go)
        droppedItem.isRecover = true
    else
        local randomFailed = false
        local bonusRange = 0 --随着随机次数而增大的距离，避免极端情况下无法随机出合适的位置
        local ppp = GameDataMgr.Instance.myPlayerUnit.LocalPosition
        --print('before loot', loot.Position.X, loot.Position.Y, loot.Position.Z, ppp.x, ppp.y, ppp.z)
        repeat
            local maxRange
            if loot.DropItemType == DropItemType.Public then
                maxRange = ItemDropConfig.ToAllItemDistance
            else
                maxRange = this.CalculateMaxRange(bonusRange)
            end
            loot.Position, randomFailed = this.GetRandomPositionNoOverlap(loot.Position, 0, maxRange, GameDataMgr.Instance.myPlayerUnit:GetNavTags())
            bonusRange = bonusRange+1
            if bonusRange > 10 then break end --如果随机的增加距离非常大，一样跳出，在初始位置掉落，避免卡死
        until not randomFailed
        droppedItem = DroppedItem.New(loot, pid, playEffect, nil, go)
        --print('add loot after random', droppedItem:GetItemName(), loot.Position.X, loot.Position.Y, loot.Position.Z)
    end
    if loot.IsHalf then
        local releaser = GameDataMgr.Instance:GetPlayerUnit(loot.ReleaserId)
        local name = releaser.ClientData.Name
        DisplayMessageMgr.ShowMessage(MessageConfig.ItemHalfwayDrop, nil, nil, name, droppedItem:GetItemName(), name)
    end
    this.AddOrReplace(loot.Id, droppedItem)
end

function DropManager.AddClientLoot(itemId, pid, dropFromPos, dropRangeAdd)
    if dropRangeAdd == nil then dropRangeAdd = 0 end
    this.CheckLootLayer()
    local cfg = GeneralItemConfig.GetConfig(itemId)
    if cfg == nil then return end  --不再强制需要模型
    local runeCfg = RuneConfig.GetConfig(itemId)
    local cache
    if runeCfg then
        cache = this.modelCache:Get(runeCfg.LootModel)
    end
    local loot = LootItem.New()
    loot.ItemTemplateId = itemId
    loot.ItemCount = 1
    local unit = GameDataMgr.Instance:GetPlayerUnit(pid)
    local unitPos
    if unit then unitPos = unit.Position else unitPos = GameDataMgr.Instance.myPlayerUnit.Position end
    if not (dropFromPos == Vector3.zero) then unitPos = UXVector3.New(dropFromPos.x, dropFromPos.y, dropFromPos.z) end
    loot.Position = this.GetRandomPositionNoDoor(unitPos, 1, 3 + dropRangeAdd, GameDataMgr.Instance.myPlayerUnit:GetNavTags());
    
    local name = cfg.Name..tostring(this.clientDropId)
    local go = GameObject.New(name)
    go.transform.parent = this.modelLayer.transform

    local droppedItem = DroppedItem.New(loot, pid, true, cache, go)
    droppedItem.isClient = true
    droppedItem.clientId = this.clientDropId
    if this.clientDropMap[this.clientDropId] then
        this.RemoveAndCacheDroppedItem(this.clientDropMap[this.clientDropId])
    end
    this.clientDropMap[this.clientDropId] = droppedItem
    this.clientDropId = this.clientDropId + 1
end

function DropManager.AddOrReplace(id, droppedItem)
    id = Utils.Number2String(id)
    if this.droppedMap[id] ~= nil then
        this.RemoveAndCacheDroppedItem(this.droppedMap[id]) --直接回收了
    end
    this.droppedMap[id] = droppedItem
end

function DropManager.RemoveAndCacheDroppedItem(item)
    local idStr = Utils.Number2String(item.loot.Id)
    if this.droppedMap[idStr] == nil and not item.isClient then return end
    local loot = item.loot
    local model = item.itemObj
    if item.isRune then
        MessageManager.SendMessage(EventConstants.RUNE_REMOVE, loot.ItemTemplateId)
        local cfg = RuneConfig.GetConfig(loot.ItemTemplateId)
        model.transform.parent = this.modelLayer.transform
        model:SetActive(false)
        if cfg then
            this.modelCache:Add(cfg.LootModel, model, false)
        else
            -- print('RemoveAndCacheDroppedItem error not found rune', loot.ItemTemplateId)
        end
    else
        -- 直接删除model
        if model then
            Object.Destroy(model)
        end
    end
    item:DestroySelf()
    if item.isClient then 
        this.clientDropMap[item.clientId] = nil
    else
        this.droppedMap[idStr] = nil 
    end 
end

-- 用于切换场景时删除所有item
function DropManager.RemoveAll()
    for k,v in pairs(this.droppedMap) do
        this.RemoveAndCacheDroppedItem(v)
    end
    for k,v in pairs(this.clientDropMap) do
        this.RemoveAndCacheDroppedItem(v)
    end
end

function DropManager.RemoveLoot(lootId, pid)
    local idStr = Utils.Number2String(lootId)
    local pidStr = Utils.Number2String(pid)
    if this.droppedMap[idStr] then
        MessageManager.SendMessage(EventConstants.RUNE_REMOVE, lootId)
        local item = this.droppedMap[idStr]
        if pidStr ~= '0' and not item.IsHide then
            item:PlayPick(pid)
        else --没有pid则直接删除
            this.RemoveAndCacheDroppedItem(item)
        end
    end
end

function DropManager.AddAndRemoveConsumeRune(lootId, consumableId)
    local idStr = Utils.Number2String(lootId)
    if this.droppedMap[idStr] then
        local oldItem = this.droppedMap[idStr]
        local position = oldItem.loot.Position
        this.RemoveAndCacheDroppedItem(oldItem)
        local item = LootItem.New()
        item.Id = lootId
        item.Position = position
        item.ItemTemplateId = consumableId
        item.ItemCount = 1
        this.AddLoot(item, 0, false)
    end
end

function DropManager.RemoveConsumeRune(lootId)
    local idStr = Utils.Number2String(lootId)
    if this.droppedMap[idStr] then
        this.RemoveAndCacheDroppedItem(this.droppedMap[idStr])
    end
end

function DropManager.CalculateMaxRange(bonusRange)
    local count = Utils.GetTableCount(this.droppedMap)
    return this.BASE_RANGE + 0.1 * count + bonusRange
end

function DropManager.GetRandomPositionNoOverlap(sourcePoint, minRadius, maxRadius, tags)
    -- 尝试找50次
    local randomFailed = true
    -- 计算时为了速度使用lua的Vector3
    local source = Vector3.New(sourcePoint.X, sourcePoint.Y, sourcePoint.Z)
    for i=1,50 do
        local angle = math.random()*math.pi*2
        local radiusreal = minRadius + math.random()*(maxRadius - minRadius)
        local target = source + Vector3.New(radiusreal * math.sin(angle), 0, radiusreal * math.cos(angle))
        --保证不重叠
        local hasOverlap = false
        for k,v in pairs(this.droppedMap) do
            local pos = Vector3.New(v.loot.Position.X, v.loot.Position.Y, v.loot.Position.Z)
            if Vector3.Distance(pos, target) < this.MIN_DISTANCE then
                hasOverlap = true
                break
            end
        end
        -- if not hasOverlap and PlayerRouteManager.Instance:IsWalkable(target.x, target.z, UX.NavTagManager.AllOpen) then
        --     randomFailed = false
        --     target = UXVector3.New(target.x, target.y, target.z)
        --     --print('GetRandomPositionNoOverlap true', target.X, target.Z)
        --     return target, randomFailed
        -- end
    end
    return sourcePoint, randomFailed
end

function DropManager.GetRandomPositionNoDoor(sourcePoint, minRadius, maxRadius, tags)
    -- 尝试找10次,计算时为了速度使用lua的Vector3
    local source = Vector3.New(sourcePoint.X, sourcePoint.Y, sourcePoint.Z)
    for i=1,10 do
        local angle = math.random()*math.pi*2
        local radiusreal = minRadius + math.random()*(maxRadius - minRadius)
        local target = source + Vector3.New(radiusreal * math.sin(angle), 0, radiusreal * math.cos(angle))
        -- if PlayerRouteManager.Instance:IsWalkable(target.x, target.z, UX.NavTagManager.AllOpen) then
        --     target = UXVector3.New(target.x, target.y, target.z)
        --     return target
        -- end
    end
    return sourcePoint
end

function DropManager.ForcePickingUpSceneDroppedItems(pid)
    for k,v in pairs(this.clientDropMap) do
        if v then
            v:PlayPick(pid)
        end
    end
end


function DropManager.GetLabelColorByQuality(quality)
    local colorStr = ItemDropConfig.ColorForQuality1
    if quality >= 1 and quality <= 6 then
        colorStr = ItemDropConfig['ColorForQuality'..tostring(quality)]
    end
    return ColorUtils.HexToColor(colorStr)
end

function DropManager.GetLabelColorStrByQuality(quality)
    local colorStr = ItemDropConfig.ColorForQuality1
    if quality >= 1 and quality <= 6 then
        colorStr = ItemDropConfig['ColorForQuality'..tostring(quality)]
    end
    return string.sub(colorStr, 1, 6) --删除最后两位alpha信息 
end

-- 开始一次roll点
function DropManager.AddLootRoll(lootId)
    local idStr = Utils.Number2String(lootId)
    local item = this.droppedMap[idStr]
    if not item then
        -- print('AddLootRoll error: no droppedItem nil, lootId', idStr)
        return
    end
    this.HideRollItem(item)
    this.rollList:push({lootId=lootId, lootName = item:GetItemName()})
    if not LuaUIMgr.rollPanel then
        local loot = this.rollList:shift()
        if loot then
            PanelManager.CheckShow(PanelId.ROLL, loot)
        end
    end
end
--隐藏已经触发roll点的掉落
function DropManager.HideRollItem(item)
    if not item then return end
    item:RemovePickAndLootCoroutines() --去除拾取和删除掉落的两个coroutine，由roll点的相关逻辑来控制
    item:Hide()
end

-- 玩家完成一次roll点
function DropManager.RollLoot(lootId, notRoll)
    if notRoll then
        -- ClientToGameSceneDelegate:AskPlayerGiveupRoll(lootId)
    else
        -- ClientToGameSceneDelegate:AskPlayerThrowRoll(lootId)
    end
    if this.rollList:head() then
        local loot = this.rollList:shift()
        if loot and LuaUIMgr.rollPanel then
            LuaUIMgr.rollPanel.AddRoll(loot.lootId, loot.lootName)
        end
    else
        PanelManager.Close(PanelId.ROLL, nil)
    end
end

function DropManager.SyncPlayerRollNum(pid, lootId, roll)
    local unit = GameDataMgr.Instance:GetPlayerUnit(pid)
    if not unit then
        -- print('DropManager.SyncPlayerRollNum error, pid no unit', tostring(pid))
        return
    end
    local idStr = Utils.Number2String(lootId)
    local item = this.droppedMap[idStr]
    if not item then
        -- print('DropManager.SyncPlayerRollNum error, no droppedItem', idStr)
        return
    end
    if unit.IsMe then
        DisplayMessageMgr.ShowMessage(MessageConfig.YouRoll, nil, nil, item:GetItemName(), roll)
    else
        DisplayMessageMgr.ShowMessage(MessageConfig.OtherRoll, nil, nil, unit.ClientData.Name, item:GetItemName(), roll)
    end
end

function DropManager.SyncEndLootRoll(lootId, belongId)
    local unit = GameDataMgr.Instance:GetPlayerUnit(belongId)
    if not unit then
        -- print('DropManager.SyncEndLootRoll error, belongId no unit', tostring(belongId))
        return
    end
    local idStr = Utils.Number2String(lootId)
    local item = this.droppedMap[idStr]
    if not item then
        -- print('DropManager.SyncEndLootRoll error, no droppedItem', idStr)
        return
    end
    DisplayMessageMgr.ShowMessage(MessageConfig.OtherGetRollItem, nil, nil, unit.ClientData.Name, item:GetItemName())
end

function DropManager.OnUpdate()
    if this.droppedMap then
        for k,v in pairs(this.droppedMap) do
            if v then
                v:OnUpdate()
            end
        end
    end
end

function DropManager.RecycleHalfWayLoot(lootId)
    local idStr = Utils.Number2String(lootId)
    local item = this.droppedMap[idStr]
    if item then
        local loot = item.loot
        if loot then
            local releaser = GameDataMgr.Instance:GetPlayerUnit(loot.ReleaserId)
            if releaser then
                DisplayMessageMgr.ShowMessage(MessageConfig.MonsterGetItemBack, nil, nil, releaser.ClientData.Name, item:GetItemName())
            end
        end
        this.RemoveLoot(lootId, 0) --boss将该物品收回
    end
end

return DropManager