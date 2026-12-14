local UnityGameObject = UnityEngine.GameObject
local UnityCamera = UnityEngine.Camera
local UnityScreen = UnityEngine.Screen
local UnityRay = UnityEngine.Ray
local UnityPhysics = UnityEngine.Physics
local UnityRaycastHit = UnityEngine.RaycastHit
local UnityInput = UnityEngine.Input
local UnityYield = coroutine.yield
local UnityButtonEvent = ZG3.GUI.ButtonEvent
local UnityGameDataMgr = ZG3.Engine.GameDataMgr
local UnityNetworkUtils = ZG3.Utils.NetworkUtils
local UnityZG3Main = ZG3.ZG3Main
local UnityApplication = UnityEngine.Application

local UnityGuiUtils = ZG3.Utils.GuiUtils
local UnityLuaUtils = ZG3.Utils.LuaUtils
local UnityFurnitureMgr = ZG3.Manager.FurnitureMgr
local UnityBuildingManager = ZG3.Manager.BuildingManager
local UnityBuildingBlueprintMgr = ZG3.Manager.BuildingBlueprintMgr
local UnityHeroMgr = ZG3.Manager.HeroMgr
local UnityPlayerItemMgr = ZG3.Game.PlayerItemManager
local UnityTimeManager = ZG3.Manager.TimeManager
local UnityBuildModeMgr = ZG3.Build.BuildModeMgr
local UnityFurnitureItemMgr = ZG3.Game.FurnitureItemMgr
local UnityLanguageString = ZG3.Language.LanguageString
local UnityLanguageType = ZG3.Language.LANGUAGE_TYPE
local UnityAudioManager = ZG3.Engine.AudioManager
local UnityGatherMgr = ZG3.Manager.GatherMgr.Instance
local UnityGuiMgr = ZG3.GUI.GuiMgr.Instance
local UnityEquipmentMgr = ZG3.Manager.EquipmentMgr.Instance
local UnityChatController = ZG3.Chat.ChatController
local UnityShopItemMgr = ZG3.Game.ShopItemMgr
local UnityPayController = ZG3.Pay.PayController
local UnityFacebookMgr = ZG3.Facebook.FacebookMgr
local UnityAccountManager = ZG3.Manager.AccountManager
local UnityLanguageMgr = ZG3.Manager.LanguageMgr
local UnityTutorialSystem = ZG3.Tutorial.TutorialSystem
local UnityPetMgr = ZG3.Manager.PetMgr
local UnityLoginActMgr = ZG3.Manager.LoginActMgr
local UnityNewerGiftMgr = ZG3.Manager.NewerGiftMgr
local UnityPushGiftMgr = ZG3.Manager.PushGiftMgr
local UnityVehicleManager = ZG3.Manager.VehicleManager
local UnityPickBodyMgr = ZG3.Manager.PickBodyMgr
local UnityClanMgr = ZG3.Manager.ClanMgr
local UnityPetTaskMgr = ZG3.Manager.PetTaskMgr

--table
local UnityItemConfig = LTConfig.ItemConfig
local UnityFurnitureConfig = LTConfig.FurnitureConfig
local UnityBuildingConfig = LTConfig.BuildingConfig
local UnityGeneralBuildingConfig = LTConfig.GeneralBuildingConfig
local UnityFurnitureFormulaConfig = LTConfig.FurnitureFormulaConfig
local UnityBlueprintConfig = LTConfig.BlueprintConfig
local UnityEnemyConfig = LTConfig.EnemyConfig
local UnityRaidConfig = LTConfig.RaidConfig
local UnityGatherConfig = LTConfig.GatherConfig
local UnityEquipConfig = LTConfig.EquipConfig
local UnitySkillConfig = LTConfig.SkillConfig
local UnityConsumableConfig = LTConfig.ConsumableConfig
local UnityGameConfig = LTConfig.GameConfig
local UnityTutorialConfig = LTConfig.TutorialConfig
local UnityTutorialStepConfig = LTConfig.TutorialStepConfig
local UnityDeadTipsConfig = LTConfig.DeadTipsConfig
local UnityExchangeConfig = LTConfig.ExchangeConfig
local UnitySuccessiveLoginConfig = LTConfig.SuccessiveLoginConfig
local UnityVehicleConfig = LTConfig.VehicleConfig
local UnityPetTaskConfig = LTConfig.PetTaskConfig

