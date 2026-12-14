
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local TimeMgr = ZG3.Manager.TimeManager.Instance
local GameDataMgr = ZG3.Engine.GameDataMgr.Instance
local MessageManager = require("ZG3/Manager/MessageManager")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local TimeUtils = ZG3.Utils.TimeUtils
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")


local WorldMainEnergyPanel = {
	EnergyTimerNmae = "EnergyTimer",
}

local M = WorldMainEnergyPanel
local this = WorldMainEnergyPanel


function M.Awake(go)

	--uilabel
	-- this.Lab_food = UIUtils.FindChildComponent(go, "Btn_food/Lab_food", UILabel)
	-- this.Spr_blueprints = UIUtils.FindChildComponent(go, "Btn_blueprints/Spr_blueprints", UISprite)

	--进度条
	this.EnergyProgressBar = go.transform:Find("EnergyPanelBG/EnergyProgressBarBG"):GetComponent(typeof(UIProgressBar))

	--体力值
	this.EnergyValueLabel = go.transform:Find("EnergyPanelBG/EnergyProgressBarBG/EnergyValueLabel"):GetComponent(typeof(UILabel))
	this.EnergyCdLabel = go.transform:Find("EnergyPanelBG/EnergyCdLabel"):GetComponent(typeof(UILabel))
	
    -- 油量
    this.FuelPanelBG = go.transform:Find("FuelPanelBG")
    this.FuelCountSprite = go.transform:Find("FuelPanelBG/MotorBG/MotorFuel"):GetComponent(typeof(UISprite))
    this.FuelCountLabel = go.transform:Find("FuelPanelBG/FuelLabel"):GetComponent(typeof(UILabel))

	local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_ENERGY_CHANGE, this.OnEnergyChanged)
	PanelMsgManager.RegisterButtonHandler(luaComp, EventConstants.BC_MESSAGE_WMEP_VITALITY_BUY, this.OpenBuyVitalityPanel)

    PanelMsgManager.RegisterHandler(luaComp, EventConstants.PLAYER_ENERGY_TICK, this.OnEnergyTick)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.MESSAGE_REFRESH_MOTOR_INFO, this.RefreshOilCount)

    UnityClassUtils.LogUtils.Debug("WorldMainEnergyPanel Awake")

end

function M.Start()
	this.OnEnergyTick(nil)
    
    this.canShowOil = UnityClassUtils.VehicleManager.Instance:CanWorldShowMotor()
    this.vehicleDBId = UnityClassUtils.VehicleManager.Instance.MyCurrentVehicleDBId
    this.FuelPanelBG.gameObject:SetActive(this.canShowOil)
    this.RefreshOilCount()
end

function M.OnDestroy()
	UnityClassUtils.LogUtils.Debug("WorldMainEnergyPanel OnDestroy")

	local energyTimer = TimeMgr:SearchTimerByName(this.EnergyTimerNmae)
	if (energyTimer ~= nil) then
		TimeMgr:UnregisterTimer(this.EnergyTimerNmae)
	end

end

function M.OnEnergyChanged(msg)
	--TODO:获取真实数据显示

	local energyInfo = GameDataMgr.energyInfo

	local currentEnergy = energyInfo.CurEnergy
	local maxEnergy = energyInfo.energyMax

	this.EnergyProgressBar.value = currentEnergy / maxEnergy
	this.EnergyValueLabel.text = string.format("%d/%d",currentEnergy,maxEnergy)

	if (energyInfo.actionEnergy >= energyInfo.energyMax) then
		if (this.EnergyCdLabel.gameObject.activeSelf == true) then
			this.EnergyCdLabel.gameObject:SetActive(false)
		end
	end

	this.CheckTimer()
end

function M.OnEnergyTick(msg)
	-- 不知道为啥会有异常
	if (this.EnergyCdLabel == nil) then
		return
	end
	--UnityClassUtils.LogUtils.Debug("!!!!!!!!!!!!!!!!!!!!!!OnEnergyTick@@@@@@@@@@@@@@@@@@@@@@@@@@@")
 	local energyInfo = GameDataMgr.energyInfo
 	if (energyInfo ~= nil and energyInfo.actionEnergy < energyInfo.energyMax) then
 		--计算时间差 多少秒
		local delta = energyInfo:GetDeltaTime()
		--恢复了多少次  计算下一次的恢复时间间隔
		local times = delta / energyInfo.energyRestore
		local hasRecover = math.modf(times)
		local curEnergy = hasRecover * energyInfo.energyRestorePoint + energyInfo.actionEnergy

		if (this.EnergyCdLabel.gameObject.activeSelf == false) then
			this.EnergyCdLabel.gameObject:SetActive(true)
		end
		local nextRecover = (1 - times + hasRecover) * energyInfo.energyRestore / energyInfo.energyRestorePoint
		--UnityClassUtils.LogUtils.Debug("nextRecover:"..TimeUtils.GetTimeDesc(nextRecover))
		this.EnergyCdLabel.text = UnityClassUtils.NumberToTime(nextRecover)

		if (curEnergy ~= energyInfo.CurEnergy) then
			energyInfo.CurEnergy = curEnergy

			if (energyInfo.CurEnergy > energyInfo.energyMax) then
	            energyInfo.CurEnergy = energyInfo.energyMax
	        end

	        --体力变化了广播消息
	        MessageManager.SendMessage(EventConstants.PLAYER_ENERGY_CHANGE, nil)

		end
	else

		if (this.EnergyCdLabel.gameObject.activeSelf == true) then
			this.EnergyCdLabel.gameObject:SetActive(false)
		end

	end

 	this.OnEnergyChanged()

end

function M.CheckTimer()

	local energyInfo = GameDataMgr.energyInfo
	local energyTimer = TimeMgr:SearchTimerByName(this.EnergyTimerNmae)
	if (energyInfo.actionEnergy >= energyInfo.energyMax) then
		if (energyTimer ~= nil) then
			TimeMgr:UnregisterTimer(this.EnergyTimerNmae)
		end
	else
		if (energyTimer == nil) then
			TimeMgr:RegisterTimer(
						this.EnergyTimerNmae, 
						this.EnergyTimerNmae, 
	                   	1, 0, true, 
	                   	EventConstants.PLAYER_ENERGY_TICK,
	                   	EventConstants.BC_NONE)
		end
		
	end

end

function M.OpenBuyVitalityPanel()
	PanelManager.CheckShow(PanelId.BUY_VITALITY)
end

function M.RefreshOilCount()
    if this.canShowOil == nil or this.canShowOil ~= true then
        return
    end

    local curOil = UnityClassUtils.VehicleManager.Instance:GetVehicleOilByDBId(this.vehicleDBId)
    local maxOil = UnityClassUtils.VehicleManager.Instance:GetVehicleMaxOilByDBId(this.vehicleDBId)
    this.FuelCountSprite.fillAmount = curOil / maxOil
    this.FuelCountLabel.text =  tostring(curOil).."/"..tostring(maxOil)
end

return WorldMainEnergyPanel