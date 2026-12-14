local UIUtils = require("ZG3/Utils/UIUtils")
local GuiUtils = ZG3.Utils.GuiUtils

local HPTemplate = 
{
    --data
    uiSize = 1, --大小
    hpBgDelta = 7,
    lightHeight = 4,
    hpValue = 0,
    maxHpValue = 0,
    shieldValue = 0,
    timeHide = 0,
    tyoe = 0, --血条类型
    --const
    HP_TYPE = {
        Player = 1,
        Normal = 2,
        TriangleHp = 3,
        Circle = 4,
    },
}

setmetatable(HPTemplate, HPTemplate)
HPTemplate.__index = function(t,k)
	return rawget(HPTemplate, k)
end

function HPTemplate.New()
    local table = {}
    setmetatable(table, HPTemplate)
    return table
end

function HPTemplate:Init(go, type)
    self.type = type
    self.gameObject = go
    self.bg = UIUtils.FindChildComponent(go, "Bg", UISprite)
    
    self.hp = UIUtils.FindChildComponent(go, "Hp", UISprite)
    self.shield = UIUtils.FindChildComponent(go, "Shield", UISprite)
    self.flash = UIUtils.FindChildComponent(go, "Flash", UISprite)
    if self.type == self.HP_TYPE.Player then
        self.shieldLight = UIUtils.FindChildComponent(go, "ShieldLight", UISprite)
        self.hpLines = {}
        table.insert(self.hpLines, UIUtils.FindChildComponent(go, "HpLine1", UISprite))
        table.insert(self.hpLines, UIUtils.FindChildComponent(go, "HpLine1 (1)", UISprite))
        table.insert(self.hpLines, UIUtils.FindChildComponent(go, "HpLine1 (2)", UISprite))
        self.hpLight = UIUtils.FindChildComponent(go, "HpLight", UISprite)
        self.hpShadow = UIUtils.FindChildComponent(go, "HpShadow", UISprite)
    elseif type == self.HP_TYPE.Normal then
        self.hpBgDelta = 6
        self.lightHeight = 2
        self.hpLight = UIUtils.FindChildComponent(go, "HpLight", UISprite)
        self.shieldLight = UIUtils.FindChildComponent(go, "ShieldLight", UISprite)
    elseif type == self.HP_TYPE.TriangleHp then
        self.hpLight = UIUtils.FindChildComponent(go, "HpLight", UISprite)
    elseif type == self.HP_TYPE.Circle then
        
    end
end

local function GetHpWidth(uiSize, isEnemy)
    return isEnemy and 24 + uiSize * 4 or math.min(120, 30 + uiSize * 10)
end