local ResourceMgr = require("ZG3/Engine/Bundle/ResourceManager")
local CoroutineMgr = require("ZG3/Engine/Coroutine/CoroutineManager")
local ItemCategryConstants = require("ZG3/Constants/ItemCategryConstants")
local ShopMain = nil
-- Log
local UnityLogUtils = LTClient.Utils.LogUtils

local UnityClassUtils = 
{
	GameObject = UnityGameObject,
	Camera = UnityCamera,
	Screen = UnityScreen,
	Ray = UnityRay,
	Physics = UnityPhysics,
	RaycastHit = UnityRaycastHit,
	Input = UnityInput,
	yield = UnityYield,
	ButtonEvent = UnityButtonEvent,
	GameDataMgr = UnityGameDataMgr.GetInstance(),
	NetworkUtils = UnityNetworkUtils,
	ZG3Main = UnityZG3Main,
	Application = UnityApplication,

	GuiUtils = UnityGuiUtils,
	LuaUtils = UnityLuaUtils,
	FurnitureMgr = UnityFurnitureMgr,
	BuildingManager = UnityBuildingManager,
	BuildingBlueprintMgr = UnityBuildingBlueprintMgr,
	HeroMgr = UnityHeroMgr,
	PlayerItemMgr = UnityPlayerItemMgr,
	TimeManager = UnityTimeManager,
	BuildModeMgr = UnityBuildModeMgr,
	FurnitureItemMgr = UnityFurnitureItemMgr,
	LanguageString = UnityLanguageString,
	LanguageType = UnityLanguageType,
	AudioManager = UnityAudioManager,
	GatherMgr = UnityGatherMgr,
	GuiMgr = UnityGuiMgr,
	GameConfig = UnityGameConfig,
	EquipmentMgr = UnityEquipmentMgr,
	ChatController = UnityChatController,
	ShopItemMgr = UnityShopItemMgr,
	PayController = UnityPayController,
	FacebookMgr = UnityFacebookMgr,
	AccountManager = UnityAccountManager,
	LanguageMgr = UnityLanguageMgr,
	TutorialSystem = UnityTutorialSystem,
	PetMgr = UnityPetMgr,
    LoginActMgr = UnityLoginActMgr,
	NewerGiftMgr = UnityNewerGiftMgr,
	PushGiftMgr = UnityPushGiftMgr,
    LogUtils = UnityLogUtils,
    VehicleManager = UnityVehicleManager,
    PickBodyMgr = UnityPickBodyMgr,
    ClanMgr = UnityClanMgr,
    PetTaskMgr = UnityPetTaskMgr,

--table
	ItemConfig = UnityItemConfig,
	FurnitureConfig = UnityFurnitureConfig,
    BuildingConfig = UnityBuildingConfig,
    GeneralBuildingConfig = UnityGeneralBuildingConfig,
	FurnitureFormulaConfig = UnityFurnitureFormulaConfig,
	BlueprintConfig = UnityBlueprintConfig,
	EnemyConfig = UnityEnemyConfig,
	RaidConfig = UnityRaidConfig,
	GatherConfig = UnityGatherConfig,
	EquipConfig = UnityEquipConfig,
	SkillConfig = UnitySkillConfig,
	ConsumableConfig = UnityConsumableConfig,
	TutorialConfig = UnityTutorialConfig,
	TutorialStepConfig = UnityTutorialStepConfig,
	DeadTipsConfig = UnityDeadTipsConfig,
	ExchangeConfig = UnityExchangeConfig,
    SuccessiveLoginConfig = UnitySuccessiveLoginConfig,
    VehicleConfig = UnityVehicleConfig,
    PetTaskConfig = UnityPetTaskConfig,
	
--color 
	ColorRed = Color.New(211/255, 82/255, 82/255, 1),
	ColorRed_Location = Color.New(232/255, 96/255, 96/255),
	ColorGray = Color.New(144/255, 144/255, 144/255, 1),
	ColorWhite = Color.New(1, 1, 1, 1),
    ColorGreen = Color.New(0, 231/255, 22/255, 1),
    ColorGreen_BluePrintPanel = Color.New(91/255, 240/255, 110/255, 1),
    ColorBlue = Color.New(33/255, 180/255, 221/255, 1),
    ColorBlack = Color.New(0, 0, 0, 1),
    ColorBlack_BluePrintPanel = Color.New(88/255, 88/255, 88/255, 1),
    ColorTranslucence = Color.New(1, 1, 1, 0.5),
    ColorTransparency = Color.New(1, 1, 1, 0),

    ColorPetBagTranslucence = Color.New(1, 1, 1, 80 / 255),

    ColorGoldBlue = Color.New(110/255, 181/255, 229/255, 1),
	ColorGoldRed = Color.New(211/255, 82/255, 82/255, 1),
	
    ColorBagEmpty = Color.New(1, 1, 1, 120 / 255),

    ColorEquipYellow = Color.New(1, 168/255, 0, 1),
    ColorEquipRed = Color.New(247/255, 0, 0, 1),
    ColorEquipGray = Color.New(30/255, 30/255, 30/255, 1),

    ColorBPPLockedBlack = Color.New(125/255, 125/255, 125/255, 1),

	ButtonGrayBgName = "Bag_Btn_Grey",
	ButtonBlueBgName = "Bag_Btn_Blue",

	HPBAR_CHANGE_TIME = 1,

	--图集
-- Iconprop  还是原来的Prop
-- Iconweapon 是装备武器
-- Iconbuilding 是建筑物 能造出来的东西
	IconProp = nil,
	IconWeapon = nil,
	IconBuilding = nil,
}
local this = UnityClassUtils

