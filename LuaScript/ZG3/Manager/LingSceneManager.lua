local GuiUtils = ZG3.Utils.GuiUtils
local UIVisibleMode = ZG3.Utils.GuiUtils.UIVisibleMode
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local ZG3Main = ZG3.ZG3Main
local AutoHideUseType = ZG3.AutoHide.AutoHideUseType
local MessageManager = require("ZG3/Manager/MessageManager")
local GameObject = UnityEngine.GameObject
local EventConstants = require("ZG3/Constants/EventConstants")
local Camera = UnityEngine.Camera
local CameraClearFlags = UnityEngine.CameraClearFlags
local BlurOptimized = UnityStandardAssets.ImageEffects.BlurOptimized
local LayerConstants = LTClient.Constants.LayerConstants
local NormalNpcConfig = LTConfig.NormalNpcConfig
local SceneNpcInfo = LT.Game.SceneNpcInfo
local BaseUnitUtils = LTClient.Utils.BaseUnitUtils
local SpiritState = LT.Game.SpiritState
local GameMgr = ZG3.Engine.GameMgr
local LingConfig = LTConfig.LingConfig
local LingSettingConfig = LTConfig.LingSettingConfig
local CameraExtendRenderModel = ZG3.Effect.CameraExtendRenderModel

local M = 
{
    selectedLingId = 0,
    selectedLingInstanceId = 0,
    isUnEquipNpc = false,
    lingFreeSpawns = {},
    lingNpcAttrViewMode = 1,
    LING_NPC_ATTR_VIEW_MODE_CONST = {
        0, 0.11, 0.11, 0.09, 0.22
    },
}

local this = M

--初始化ling npc场景相关数据
function M.InitSceneSpawns(spawnList)

end