function HPTemplate:SetUISize(value)
    self.uiSize = value
    if self.type == self.HP_TYPE.TriangleHp then
        self.bg.spriteName = (value >= 6 and "pb_bloodpanel_01l") or (value >= 4 and "pb_bloodpanel_01m") or "pb_bloodpanel_01s"
        self.hp.spriteName = (value >= 6 and "pb_bloodpanel_02l") or (value >= 4 and "pb_bloodpanel_02m") or "pb_bloodpanel_02s"
        self.hpLight.spriteName = (value >= 6 and "pb_bloodpanel_03l") or (value >= 4 and "pb_bloodpanel_03m") or "pb_bloodpanel_03s"
        self.shield.spriteName = (value >= 6 and "pb_bloodpanel_02l") or (value >= 4 and "pb_bloodpanel_02m") or "pb_bloodpanel_02s"
        self.flash.spriteName = (value >= 6 and "pb_bloodpanel_02l") or (value >= 4 and "pb_bloodpanel_02m") or "pb_bloodpanel_02s"
        self.bg:MakePixelPerfect()
        self.hp:MakePixelPerfect()
        self.hpLight:MakePixelPerfect()
        self.shield:MakePixelPerfect()
        self.flash:MakePixelPerfect()
    elseif self.type == self.HP_TYPE.Circle then
        self.bg.spriteName = (value >= 6 and "pb_bloodpanel_01lc") or (value >= 4 and "pb_bloodpanel_01mc") or "pb_bloodpanel_01sc"
        self.hp.spriteName = (value >= 6 and "pb_bloodpanel_02lc") or (value >= 4 and "pb_bloodpanel_02mc") or "pb_bloodpanel_02sc"
        self.shield.spriteName = (value >= 6 and "pb_bloodpanel_02lc") or (value >= 4 and "pb_bloodpanel_02mc") or "pb_bloodpanel_02sc"
        self.flash.spriteName = (value >= 6 and "pb_bloodpanel_02lc") or (value >= 4 and "pb_bloodpanel_02mc") or "pb_bloodpanel_02sc"
        self.bg:MakePixelPerfect()
        self.hp:MakePixelPerfect()
        self.shield:MakePixelPerfect()
        self.flash:MakePixelPerfect()
    else
        local width = GetHpWidth(value, self.type == self.HP_TYPE.Normal)
        self.bg.width = width + self.hpBgDelta
        self.gameObject:GetComponent(typeof(UIWidget)).width = self.bg.width
        self.hpLight.transform.localPosition = Vector3.New(-width * 0.5, self.lightHeight)
        if self.type == self.HP_TYPE.Player then
            self.hpShadow.transform.localPosition = Vector3.New(-width * 0.5, 0)
        end
        self.hp.transform.localPosition = Vector3.New(-width * 0.5, 0)
        self.shield.transform.localPosition = Vector3.New(-width * 0.5, 0)
        self.shieldLight.transform.localPosition = Vector3.New(-width * 0.5, self.lightHeight)
        if self.hpLines ~= nil then
            for i = 1, #self.hpLines do
                self.hpLines[i].transform.localPosition = Vector3.New(width * 1.0 / (#self.hpLines + 1) * (i - (#self.hpLines + 1) * 0.5), 0, 0)
            end
        end
    end
    self:UpdateHpBar()
end

function HPTemplate:SetHpRate(value)
    self.hpRate = value
    if self.type == self.HP_TYPE.TriangleHp then
        self.hp.fillAmount = value ~= 0 and value * 0.85 + 0.15 or 0
    elseif self.type == self.HP_TYPE.Circle then
        self.hp.fillAmount = value
    else
        self.hp.enabled = value > 0.01
        self.hpLight.enabled = value > 0.01
        self.hpLight.width = (GetHpWidth(self.uiSize, self.type == self.HP_TYPE.Normal) * value)
        if self.type == self.HP_TYPE.Player then
            self.hpShadow.enabled = value > 0.01
            self.hpShadow.width = (GetHpWidth(self.uiSize) * value)
        end
        self.hp.width = (GetHpWidth(self.uiSize, self.type == self.HP_TYPE.Normal) * value)
    end
end

function HPTemplate:SetShieldRate(value)
    self.shieldRate = value
    if self.type == self.HP_TYPE.TriangleHp then
        self.shield.fillAmount = value ~= 0 and value * 0.85 + 0.15 or 0
    elseif self.type == self.HP_TYPE.Circle then
        self.shield.fillAmount = value
    else
        self.shield.enabled = value > 0.01
        self.shieldLight.enabled = value > 0.01
        self.shieldLight.width = (GetHpWidth(self.uiSize, self.type == self.HP_TYPE.Normal) * value)
        self.shield.width = (GetHpWidth(self.uiSize, self.type == self.HP_TYPE.Normal) * value)
    end
end

function HPTemplate:UpdateHp(hp, maxhp)
    self.hpValue = hp
    self.maxHpValue = maxhp
    self:UpdateHpBar()
end

function HPTemplate:UpdateShield(shield)
    self.shieldValue = shield
    self:UpdateHpBar()
end

function HPTemplate:UpdateHpBar()
    if self.hpValue + self.shieldValue < self.maxHpValue then
        local total = self.maxHpValue
        self:SetHpRate(total > 0 and self.hpValue / total or 0)
        self:SetShieldRate(total > 0 and (self.shieldValue + self.hpValue) / total or 0)
    else
        local total = self.hpValue + self.shieldValue
        self:SetHpRate(total > 0 and self.hpValue / total or 0)
        self:SetShieldRate(1)
    end
    if self.type == self.HP_TYPE.TriangleHp or self.type == self.HP_TYPE.Circle then
        self.flash.fillAmount = math.max(self.hp.fillAmount, self.shield.fillAmount)
    else
        self.flash.transform.localPosition = self.hp.transform.localPosition
        self.flash.width = math.max(self.hp.width, self.shield.width)
    end
end

function HPTemplate:DelayHide(time)
    self.timeHide = time + Time.time
end

function HPTemplate:Update()
    if self.timeHide ~= 0 and self.timeHide < Time.time then
        self.gameObject:SetActive(false)
        self.timeHide = 0
    end
end

--血条闪一下
function HPTemplate:PlayFlash()
    GuiUtils.PlayTweenForward(self.flash:GetComponent(typeof(UITweener)), true)
end

return HPTemplate