function UnityClassUtils.TryGetFloatNum(transformNum)
    if transformNum - math.floor(transformNum) ~= 0 then
        return string.format("%.1f", transformNum)
    end
    return transformNum
end



function UnityClassUtils.StrSplit(inputstr, sep)
    if sep == nil then
      sep = "%s"
    end
    local t={}
    local i=1
    for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
       t[i] = str
       i = i + 1
    end
    return t
end

function UnityClassUtils.NumberToTime(targetTime)
	if targetTime <= 0 then
		-- print("[UnityClassUtils] NumberToTime error param : "..targetTime)
		return " "
	end
	local intTime = math.floor(targetTime)
	if intTime < 60 then
		return string.format("00:%02d", intTime)
	end
	local secondTime = intTime % 60
	intTime = (intTime - secondTime) / 60
	if intTime < 60 then
		return string.format("%02d:%02d", intTime, secondTime)
	end
	local minuteTime = intTime % 60
	intTime = (intTime - minuteTime) / 60
	return string.format("%d:%02d:%02d", intTime, minuteTime, secondTime)
end

function UnityClassUtils.GetRandomTips()
	if this.tips == nil then
		this.tips = this.StrSplit(this.GameConfig.LoadingTips, ';')
		this.tipsCount = #this.tips
		-- print("---------------------")
		-- print(this.tipsCount)
	end

    if this.tipsCount == 0 then
        return ""
    end
    if this.tipsCount == 1 then
        return this.tips[1]
    end
    local tipsIdx = UnityEngine.Random.Range(1, this.tipsCount + 1)
    while tipsIdx == this.lastTipsIdx do
        tipsIdx = UnityEngine.Random.Range(1, this.tipsCount + 1)
    end
    this.lastTipsIdx = tipsIdx
    return this.LanguageString.GetLang(this.tips[tipsIdx])
end

function UnityClassUtils.SetSprite(uisprite, itemID)
	if nil == uisprite or nil == itemID then
		-- print("[UnityClassUtils] SetSprite : nil uisprite or itemID")
		return
	end
	local tempItemConfig = this.ItemConfig.GetConfig(itemID)
	if nil == tempItemConfig then
		-- print("[UnityClassUtils] SetSprite : nil item config with itemID : "..itemID)
		return
	end

	if tempItemConfig.Categry == 2 then
		uisprite.atlas = this.IconWeapon
	elseif tempItemConfig.Categry == 3 or tempItemConfig.Categry == 4 then
		uisprite.atlas = this.IconBuilding
	else
		uisprite.atlas = this.IconProp
	end
	uisprite.spriteName = tempItemConfig.Icon
end