--选择Npc
function M.SelectLingNpc(lingId, instanceId)
    if lingId == this.selectedLingId then
        return
    end
    if this.selectedLingId == 0 then
        --Init
        GuiUtils.SetUIVisibleMode(UIVisibleMode.FRONT)
        local myUnit = LuaDataMgr.gameDataMgr.myPlayerUnit
        myUnit:HideOrShowAllRender(false, true, false)
        myUnit.State.BaseMove.ControlMove = false
        ZG3Main.Instance.AutoHide.type = AutoHideUseType.LingNpc
        MessageManager.AddMessageListener(EventConstants.LING_POSITION_CHANGE, this.OnLingNpcAttrViewChange)
        --InitCamera
        local mainCamera = LuaDataMgr.gameDataMgr.cameraManager.mainCamera
        -- local cameraGo = GameObject.New("lingnpccamera")
        -- cameraGo.transform.parent = mainCamera.transform
        -- cameraGo.transform.localPosition = Vector3.zero
        -- cameraGo.transform.localRotation = UnityEngine.Quaternion.identity
        -- cameraGo.transform.localScale = Vector3.one
        -- this.lingNpcCamera = cameraGo:AddComponent(typeof(Camera))
        -- this.lingNpcCamera.fieldOfView = mainCamera.fieldOfView
        -- this.lingNpcCamera.farClipPlane = mainCamera.farClipPlane
        -- this.lingNpcCamera.nearClipPlane = mainCamera.nearClipPlane
        -- this.lingNpcCamera.clearFlags = CameraClearFlags.Depth
        -- LuaDataMgr.gameDataMgr.CameraEffectController.cameraBlur.enabled = true
        -- --ui层用着，省的弄个新的layer
        -- this.lingNpcCamera.cullingMask = math.pow(2, LayerConstants.Ui)
        -- this.lingNpcCamera.depth = -1
        -- local blur = this.lingNpcCamera.gameObject:AddComponent(typeof(BlurOptimized))
        -- blur.enabled = false
        -- blur.blurShader = LuaDataMgr.gameDataMgr.CameraEffectController.cameraBlur.blurShader
        -- blur.downsample = 1
        -- blur.blurIterations = 1
        local npcs = GameMgr.Instance.NpcMgr.FindMgr:Get(NormalNpcConfig.LingNpc)
        while npcs ~= nil do
            npcs.Value:HideOrShowAllRender(false, true, false)
            npcs = npcs.next
        end
        this.cameraExtendRenderModel = mainCamera.gameObject:AddComponent(typeof(CameraExtendRenderModel))
    end
    this.selectedLingId = lingId
    this.selectedLingInstanceId = instanceId
    if this.delayTweenCameraCo ~= nil then
        coroutine.stop(this.delayTweenCameraCo)
        this.delayTweenCameraCo = nil
    end
    if lingId == 0 then
        --ClearAll
        GuiUtils.SetUIVisibleMode(UIVisibleMode.ALL)
        LuaDataMgr.gameDataMgr.gameViewManager:SetGameViewByRaid()
        if this.isUnEquipNpc then
            this.isUnEquipNpc = false
            GameMgr.Instance.NpcMgr.FindMgr:RemoveAndDestroy(this.selectedLingNpc)
        elseif this.selectedLingNpc ~= nil and this.selectedLingNpc.LoadComplete then
            NGUITools.SetLayer(this.selectedLingNpc.PlayerObj.gameObject, LayerConstants.Default)
            this.selectedLingNpc:SelectLingNpc(false)
        end
        this.selectedLingId = 0
        this.selectedLingInstanceId = 0
        this.selectedLingNpc = nil
        LuaDataMgr.gameDataMgr.myPlayerUnit:HideOrShowAllRender(true, true, false)
        LuaDataMgr.gameDataMgr.myPlayerUnit.State.BaseMove.ControlMove = true
        ZG3Main.Instance.AutoHide.type = AutoHideUseType.Hero
        MessageManager.RemoveMessageListener(EventConstants.LING_POSITION_CHANGE, M.OnLingNpcAttrViewChange)
        LuaDataMgr.gameDataMgr.CameraEffectController.cameraBlur.enabled = false
        LuaDataMgr.gameDataMgr.CameraEffectController.depthOfFieldDeprecated.enabled = false;
        -- if this.lingNpcCamera ~= nil then
        --     GameObject.Destroy(this.lingNpcCamera.gameObject)
        --     this.lingNpcCamera = nil
        -- end
        if this.cameraExtendRenderModel ~= nil then
            GameObject.Destroy(this.cameraExtendRenderModel)
            this.cameraExtendRenderModel = nil
        end
        local npcs = GameMgr.Instance.NpcMgr.FindMgr:Get(NormalNpcConfig.LingNpc)
        while npcs ~= nil do
            npcs.Value:HideOrShowAllRender(true, true, false)
            npcs = npcs.next
        end
        LuaDataMgr.gameDataMgr.cameraManager.viewTarget = LuaDataMgr.gameDataMgr.myPlayerUnit.PlayerObj;
        return
    end

    local cameraBlur = LuaDataMgr.gameDataMgr.CameraEffect.cameraBlur
    cameraBlur:Fade(LingSettingConfig.Enable_BlurOptimized and cameraBlur.blurSize or 0, 8, 0.3, false)
    --this.lingNpcCamera:GetComponent(typeof(BlurOptimized)):Fade(0, 8, 0.3, false)
    if this.selectedLingNpc ~= nil and this.selectedLingNpc.LoadComplete then
        NGUITools.SetLayer(this.selectedLingNpc.PlayerObj.gameObject, LayerConstants.Default)
        this.selectedLingNpc:SelectLingNpc(false)
    end
    this.cameraExtendRenderModel:Clear()
    this.delayTweenCameraCo = coroutine.start(function()
        coroutine.wait(0.3)
        this.OnCameraBlurEndChangeSelectNpc()
    end)
end

