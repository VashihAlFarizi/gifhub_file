local UIUtils = require("ZG3/Utils/UIUtils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local LevelExpConfig = LTConfig.LevelExpConfig
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local RenderTexture = UnityEngine.RenderTexture
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local EquipmentMgr = ZG3.Manager.EquipmentMgr.Instance
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local GuiUtils = ZG3.Utils.GuiUtils

local PlayerInfoPanel = {
--    renderTexture = nil,
    DurablePreViewTable = {},
}

local M = PlayerInfoPanel
local this = PlayerInfoPanel


function M.Awake(go)
    this.transform = go.transform
    UnityClassUtils.GuiMgr.PlayerInfoPanel = this.transform
    this.HeadBG = UIUtils.FindChildComponent(go, "headbg", UISprite)
--    this.Tex_head = UIUtils.FindChildComponent(go, "headbg/Tex_head", UITexture) --头像
    this.Lab_name = UIUtils.FindChildComponent(go, "namebg/Lab_name", UILabel)  --名字
    this.Lab_level = UIUtils.FindChildComponent(go, "LevelBG/Lab_level", UILabel)   --等级
    this.Progress_hp = UIUtils.FindChildComponent(go, "Progress_hp", UIProgressBar) --hp进度条
    this.Label_hp = UIUtils.FindChildComponent(go, "Progress_hp/hpLabel", UILabel) --hp数值
    this.Lab_add_hp = UIUtils.FindChildComponent(go, "headbg/Lab_add_hp", UILabel)  --加hp提示
    this.Anim_add_hp = UIUtils.FindChildComponent(go, "headbg/Lab_add_hp", TweenAlpha)

    --可装备提示
    this.Spr_canequip = UIUtils.FindChildComponent(go, "headbg/Spr_canequip", UISprite)

    for pos=1,7 do
        if (pos ~= 5) then
            this.DurablePreViewTable[pos] = UIUtils.FindChildComponent(go, "EquipmentPreview/"..pos, UISprite)
        end
    end
    --更新监听
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HP_CHANGE, this.OnHpUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_INFO_CHANGE, this.OnLevelUp)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_NAME_CHANGE, this.OnUserBaseInfoUpdate)
    -- PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_HEAD_VIEW_UPDATE, this.SetHeadTexture)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_UPDATE, this.OnEquipUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_HERO_EQUIP_CAN_EQUIO_STATE_UPDATE, this.OnUpdateEquipState)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.SWITCH_SCENE_FINISHED, this.OnChangeHeadBG)
    
    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_CHARACTER, this.OnCharacterClick)
end

function M.Start()
    -- this.SetHeadTexture()
    this.OnUserBaseInfoUpdate()
    this.OnLevelUp()
    this.OnHpUpdate()
    this.Lab_add_hp.gameObject:SetActive(false)
    this.OnEquipUpdate()
    this.OnUpdateEquipState(nil)
end

function M.Destroy()
--    if nil ~= this.renderTexture then
--        RenderTexture.ReleaseTemporary(this.renderTexture)
--        this.renderTexture = nil
--        UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.targetTexture = nil
--        UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.gameObject:SetActive(false)
--    end
end

--是否可装备提示
function M.OnUpdateEquipState(msg)
    local state = EquipmentMgr:CanShowTip(-1)
    this.Spr_canequip.gameObject:SetActive(state == 1)
end

function M.OnUserBaseInfoUpdate(msg)
    this.Lab_name.text = ZG3.Engine.GameDataMgr.Instance.myProfile.name
end

function M.OnLevelUp()
    local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end
    local levelValue = hero.level
    this.Lab_level.text = string.format("Lv.%d", levelValue)
end

function M.OnHpUpdate()
    
    local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end

    local maxHp = hero.hpMax
    if (maxHp == 0) then
        return
    end

    local currentHp = hero.hp

    this.Label_hp.text = string.format("%d/%d", currentHp, maxHp)
    this.Progress_hp:Set(currentHp/maxHp, false)

end

--function M.SetHeadTexture()
--    if nil == UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera then
--        return
--    end
--    if nil == this.renderTexture then  
--        this.renderTexture = RenderTexture.GetTemporary(this.Tex_head.width, this.Tex_head.height, 16)
--        this.renderTexture.filterMode = 0--FilterMode.Point
--    end
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.gameObject:SetActive(true)
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localPosition = Vector3.New(-0.83, 1.67, 0.32)
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localEulerAngles = Vector3.New(11.8, 111.7, 91.8)
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.transform.localScale = Vector3.New(1,1,1)
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.fieldOfView = 14.6
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.nearClipPlane = 0.01
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.farClipPlane = 1.5
--    this.Tex_head.mainTexture = this.renderTexture
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.targetTexture = this.renderTexture
--    UnityClassUtils.GameDataMgr.Instance.myPlayerUnit.headViewCamera.pixelRect = UnityEngine.Rect.New(0, 0, this.Tex_head.width, this.Tex_head.height)
--end

function M.OnPlayerHpAddTip(msg)
    local addHpCount = msg.Body
    if addHpCount > 0 then
        this.Lab_add_hp.text = string.format("+%dhp", addHpCount)
    end
    if this.Anim_add_hp ~= nil then
        this.Anim_add_hp:ResetToBeginning()
        this.Anim_add_hp:PlayForward()
    end
    if this.Lab_add_hp.gameObject.activeSelf == false then
        this.Lab_add_hp.gameObject:SetActive(true)
    end
end

function M.OnEquipUpdate()
    local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    for pos = 1, 7 do
        if pos ~= 5 then
            local slotId = hero["equipSlot"..pos]
            local equip = EquipmentMgr:GetEquipById(slotId)
            local durable  = 0
            if nil ~= equip then
                durable = equip.durability / equip.durableMax
            end
            -- UnityClassUtils.LogUtils.Debug("----------------------------")
            -- UnityClassUtils.LogUtils.Debug(pos)
            -- UnityClassUtils.LogUtils.Debug(durable)
            if (durable > 0 and durable <= 0.2) then    --显示红
                this.DurablePreViewTable[pos].color = UnityClassUtils.ColorEquipRed
            elseif durable > 0.2 and durable <= 0.5 then
                this.DurablePreViewTable[pos].color = UnityClassUtils.ColorEquipYellow
            elseif durable > 0.5 and durable <= 1 then    --显示白色
                this.DurablePreViewTable[pos].color = Color.white
            else
                this.DurablePreViewTable[pos].color = UnityClassUtils.ColorEquipGray
            end
        end
    end
    
end

function M.OnCharacterClick(msg)
    UnityClassUtils.LogUtils.Debug("-----panel OnCharacterClick ")
    PanelManager.CheckShow(PanelId.HERO_EQUIPMENT, nil)
    GuiUtils.SetUIVisibleMode(GuiUtils.UIVisibleMode.FRONT)
end

--头像背景修改
function M.OnChangeHeadBG(msg)
    this.HeadBG.spriteName = msg.Body
end

return PlayerInfoPanel