function UnityClassUtils.SetDrawingSprite(uisprite, itemID)
	if nil == uisprite or nil == itemID then
		-- print("[UnityClassUtils] SetSprite : nil uisprite or itemID")
		return
	end
	local tempItemConfig = this.ItemConfig.GetConfig(itemID)
	if nil == tempItemConfig then
		-- print("[UnityClassUtils] SetSprite : nil item config with itemID : "..itemID)
		return
	end
	if tempItemConfig.Type == 1 then
		uisprite.spriteName = "Icon_DrawingPiece01"
	elseif tempItemConfig.Type == 2 then
		uisprite.spriteName = "Icon_DrawingPiece02"
	elseif tempItemConfig.Type == 3 then
		uisprite.spriteName = "Icon_DrawingPiece03"
	elseif tempItemConfig.Type == 4 then
		uisprite.spriteName = "Icon_DrawingPiece04"
	elseif tempItemConfig.Type == 5 then
		uisprite.spriteName = "Icon_DrawingPiece05"
	elseif tempItemConfig.Type == 6 then
		uisprite.spriteName = "Icon_DrawingPiece06"
	end
end

function UnityClassUtils.GetMaxCount(count, datas)
	if nil == datas then
		return count
	end
	if count > datas.Count then
		return datas.Count
	end
	return count
end

function UnityClassUtils.GetMaxLength(count, datas)
	if nil == datas then
		return count
	end
	if count > datas.Length then
		return datas.Length
	end
	return count
end

function UnityClassUtils.GetEquipAttributeString(targetItemID)
	local tempItemConfig = UnityClassUtils.ItemConfig.GetConfig(targetItemID)
	if nil == tempItemConfig then
		-- print(targetItemID)
		return
	end
	if tempItemConfig.Categry ~= 2 then
		return ""
	end
	local tempEquipData = UnityClassUtils.EquipConfig.GetConfig(tempItemConfig.RelatedId)
    local attriStr = ""
    if tempEquipData.Hp ~= nil and tempEquipData.Hp ~= 0 then
        attriStr = attriStr.."\n"..UnityClassUtils.LanguageString.GetLang("1000778", tempEquipData.Hp)
    end
    if tempEquipData.Attack ~= nil and tempEquipData.Attack ~= 0 then
        attriStr = attriStr.."\n"..UnityClassUtils.LanguageString.GetLang("1000779", tempEquipData.Attack)
    end
    if tempEquipData.Defence ~= nil and tempEquipData.Defence ~= 0 then
        attriStr = attriStr.."\n"..UnityClassUtils.LanguageString.GetLang("1000780", tempEquipData.Defence)
    end
    if tempEquipData.Weight ~= nil and tempEquipData.Weight ~= 0 then
        attriStr = attriStr.."\n"..UnityClassUtils.LanguageString.GetLang("1000781", math.floor(tempEquipData.Weight / UnityClassUtils.GameConfig.StandardWeight))
    end
    if tempEquipData.GatherAttack ~= nil and tempEquipData.GatherAttack ~= 0 then
        attriStr = attriStr.."\n"..UnityClassUtils.LanguageString.GetLang("1000782", tempEquipData.GatherAttack)
    end
    if tempEquipData.MoveSpeed ~= nil and tempEquipData.MoveSpeed ~= 0 then
        attriStr = attriStr.."\n"..UnityClassUtils.LanguageString.GetLang("1000783", UnityClassUtils.TryGetFloatNum(tempEquipData.MoveSpeed))
    end
    if tempEquipData.SkillId > 0 then
        local tempSkillData = UnityClassUtils.SkillConfig.GetConfig(tempEquipData.SkillId)
        attriStr = attriStr.."\n"..UnityClassUtils.LanguageString.GetLang("1000784", UnityClassUtils.TryGetFloatNum(1 / tempSkillData.Cooldown))
    end
    return attriStr
end

--不要合三個方法 不同的逻辑
function UnityClassUtils.IsUseOneGrid(packItem)
	return packItem.m_ItemCategry == ItemCategryConstants.ItemCategry_2 or packItem.m_ItemCategry == ItemCategryConstants.ItemCategry_7
end

function UnityClassUtils.IsDurabilityItem(packItem)
	return packItem.m_ItemCategry == ItemCategryConstants.ItemCategry_2 or packItem.m_ItemCategry == ItemCategryConstants.ItemCategry_7
end

function UnityClassUtils.IsItemUseUUID(packItem)
	return packItem.m_ItemCategry == ItemCategryConstants.ItemCategry_2 or packItem.m_ItemCategry == ItemCategryConstants.ItemCategry_7
end

return UnityClassUtils