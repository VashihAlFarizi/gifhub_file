local HUDControllerBase = require("ZG3/GUI/HUD/HUDControllerBase")
local SpiritState = LT.Game.SpiritState
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")

local NpcHUDController = 
{
    --ui
    npcTouchIcon = nil,
}

NpcHUDController.__index = NpcHUDController
setmetatable(NpcHUDController, HUDControllerBase)

function NpcHUDController.New(unit)
    local table = {}
    setmetatable(table, NpcHUDController)
    table.unit = unit
    return table
end

function NpcHUDController:SetTouchIconShow(isShow)
    self.npcTouchIcon.gameObject:SetActive(isShow)
end

function NpcHUDController:OnLingNpcNameRefresh(state)
    if self.lingSpecies == nil then
        local nameObj = LuaUIMgr.hudPanel.AddText(self.hud, "【灵】", 4)
        self.lingSpecies = nameObj:GetComponent(typeof(UILabel))
        nameObj:SetActive(true)
    end
    if state == SpiritState.Fight then
        self.lingSpecies.text = "【战灵】";
        self.lingSpecies.color = Color.New(1, 1, 0)
    elseif state == SpiritState.Guard then
        self.lingSpecies.text = "【护灵】";
        self.lingSpecies.color = Color.New(0, 0, 240 / 255)
    elseif state == SpiritState.Normal then
        self.lingSpecies.text = "【灵】";
        self.lingSpecies.color = Color.New(0, 200 / 255, 240 / 255)
    end
end

return NpcHUDController