local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local PanelId = require("ZG3/GUI/Engine/PanelId")
local GuiUtils = ZG3.Utils.GuiUtils
local PlayerPrefs = UnityEngine.PlayerPrefs
local LayerConstants = LTClient.Constants.LayerConstants
local ClientUnitData = ZG3.Units.ClientUnitData
local EntityType = LT.Game.EntityType
local JobConfig = LTConfig.JobConfig
local PlayerUnit = ZG3.Units.PlayerUnit
local UIRenderQueue = ZG3.GUI.UIRenderQueue
local MeshRenderer = UnityEngine.MeshRenderer
local SkinnedMeshRenderer = UnityEngine.SkinnedMeshRenderer
local GameDataMgr = ZG3.Engine.GameDataMgr
local GuiMgr = ZG3.GUI.GuiMgr
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")

local M = {

}
local this = M

function M.Awake(go)
    this.panel = go.transform:Find("Camera/Panel")
    this.panel.parent = GameDataMgr.Instance.MainCamera.transform
    this.panel.localPosition = Vector3.zero
end

function M.OnDestroy()
    UnityEngine.GameObject.Destroy(this.panel.gameObject)
end

function M.SetPanelVisable(isShow)
    this.panel.gameObject:SetActive(isShow)
end

return this