--镜头完全模糊后
function M.OnCameraBlurEndChangeSelectNpc()
    --unselect Npc
    if this.isUnEquipNpc then
        GameMgr.Instance.NpcMgr.FindMgr:RemoveAndDestroy(this.selectedLingNpc)
        this.isUnEquipNpc = false
    elseif this.selectedLingNpc ~= nil then
        this.selectedLingNpc:HideOrShowAllRender(false, true, false)
        -- NGUITools.SetLayer(this.selectedLingNpc.PlayerObj.gameObject, LayerConstants.Default)
        -- this.selectedLingNpc:SelectLingNpc(false)
    end
    local npc = GameMgr.Instance.NpcMgr.FindMgr:get_Item(this.selectedLingId)
    if npc ~= nil then
        this.selectedLingNpc = npc
        --NGUITools.SetLayer(npc.PlayerObj.gameObject, LayerConstants.Ui)
        npc:SelectLingNpc(true)
        this.selectedLingNpc:HideOrShowAllRender(true, true, false)
        this.BlurToSelectNpc()
    else
        local lingCfg = LingConfig.GetConfig(this.selectedLingId)
        local info = SceneNpcInfo.New()
        info.Id = this.selectedLingId
        info.NpcId = NormalNpcConfig.LingNpc
        info.Position = BaseUnitUtils.CreateVector3(this.unEquipNpcPosition.position)
        info.RotateY = BaseUnitUtils.GetAngleYByDirection(this.unEquipNpcPosition.forward)
        this.selectedLingNpc = LuaDataMgr.gameDataMgr.playerUnits:CreateLingNpc(info, this.selectedLingInstanceId, false)
        local func = function()
            --NGUITools.SetLayer(this.selectedLingNpc.PlayerObj.gameObject, LayerConstants.Ui)
            this.selectedLingNpc:SelectLingNpc(true)
            this.BlurToSelectNpc()
        end
        this.selectedLingNpc.OnFirstLoadCompleteHandler = this.selectedLingNpc.OnFirstLoadCompleteHandler + func
        this.isUnEquipNpc = true
    end
end

function M.AddNoUseLingPosition(lingPos)
    for i = 0, lingPos.Count - 1 do
        table.insert(this.lingFreeSpawns, {lingPos[i].transform.position, lingPos[i].transform.forward})
    end
end

function M.SplitStateChange(spirits)
    for i = 0, spirits.Count - 1 do
        if spirits[i].SpiritState == SpiritState.Normal then
            local needRemove = true
            for j = 0, spirits.Count - 1 do
                if i ~= j and spirits[i].SpiritTemplateId == spirits[j].SpiritTemplateId then
                    needRemove = false
                    break
                end
            end
            if needRemove then
                --移除旧模型
                local npc = GameMgr.Instance.NpcMgr.FindMgr:get_Item(spirits[i].SpiritTemplateId)
                --npc.hud.controller.lingSpecies.gameObject:SetActive(false)
                if npc ~= nil then
                    if not this.isUnEquipNpc or spirits[i].SpiritTemplateId ~= this.selectedLingId then
                        table.insert(this.lingFreeSpawns, {npc.LocalPosition, npc.Forward})
                    end
                    GameMgr.Instance.NpcMgr.FindMgr:RemoveAndDestroy(npc)
                end
                if spirits[i].SpiritTemplateId == this.selectedLingId then
                    this.selectedLingNpc = nil
                    this.isUnEquipNpc = false
                end
            end
        end
    end
    --更新战灵护灵昵称
    for i = 0, spirits.Count - 1 do
        local spirit = spirits[i]
        local npc = GameMgr.Instance.NpcMgr.FindMgr:get_Item(spirit.SpiritTemplateId)
        if npc ~= nil then
            npc.hudController:OnLingNpcNameRefresh(spirit.SpiritState)
            npc.lingInstanceId = spirit.SpiritInstanceId
        end
    end
    for i = 0, spirits.Count - 1 do
        local spirit = spirits[i]
        if spirit.SpiritState == SpiritState.Fight or spirit.SpiritState == SpiritState.Guard then
            if #this.lingFreeSpawns == 0 then
                return 
            end
            --已经在场景里的就不用管了
            local npc = GameMgr.Instance.NpcMgr.FindMgr:get_Item(spirit.SpiritTemplateId)
            if npc == this.selectedLingNpc and this.isUnEquipNpc then
                this.isUnEquipNpc = false
                GameMgr.Instance.NpcMgr.FindMgr:RemoveAndDestroy(this.selectedLingNpc)
            elseif npc ~= nil then 
                return 
            end

            local posIndex = #(this.lingFreeSpawns)

            local info = SceneNpcInfo.New()
            info.Id = spirit.SpiritTemplateId
            info.NpcId = NormalNpcConfig.LingNpc
            info.Position = BaseUnitUtils.CreateVector3(this.lingFreeSpawns[posIndex][1])
            info.RotateY = BaseUnitUtils.GetAngleYByDirection(this.lingFreeSpawns[posIndex][2])
            this.selectedLingNpc = LuaDataMgr.gameDataMgr.playerUnits:CreateLingNpc(info, spirit.SpiritInstanceId, false)
            --更新战灵护灵昵称
            this.selectedLingNpc.hudController:OnLingNpcNameRefresh(spirit.SpiritState)
            
            local func = function()
                --NGUITools.SetLayer(this.selectedLingNpc.PlayerObj.gameObject, LayerConstants.Ui)
                this.selectedLingNpc:SelectLingNpc(true)
                if this.delayTweenCameraCo == nil then
                    local cameraBlur = LuaDataMgr.gameDataMgr.CameraEffect.cameraBlur
                    cameraBlur:Fade(LingSettingConfig.Enable_BlurOptimized and cameraBlur.blurSize or 0, 8, 0.3, false)
                    --this.lingNpcCamera:GetComponent(typeof(BlurOptimized)):Fade(0, 8, 0.3, false)
                    this.delayTweenCameraCo = coroutine.start(function()
                        coroutine.wait(0.3)
                        this.BlurToSelectNpc()
                    end)
                end
            end
            this.selectedLingNpc.OnFirstLoadCompleteHandler = this.selectedLingNpc.OnFirstLoadCompleteHandler + func
            table.remove(this.lingFreeSpawns, posIndex)
        end
    end
