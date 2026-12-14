local HUDLayout = ZG3.GUI.HUD.HUDLayout

local HUDTemplate = 
{
    layout = nil,
    controller = nil,
    pid = 0,
}

HUDTemplate.__index = function(t, key)
	return rawget(HUDTemplate, key)
end

function HUDTemplate.New()
    local table = {}
    setmetatable(table, HUDTemplate)
    return table
end

--function HUDTemplate:Awake(go)
    --self.layout = go:GetComponent(typeof(HUDLayout))
    --self.gameObject = go
--end

return HUDTemplate