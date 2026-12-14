local GuiUtils = ZG3.Utils.GuiUtils
local DialogScript = ZG3.GUI.Dialog.DialogScript
local DialogConfig = LTConfig.DialogConfig
local LuaUIMgr = require("ZG3/GUI/Engine/LuaUIMgr")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
-- local ClientToGameDelegate = require("ZG3/Service/AutoGen/ClientToGameDelegate")
local EntityType = LT.Game.EntityType
local UnitCampType = LT.Game.UnitCampType
local PlayerUnit = ZG3.Units.PlayerUnit
local UIRenderQueue = ZG3.GUI.UIRenderQueue
local LayerConstants = LTClient.Constants.LayerConstants
local MeshRenderer = UnityEngine.MeshRenderer
local SkinnedMeshRenderer = UnityEngine.SkinnedMeshRenderer
local ClientUnitData = ZG3.Units.ClientUnitData
local LuaUtils = ZG3.Utils.LuaUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LogUtils = LTClient.Utils.LogUtils

local UIUtils = {
	
}
local this = UIUtils
--panel通用功能
function UIUtils.FindChildComponent(root, path, class)
    if (root == nil) then
        return nil
    end
	return root.transform:Find(path):GetComponent(typeof(class))
end

function UIUtils.FindChildGo(root, path)
    if (root == nil) then
        return nil
    end
	return root.transform:Find(path).gameObject
end

function UIUtils.FindChildTransform(root, path)
    if (root == nil) then
        return nil
    end
	return root.transform:Find(path)
end

function UIUtils.RegisterHandlers(go, handles)
	PanelMsgManager.RegisterHandlers(go, handles)
end

function UIUtils.RegisterButtonHandlers(go, handles)
	PanelMsgManager.RegisterButtonHandlers(go, handles)
end

function UIUtils.GetLuaComponentTable(go)
    return LuaComponent.GetLuaComponent(go)
end
--end

-- 显示下一句对话
function UIUtils.ShowDialogNext(diaId)
	local cfg = DialogConfig.GetConfig(diaId)
	if cfg ~= nil then
		GuiUtils.ShowDialog(cfg.NextDialog)
		if cfg.NextAction ~= nil then
			DialogScript.Execute(cfg.NextAction..string.format("\nLog%d)", diaId));
		end
	end
end

--四舍五入
function UIUtils.Round(num)
	return math.floor(num) + (num % 1 >= 0.5 and 1 or 0)
end

--开关测试用菜单布局
function UIUtils.SetCircleMenuEnable(isEnable)
	LuaUIMgr.useMainCircleMenu = isEnable
	LuaUIMgr.teamRootPanel.OnCircleMenuEnableChange(isEnable)
	LuaUIMgr.quickMenuPanel.OnCircleMenuEnableChange(isEnable)
end

--切换血瓶
function UIUtils.SwitchHealItem(templateId)
    if templateId ~= LuaDataMgr.gameDataMgr.myPlayerInfo.InfoItem.EquipDrugItemTemplateId then
        -- ClientToGameDelegate:AskEquipDrug(templateId)
        LuaDataMgr.gameDataMgr.myPlayerInfo.InfoItem.EquipDrugItemTemplateId = templateId
        if LuaUIMgr.quickMenuPanel ~= nil then
            LuaUIMgr.quickMenuPanel.OnRefreshBloodCD()
        end
    end
end

---新建人物模型（PS：modelGo设置setActive(false)之后模型会静止，可以在UI的update手动管理模型播放动作）
--必填参数
--<param> modelGo：人物模型挂载的UI节点gameObject </param>
--<param> Name：人物模型名字 </param>
--<param> Type：人物模型类型，详见EntityType </param>
--<param> ModelId：人物模型Id </param>
function UIUtils.InitModel(modelGo, Name, Type, ModelId)
    local c = ClientUnitData.New(0, Name)
    c.Type = Type
    c.ModelId = ModelId
    local showUnit = PlayerUnit.New(c)
    local param = {
        ShowUnit = showUnit,
        ModelGo = modelGo,
    }
    LuaUtils.SetUnitModelLoadComplete(showUnit, this.OnAfterModelLoad, param)
    showUnit:LoadModel(c.ModelId, true)
    return showUnit
end

--延迟1帧
function UIUtils.OnAfterModelLoadDelay(param)
    local showUnit = param.ShowUnit
    local modelGo = param.ModelGo
    coroutine.step(1)

    modelGo:SetActive(true)
    showUnit.PlayerObj.parent = modelGo.transform
    showUnit.PlayerObj.localPosition = Vector3.New(0,-310,500)
    showUnit.PlayerObj.localScale = Vector3.New(250,250,250)
    showUnit.PlayerObj.localEulerAngles = Vector3.New(0,-180,0)
    
    local renderers = showUnit.PlayerObj.transform:GetComponentsInChildren(typeof(MeshRenderer));
    local skinMeshRenderers = showUnit.PlayerObj.transform:GetComponentsInChildren(typeof(SkinnedMeshRenderer));
    for i = 0, renderers.Length -1 do
        local checkQuene = renderers[i].gameObject:GetComponent(typeof(UIRenderQueue));
        if checkQuene == nil then
            local rendererQuene = renderers[i].gameObject:AddComponent(typeof(UIRenderQueue));
            rendererQuene.depth = 2;
        end
    end

    for i = 0, skinMeshRenderers.Length - 1 do
        local checkQuene = skinMeshRenderers[i].gameObject:GetComponent(typeof(UIRenderQueue));
        if checkQuene == nil then
            local rendererQuene = skinMeshRenderers[i].gameObject:AddComponent(typeof(UIRenderQueue));
            rendererQuene.depth = 2;
        end
    end

    if showUnit.ModelSlot ~= nil then 
        showUnit.ModelSlot.transform.localScale = Vector3.one;
        NGUITools.SetChildLayer(showUnit.PlayerObj.transform, LayerConstants.Ui)
        this.PlayerIdle(showUnit)
    end
end

function UIUtils.OnAfterModelLoad(unit, param)
    coroutine.start(this.OnAfterModelLoadDelay, param)
end

--创建人物模型后播放动作
function UIUtils.PlayerIdle(showUnit)
end

--预加载模型所需资源
function UIUtils.PreLoadModel(Name, Type, ModelId)
    local c = ClientUnitData.New(0, Name)
    c.Type = Type
    c.ModelId = ModelId
    local showUnit = PlayerUnit.New(c)
    showUnit:LoadModel(c.ModelId, true)
end


return UIUtils