end

--当灵npc的显示面板改变，摄像机位置也跟着改变平移
function M.OnLingNpcAttrViewChange(msg)
    if not uint64.equals(this.selectedLingId, 0) then
        this.lingNpcAttrViewMode = msg.Body + 1
        this.CheckTweenCamera()
    end
end

function M.CheckTweenCamera()
    if this.delayTweenCameraCo == nil then
        local cameraMgr = LuaDataMgr.gameDataMgr.cameraManager
        cameraMgr:TweenCamera(LingSettingConfig.Camera_Distance, 90 - this.selectedLingNpc.LocalEulerAngles.y, LingSettingConfig.Camera_Angle, cameraMgr.mainCamera.fieldOfView,
        0.2, Vector3.New(0, LingSettingConfig.Camera_Y_Offset, 0) +
        BaseUnitUtils.RotateDir(Vector3.New(this.LING_NPC_ATTR_VIEW_MODE_CONST[this.lingNpcAttrViewMode] * LingSettingConfig.Camera_Distance, 0, 0), 180 - this.selectedLingNpc.LocalEulerAngles.y), false)
    end
end

--模糊过渡+镜头移到npc
function M.BlurToSelectNpc()
    local cameraMgr = LuaDataMgr.gameDataMgr.cameraManager
    cameraMgr.viewTarget = this.selectedLingNpc.PlayerObj
    cameraMgr:SetDepthOfField(true, LingSettingConfig.DepthOfFieldLT_smoothness, LingSettingConfig.DepthOfFieldLT_distance, LingSettingConfig.DepthOfFieldLT_size, LingSettingConfig.DepthOfFieldLT_spread)
    cameraMgr:TweenCamera(LingSettingConfig.Camera_Distance, 90 - this.selectedLingNpc.LocalEulerAngles.y, LingSettingConfig.Camera_Angle, cameraMgr.mainCamera.fieldOfView,
    0, Vector3.New(0, LingSettingConfig.Camera_Y_Offset, 0) +
    BaseUnitUtils.RotateDir(Vector3.New(this.LING_NPC_ATTR_VIEW_MODE_CONST[this.lingNpcAttrViewMode] * LingSettingConfig.Camera_Distance, 0, 0), 180 - this.selectedLingNpc.LocalEulerAngles.y), false)
    this.delayTweenCameraCo = coroutine.start(function()
        coroutine.wait(0.3)
        this.delayTweenCameraCo = nil
        this.cameraExtendRenderModel:SetRendersFromGo(this.selectedLingNpc.PlayerObj.gameObject)
        NGUITools.SetLayer(this.selectedLingNpc.PlayerObj.gameObject, LayerConstants.Ui)
    end)
    LuaDataMgr.gameDataMgr.CameraEffect.cameraBlur:Fade(8,LingSettingConfig.Enable_BlurOptimized and 3 or 0, 0.3, not LingSettingConfig.Enable_BlurOptimized)
    --this.lingNpcCamera:GetComponent(typeof(BlurOptimized)):Fade(8, 0, 0.3, true)
end

function M.GetSelectLingNpcPos()
    return this.selectedLingNpc.LocalPosition
end

return M