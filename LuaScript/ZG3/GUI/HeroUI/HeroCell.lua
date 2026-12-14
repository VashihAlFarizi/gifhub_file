local LuaUtils = ZG3.Utils.LuaUtils
local JobConfig = LTConfig.JobConfig
local ImageConfig = LTConfig.ImageConfig
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local LanguageString = ZG3.Language.LanguageString
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local HeroCell = 
{
    
}

setmetatable(HeroCell, HeroCell)

HeroCell.__index = function(t, key)
	local var = rawget(HeroCell, key)
	return var
end


function HeroCell.New(gameObject, equip, slotId, isConsumeItem)
    local instance = {}
    setmetatable(instance, HeroCell)
    instance:Construct(gameObject, equip, slotId, isConsumeItem)
    return instance
end

local function TryGetFloatNum(transformNum)
    if transformNum - math.floor(transformNum) ~= 0 then
        return string.format("%.1f", transformNum)
    end
    return transformNum
end

function HeroCell:Construct(gameObject, equip, slotId, isConsumeItem)
    
    self.GO = gameObject

    self.BtnTakeOff = self.GO.transform:Find("BtnTakeOff").gameObject

    self.icon = self.GO.transform:Find("icon"):GetComponent(typeof(UISprite))
    self.EquipmentName = self.GO.transform:Find("EquipmentName"):GetComponent(typeof(UILabel))
    self.weaponSelected = self.GO.transform:Find("weaponSelected"):GetComponent(typeof(UISprite))


    self.ParamIconOne = self.GO.transform:Find("ParamIconOne"):GetComponent(typeof(UISprite))
    self.ParamLabelOne = self.GO.transform:Find("ParamIconOne/ParamLabelOne"):GetComponent(typeof(UILabel))
    self.ParamIconTwo = self.GO.transform:Find("ParamIconTwo"):GetComponent(typeof(UISprite))
    self.ParamLabelTwo = self.GO.transform:Find("ParamIconTwo/ParamLabelTwo"):GetComponent(typeof(UILabel))

    self.EnduceObj = self.GO.transform:Find("Durability"):GetComponent(typeof(UIProgressBar))

    --消耗品有数量显示,左边列表没有
    if (self.GO.transform:Find("Lab_count") ~= nil) then
        self.ConsumeItemLabCount = self.GO.transform:Find("Lab_count"):GetComponent(typeof(UILabel))
    end

    self:SetData(equip, slotId, isConsumeItem)

end

