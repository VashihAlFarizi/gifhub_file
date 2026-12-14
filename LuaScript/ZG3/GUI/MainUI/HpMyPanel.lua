local UIUtils = require("ZG3/Utils/UIUtils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local HeroMgr = ZG3.Manager.HeroMgr.Instance
local ConfigIdConstants = require("ZG3/Constants/ConfigIdConstants")
local UIItemOperationUtils = require("ZG3/GUI/ItemOpt/UIItemOperationUtils")
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")
local GameDataMgr = ZG3.Engine.GameDataMgr

--这货变成exp啦
local HpMyPanel = {
  
}

local M = HpMyPanel
local this = HpMyPanel


function M.Awake(go)
    this.obj = go
	this.Progress_myexp = UIUtils.FindChildComponent(go, "ExpMyProgressBar", UIProgressBar)
    this.Lab_add_exp = UIUtils.FindChildComponent(go, "Lab_add_exp", UILabel)
    this.Anim_add_exp = UIUtils.FindChildComponent(go, "Lab_add_exp", TweenAlpha)
    this.Anim_add_exp_pos = UIUtils.FindChildComponent(go, "Lab_add_exp", TweenPosition)
	this.Anim_walk_alpha=UIUtils.FindChildComponent(go, "Btn_Sneak/Spr_sneak", TweenAlpha)
	this.Anim_walk_pos=UIUtils.FindChildComponent(go, "Btn_Sneak/Spr_sneak", TweenPosition)
	this.Spr_sneak=go.transform:Find("Btn_Sneak/Spr_sneak").gameObject
    this.autoAnim = UIUtils.FindChildComponent(go, "AUTOBG/Auto", TweenRotation)
    this.autoAnim.enabled = false

     --sneak Btn
     this.Sprite_Sneak_In = UIUtils.FindChildGo(go, "Btn_Sneak/Spr_In_Sneak")
     this.Sprite_Sneak_Out = UIUtils.FindChildGo(go, "Btn_Sneak/Spr_Out_Sneak")
     this.Sprite_Sneak_In:SetActive(false)
     this.Sprite_Sneak_Out:SetActive(true)

	--TODO:jinpeng监听更新消息
	local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
	PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_EXP_CHANGE, this.OnPlayerExpAddTip)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_LEVEL_CHANGE, this.OnUserInfoUpdate)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_INFO_CHANGE, this.OnUserInfoUpdate)
	PanelMsgManager.RegisterHandler(luaComp,EventConstants.FIRST_GET_DEER_MEAT, this.NoticeGetMeat)

    PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_AUTO, this.OnAutoClick)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_CLICK_SNEAK, this.OnSneakClicked)
	
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_AUTO_STATE_REFRESH, this.RefreshAutoState)
     --sneak state
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_SNEAK_STATE_REFRESH, this.RefreshSneakState)
end

function M.NoticeGetMeat(msg)
	local data=msg.Body
	--判断当前是不是潜行状态
	if this.Sprite_Sneak_In.activeSelf==false then
		if this.Spr_sneak~=nil then
			this.Spr_sneak:SetActive(true)
		end
		--播放动画
		if this.Anim_walk_alpha~=nil then
			this.Anim_walk_alpha:ResetToBeginning()
			this.Anim_walk_alpha:PlayForward()
		end
		if this.Anim_walk_pos~=nil then
			this.Anim_walk_pos:ResetToBeginning()
			this.Anim_walk_pos:PlayForward()
		end
		UnityEngine.PlayerPrefs.Save()
	end
end

function M.OnSneakClicked(msg)
	if this.Spr_sneak~=nil then
		this.Spr_sneak:SetActive(false)
	end
end


function M.Start()
	this.OnUserInfoUpdate(nil)
    this.Lab_add_exp.gameObject:SetActive(false)
    this.obj.transform.localScale = Vector3.New((UnityEngine.Screen.width / UIItemOperationUtils.UIRootWidth) / 
        (UnityEngine.Screen.height / UIItemOperationUtils.UIRootHeight), 1, 1)
end

function M.Destroy()

end




function M.OnUserInfoUpdate(msg)

    local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end

    local expValue = hero.heroExp
    local MaxExp = hero.nextLvExp
 --    -- 没考虑int64中高位的情况（实际上用不到高位,exp没这么大）
 --    this.exp.fillAmount = int64.tonum2(expValue) / int64.tonum2(MaxExp)
 --    this.label.text = string.format("Exp %s/%s", tostring(expValue), tostring(MaxExp))

	this.Progress_myexp:Set(int64.tonum2(expValue) / int64.tonum2(MaxExp), false)
end

function M.OnPlayerExpAddTip(msg)
    local addExpCount = msg.Body
    if addExpCount > 0 then
        this.Lab_add_exp.text = string.format("+%dexp", addExpCount)
    end
    if this.Anim_add_exp ~= nil then
        this.Anim_add_exp:ResetToBeginning()
        this.Anim_add_exp:PlayForward()
    end
    if this.Anim_add_exp_pos ~= nil then
        this.Anim_add_exp_pos:ResetToBeginning()
        this.Anim_add_exp_pos:PlayForward()
    end
    if this.Lab_add_exp.gameObject.activeSelf == false then
        this.Lab_add_exp.gameObject:SetActive(true)
    end
end

function M.OnAutoClick(msg)
	--判断等级
	local AutoUnlockLevel = UnityClassUtils.GameConfig.AutoUnlockLevel
	local hero = HeroMgr:GetHero(ConfigIdConstants.Config_Current_HeroId)
    if (hero == nil) then
        return
    end
    local levelValue = hero.level
	if levelValue<AutoUnlockLevel then
		--提示多少级开启
		local content = UnityClassUtils.LanguageString.GetLang("1001691",AutoUnlockLevel)
        UnityClassUtils.GuiMgr.bubbleMsgPanel:LuaAddBillBoardMsg(content)
		return
	end
    GameDataMgr.Instance:SendServerToChangeAutoState()
end

function M.RefreshAutoState(msg)
    this.autoAnim.enabled = msg.Body
end

function M.RefreshSneakState(msg)
    this.Sprite_Sneak_In:SetActive(msg.Body)
    this.Sprite_Sneak_Out:SetActive(not msg.Body)
end

return HpMyPanel