function HeroCell:SetData(equip, slotId, isConsumeItem)
    self.equip = equip
    self.slotId = slotId
    self.isConsumeItem = isConsumeItem

    -- update show
    local isSelect = false
    if (self.isConsumeItem == true) then
        self.ParamIconOne.gameObject:SetActive(false)
        self.ParamIconTwo.gameObject:SetActive(false)
        self.EnduceObj.gameObject:SetActive(false)
        --消耗品有数量显示
        if (self.ConsumeItemLabCount ~= nil) then
            self.ConsumeItemLabCount.gameObject:SetActive(true)
            self.ConsumeItemLabCount.text = tostring(self.equip.m_ItemTotalCount)
        end

        UnityClassUtils.SetSprite(self.icon, self.equip.m_ItemID)
        --self.icon.spriteName = self.equip.m_IconPath
        self.EquipmentName.text = LanguageString.GetLang(self.equip.m_ItemName)

        isSelect = (self.slotId == self.equip.m_ItemID)
    else
        UnityClassUtils.SetSprite(self.icon, self.equip.itemId)
        --self.icon.spriteName = self.equip.icon
        self.EquipmentName.text = LanguageString.GetLang(self.equip.name)
        if (self.ConsumeItemLabCount ~= nil) then
            self.ConsumeItemLabCount.gameObject:SetActive(false)
        end

        local tempEquipData = UnityClassUtils.EquipConfig.GetConfig(self.equip.relatedId)
        local tempDataKey = {}
        local tempDataValue = {}
        if tempEquipData.Hp > 0 then
            table.insert(tempDataKey, #tempDataKey + 1, "Role_Hp")
            table.insert(tempDataValue, #tempDataValue + 1, tempEquipData.Hp)
        end

        if tempEquipData.Attack > 0 then
            table.insert(tempDataKey, #tempDataKey + 1, "Role_Attack")
            table.insert(tempDataValue, #tempDataValue + 1, tempEquipData.Attack)
        end

        if tempEquipData.Defence > 0 then
            table.insert(tempDataKey, #tempDataKey + 1, "Role_Defensive")
            table.insert(tempDataValue, #tempDataValue + 1, tempEquipData.Defence)
        end

        if tempEquipData.Weight > 0 then
            table.insert(tempDataKey, #tempDataKey + 1, "Role_Weight")
            table.insert(tempDataValue, #tempDataValue + 1, math.floor(tempEquipData.Weight / UnityClassUtils.GameConfig.StandardWeight))
        end

--不显示的喽
--        if tempEquipData.GatherAttack > 0 then
--            table.insert(tempDataKey, #tempDataKey + 1, "Role_GatherAttack")
--            table.insert(tempDataValue, #tempDataValue + 1, tempEquipData.GatherAttack)
--        end

        if tempEquipData.MoveSpeed > 0 or tempEquipData.MoveSpeed < 0 then
            table.insert(tempDataKey, #tempDataKey + 1, "Role_Speed")
            table.insert(tempDataValue, #tempDataValue + 1, TryGetFloatNum(tempEquipData.MoveSpeed))
        end

        if tempEquipData.SkillId > 0 then
            table.insert(tempDataKey, #tempDataKey + 1, "Role_Attack_Speed")
            local tempSkillData = UnityClassUtils.SkillConfig.GetConfig(tempEquipData.SkillId)
            table.insert(tempDataValue, #tempDataValue + 1, TryGetFloatNum(1 / tempSkillData.Cooldown))
        end
        if tempEquipData.Durable > 0 then
            self.EnduceObj.value = 1 - self.equip.durability / tempEquipData.Durable
        else
            self.EnduceObj.gameObject:SetActive(false)
        end


        if #tempDataKey == 0 then
            if self.ParamIconOne.gameObject.activeSelf then
                self.ParamIconOne.gameObject:SetActive(false)
            end
            if self.ParamIconTwo.gameObject.activeSelf then
                self.ParamIconTwo.gameObject:SetActive(false)
            end
        elseif #tempDataKey == 1 then
            if not self.ParamIconOne.gameObject.activeSelf then
                self.ParamIconOne.gameObject:SetActive(true)
            end
            if self.ParamIconTwo.gameObject.activeSelf then
                self.ParamIconTwo.gameObject:SetActive(false)
            end
            self.ParamIconOne.spriteName = tempDataKey[1]
            self.ParamLabelOne.text = tempDataValue[1]
        else        --大于2当2处理
            if not self.ParamIconOne.gameObject.activeSelf then
                self.ParamIconOne.gameObject:SetActive(true)
            end
            if not self.ParamIconTwo.gameObject.activeSelf then
                self.ParamIconTwo.gameObject:SetActive(true)
            end
            self.ParamIconOne.spriteName = tempDataKey[1]
            self.ParamLabelOne.text = tempDataValue[1]
            self.ParamIconTwo.spriteName = tempDataKey[2]
            self.ParamLabelTwo.text = tempDataValue[2]
        end

        isSelect = (self.slotId == self.equip.equipId)
    end
    if (isSelect == true) then
        self.BtnTakeOff:SetActive(true)
        self.weaponSelected.gameObject:SetActive(true)
    else
        self.BtnTakeOff:SetActive(false)
        self.weaponSelected.gameObject:SetActive(false)
    end

end

function HeroCell:OnClick(heroId, pos)

    --如果已经选中不做任何处理
    if (self.BtnTakeOff.activeSelf == true) then
        return
    end

    local toServerId = 0
    if (self.isConsumeItem == true) then
        if (pos ~= 8) then
            UnityClassUtils.LogUtils.Debug("error ----- self.isConsumeItem == true and pos ~= 8")
            return
        end
        toServerId = self.equip.m_ItemID

    else
        toServerId = self.equip.equipId
    end

    HeroMgr:PutonEquipment(heroId, pos, toServerId, 1, 0)
end


function HeroCell:TakeOffEquip(heroId, pos)
    local toServerId = 0
    if (self.isConsumeItem == true) then
        if (pos ~= 8) then
            UnityClassUtils.LogUtils.Debug("error ----- self.isConsumeItem == true and pos ~= 8")
            return
        end
        toServerId = self.equip.m_ItemID

    else
        toServerId = self.equip.equipId
    end
    HeroMgr:TakeoffEquipment(heroId, pos, toServerId)
end


return HeroCell